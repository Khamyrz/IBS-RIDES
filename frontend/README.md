# IBS-RIDES Mobile App

Flutter application for CLP Riders and CLB Commuters. The PHP API is the
authority for account roles, ride assignments, matching, and location access.

## Run locally

Start XAMPP Apache and MySQL, initialize the `ibs-rides` database, and create
an active account as described in [backend setup](../backend/README.md).

### XAMPP web build

The CARTO Voyager and Dark Matter tiles are proxied through the local IBS-RIDES
backend, so manual web builds do not require the watcher or a CARTO key. To update
the XAMPP web app after source changes, run the **Build Flutter Web for XAMPP** task
in VS Code, or run this one-shot build script from the repository root:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\frontend\tool\build_web.ps1
```

The script builds into `frontend/build/web` with the XAMPP base path and local
API URL. XAMPP web builds automatically request CARTO tiles through
`http://localhost/IBS-RIDES-BACKUP/backend/api/map/carto/...`, so the manual
command below needs no CARTO compile-time value. The output is served by Apache at
`http://localhost/IBS-RIDES-BACKUP/frontend/build/web/`. This is a one-shot
build; no watcher or `flutter run` is needed. The **Watch Flutter Web Build
for XAMPP** task remains available to start manually when automatic rebuilds
are wanted.

To start the watcher manually, run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\frontend\tool\watch_web_build.ps1
```

An optional CARTO key can be configured in `backend/.env`; do not put the credential
in Flutter source or build files:

```powershell
CARTO_ACCESS_TOKEN=<your-CARTO-access-token>
```

For the Android emulator, point the app to the host machine's XAMPP API:

```powershell
flutter run --dart-define=IBS_API_BASE_URL=http://10.0.2.2/IBS-RIDES-BACKUP/backend/api "--dart-define=CARTO_ACCESS_TOKEN=$env:CARTO_ACCESS_TOKEN"
```

For Flutter Web, use the XAMPP API URL below. In non-production mode, the API
allows Flutter's HTTP development server on `localhost` or `127.0.0.1`, even
when Flutter selects a different port:

```powershell
flutter run -d web-server --web-port 5000 --dart-define=IBS_API_BASE_URL=http://localhost/IBS-RIDES-BACKUP/backend/api "--dart-define=CARTO_ACCESS_TOKEN=$env:CARTO_ACCESS_TOKEN"
```

This local-origin allowance is disabled when `IBS_ENV=production`; production
web origins must be listed explicitly in `IBS_ALLOWED_ORIGINS` and use HTTPS.

For a physical device, replace `10.0.2.2` with the development computer's
reachable LAN address. Production builds must use an HTTPS API URL.

## Mobile behavior

- Sign-in and one-time account activation use the backend API.
- CLP Riders can go online after approval, update location, find eligible
  requests, accept/reject, update trip status, submit vehicle details, and
  review trip history.
- CLB Commuters can update their own location, select pickup/destination on an
  OpenStreetMap view, find eligible available Riders, request/cancel rides, and
  refresh assigned Rider tracking during an active ride.
- Rider location updates run while the app is in use, with a higher movement
  threshold while idle and more frequent updates during an active ride.
- Location permission is requested only when the user asks to use location.
- Map tiles use CARTO Voyager/Dark Matter raster styles by default. An optional
  `CARTO_ACCESS_TOKEN` can be used for keyed tile requests. Mapbox navigation
  and OpenStreetMap remain in the provider fallback sequence; retain
  attribution and follow each tile service's usage policy for deployment.
- Both maps carry a Waze key that opens
  `https://www.waze.com/en/live-map/directions?navigate=yes&latlng=…` on the leg
  in hand: the Rider's pickup before the trip starts and their drop-off after,
  the Commuter's chosen destination. It rests until there is a leg to navigate.

## Map style

Both dashboards use CARTO Voyager (`voyager`) in light mode and Dark Matter
(`dark_all`) in dark mode. In dark mode, a transparent `dark_only_labels` layer
is overlaid in white above the base tiles so place names stay legible without
brightening the roads. Commuter routes use a soft white line with a dark casing
in dark mode. XAMPP web builds load the raster tiles through the local backend
proxy, so no Flutter compile-time CARTO key is required. An optional
`CARTO_ACCESS_TOKEN` in `backend/.env` is kept on the server and appended to
CARTO requests by the proxy. Tile failures advance through existing Mapbox
navigation style fallback (when a token is built in) and the OpenStreetMap sources.

```powershell
flutter build web --base-href=/IBS-RIDES-BACKUP/frontend/build/web/
```

The proxy token is not exposed in `main.dart.js`. Restrict provider credentials
and domains in the CARTO console when deploying outside local XAMPP.
Attribution is shown for the active tile provider.

Waze itself publishes no tile API, so neither style is drawn by them: the Waze
key is a hand-off into their live map, launched with `url_launcher`. On Android
the manifest declares an `https` viewer query so the link resolves on API 30+.

## Checks

```powershell
flutter analyze
flutter test
```
