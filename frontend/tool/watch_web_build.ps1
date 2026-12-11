$ErrorActionPreference = 'Stop'

$frontendRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$watchTargets = @(
  @{ Path = Join-Path $frontendRoot 'lib'; Filter = '*'; Recursive = $true },
  @{ Path = Join-Path $frontendRoot 'assets'; Filter = '*'; Recursive = $true },
  @{ Path = Join-Path $frontendRoot 'web'; Filter = '*'; Recursive = $true },
  @{ Path = $frontendRoot; Filter = 'pubspec.yaml'; Recursive = $false }
)

$flutterCommand = Get-Command flutter -ErrorAction Stop
$flutterRoot = Split-Path (Split-Path $flutterCommand.Source -Parent) -Parent
$engineStamp = Join-Path $flutterRoot 'bin\cache\engine.stamp'
if (-not $env:FLUTTER_PREBUILT_ENGINE_VERSION -and (Test-Path $engineStamp)) {
  $env:FLUTTER_PREBUILT_ENGINE_VERSION = (Get-Content $engineStamp -Raw).Trim()
}

$watchers = [System.Collections.Generic.List[System.IO.FileSystemWatcher]]::new()
$sourceIdentifiers = [System.Collections.Generic.List[string]]::new()

function Invoke-WebBuild {
  Write-Output "WEB_BUILD_START $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
  Push-Location $frontendRoot
  try {
    $cartoAccessToken = [Environment]::GetEnvironmentVariable(
      'CARTO_ACCESS_TOKEN',
      'User'
    )
    if ([string]::IsNullOrWhiteSpace($cartoAccessToken)) {
      $cartoAccessToken = $env:CARTO_ACCESS_TOKEN
      if (-not [string]::IsNullOrWhiteSpace($cartoAccessToken)) {
        Write-Output 'CARTO_ACCESS_TOKEN_SOURCE Process'
      }
    }
    else {
      Write-Output 'CARTO_ACCESS_TOKEN_SOURCE WindowsUser'
    }
    if ([string]::IsNullOrWhiteSpace($cartoAccessToken)) {
      Write-Output 'CARTO_ACCESS_TOKEN_SOURCE PublicCARTO'
    }

    $flutterArguments = @(
      'build'
      'web'
      '--base-href=/IBS-RIDES-BACKUP/frontend/build/web/'
    )
    $flutterArguments += "--dart-define=CARTO_ACCESS_TOKEN=$cartoAccessToken"

    & flutter @flutterArguments
    if ($LASTEXITCODE -ne 0) {
      Write-Output "WEB_BUILD_FAILED Flutter web build exited with code $LASTEXITCODE."
      return $false
    }

    $webOutput = Join-Path $frontendRoot 'build\web'
    $indexPath = Join-Path $webOutput 'index.html'
    $indexHtml = [System.IO.File]::ReadAllText($indexPath)
    if (-not $indexHtml.Contains('<base href="/IBS-RIDES-BACKUP/frontend/build/web/">')) {
      Write-Output 'WEB_BUILD_FAILED Generated index.html has an incorrect base href.'
      return $false
    }
    if (-not [regex]::IsMatch($indexHtml, '</body>', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)) {
      Write-Output 'WEB_BUILD_FAILED Generated index.html has no closing body tag.'
      return $false
    }

    $bundlePath = Join-Path $webOutput 'main.dart.js'
    if (-not (Test-Path $bundlePath)) {
      Write-Output 'WEB_BUILD_FAILED Generated Flutter bundle is missing.'
      return $false
    }
    $bundle = [System.IO.File]::ReadAllText($bundlePath)
    if (-not $bundle.Contains('rastertiles/voyager/{z}/{x}/{y}.png') -or
        -not $bundle.Contains('rastertiles/dark_all/{z}/{x}/{y}.png')) {
      Write-Output 'WEB_BUILD_FAILED Generated bundle does not contain the CARTO basemap URLs.'
      return $false
    }

    $reloadScript = @'
<script>
(() => {
  let version = null;
  const checkForBuild = async () => {
    try {
      const response = await fetch('build-version.txt?ts=' + Date.now(), { cache: 'no-store' });
      if (!response.ok) return;
      const nextVersion = await response.text();
      if (version !== null && nextVersion !== version) {
        location.reload();
        return;
      }
      version = nextVersion;
    } catch (error) {
      console.warn('Could not check for a newer local web build.', error);
    }
  };
  window.setInterval(checkForBuild, 2000);
  checkForBuild();
})();
</script>
'@
    $indexHtml = [regex]::Replace(
      $indexHtml,
      '</body>',
      "$reloadScript`n</body>",
      [System.Text.RegularExpressions.RegexOptions]::IgnoreCase
    )
    [System.IO.File]::WriteAllText($indexPath, $indexHtml)
    [System.IO.File]::WriteAllText(
      (Join-Path $webOutput 'build-version.txt'),
      [guid]::NewGuid().ToString('N')
    )
    Write-Output "WEB_BUILD_SUCCESS $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
    return $true
  }
  finally {
    Pop-Location
  }
}

try {
  $watcherIndex = 0
  foreach ($target in $watchTargets) {
    if (-not (Test-Path $target.Path)) {
      continue
    }
    $watcher = [System.IO.FileSystemWatcher]::new(
      $target.Path,
      $target.Filter
    )
    $watcher.IncludeSubdirectories = $target.Recursive
    $watcher.NotifyFilter = [System.IO.NotifyFilters]::LastWrite `
      -bor [System.IO.NotifyFilters]::FileName `
      -bor [System.IO.NotifyFilters]::Size
    $watcher.EnableRaisingEvents = $true
    $watchers.Add($watcher)

    foreach ($eventName in @('Changed', 'Created', 'Deleted', 'Renamed')) {
      $sourceIdentifier = "IbsWebBuild${watcherIndex}_${eventName}"
      Register-ObjectEvent -InputObject $watcher `
        -EventName $eventName `
        -SourceIdentifier $sourceIdentifier | Out-Null
      $sourceIdentifiers.Add($sourceIdentifier)
    }
    $watcherIndex++
  }

  Invoke-WebBuild
  Write-Output 'WEB_BUILD_WATCHING Waiting for Flutter source, asset, web, or pubspec changes.'
  $lastChange = $null

  while ($true) {
    $event = Wait-Event -Timeout 1
    if ($null -ne $event) {
      Remove-Event -EventIdentifier $event.EventIdentifier
      $lastChange = Get-Date
      while ($true) {
        $queuedEvents = @(Get-Event)
        if ($queuedEvents.Count -eq 0) {
          break
        }
        foreach ($queuedEvent in $queuedEvents) {
          Remove-Event -EventIdentifier $queuedEvent.EventIdentifier
        }
        $lastChange = Get-Date
      }
    }

    if ($null -ne $lastChange -and (Get-Date) - $lastChange -ge [TimeSpan]::FromSeconds(2)) {
      $lastChange = $null
      Invoke-WebBuild
      Write-Output 'WEB_BUILD_WATCHING Waiting for Flutter source, asset, web, or pubspec changes.'
    }
  }
}
finally {
  foreach ($sourceIdentifier in $sourceIdentifiers) {
    Unregister-Event -SourceIdentifier $sourceIdentifier -ErrorAction SilentlyContinue
  }
  foreach ($watcher in $watchers) {
    $watcher.Dispose()
  }
}
