$ErrorActionPreference = 'Stop'

$frontendRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$flutterCommand = Get-Command flutter -ErrorAction Stop
$cartoAccessToken = [Environment]::GetEnvironmentVariable(
  'CARTO_ACCESS_TOKEN',
  'User'
)
if ([string]::IsNullOrWhiteSpace($cartoAccessToken)) {
  $cartoAccessToken = $env:CARTO_ACCESS_TOKEN
}

$flutterArguments = @(
  'build'
  'web'
  '--base-href=/IBS-RIDES-BACKUP/frontend/build/web/'
  '--dart-define=IBS_API_BASE_URL=http://localhost/IBS-RIDES-BACKUP/backend/api'
)
if (-not [string]::IsNullOrWhiteSpace($cartoAccessToken)) {
  $flutterArguments += "--dart-define=CARTO_ACCESS_TOKEN=$cartoAccessToken"
}

Push-Location $frontendRoot
try {
  & $flutterCommand.Source @flutterArguments
  if ($LASTEXITCODE -ne 0) {
    throw "Flutter web build failed with exit code $LASTEXITCODE."
  }

  $webOutput = Join-Path $frontendRoot 'build\web'
  $bundlePath = Join-Path $webOutput 'main.dart.js'
  if (-not (Test-Path $bundlePath)) {
    throw 'Flutter web build completed without producing main.dart.js.'
  }

  $bundle = [System.IO.File]::ReadAllText($bundlePath)
  if (-not $bundle.Contains('rastertiles/voyager/{z}/{x}/{y}.png') -or
      -not $bundle.Contains('rastertiles/dark_all/{z}/{x}/{y}.png')) {
    throw 'The generated web bundle is missing the CARTO basemap URLs.'
  }

  $indexPath = Join-Path $webOutput 'index.html'
  $indexHtml = [System.IO.File]::ReadAllText($indexPath)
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
    [Text.RegularExpressions.RegexOptions]::IgnoreCase
  )
  [System.IO.File]::WriteAllText($indexPath, $indexHtml)
  [System.IO.File]::WriteAllText(
    (Join-Path $webOutput 'build-version.txt'),
    [guid]::NewGuid().ToString('N')
  )

  Write-Output 'WEB_BUILD_SUCCESS CARTO basemaps are included in frontend/build/web.'
}
finally {
  Pop-Location
}
