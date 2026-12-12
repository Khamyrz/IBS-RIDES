import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart'
    show
        CupertinoDatePicker,
        CupertinoDatePickerMode,
        CupertinoTextThemeData,
        CupertinoTheme,
        CupertinoThemeData;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:frontend/api_client.dart';
import 'package:frontend/ringtone_player.dart';
import 'package:file_picker/file_picker.dart' hide WebOptions;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:lottie/lottie.dart' hide Marker;
import 'package:maplibre/maplibre.dart' as ml;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pointer_interceptor/pointer_interceptor.dart';
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';

part 'app_strings.dart';
part 'user_theme.dart';
part 'Commuter/dashboard.dart';
part 'Commuter/wallet_card.dart';
part 'Commuter/favorites.dart';
part 'Commuter/ride-history.dart';
part 'Commuter/profile.dart';
part 'Commuter/transaction.dart';
part 'Commuter/Rider-registration.dart';
part 'Overview/overview.dart';
part 'Rider/dashboard.dart';
part 'Rider/load.dart';
part 'Rider/request-sheet.dart';
part 'Rider/ride-history.dart';
part 'Rider/profile.dart';
part 'Rider/transaction.dart';
part 'Topup/topup.dart';
part 'maplibre_dashboard_map.dart';

/// The mobile chrome is moulded from a small set of colour *roles* rather than
/// raw hexes: one surface, one step lighter for an unpressed lip, one ink, one
/// muted ink, one accent and the two shadows that make neumorphism read as
/// depth. Declaring them as a [ThemeExtension] is what lets the five dashboard
/// tabs follow the light/dark toggle instead of staying welded to the charcoal
/// they were first drawn on — blue and white on grey paper, blue and dark grey
/// on charcoal.
@immutable
class _Pal extends ThemeExtension<_Pal> {
  const _Pal({
    required this.surface,
    required this.raised,
    required this.ink,
    required this.muted,
    required this.accent,
    required this.onAccent,
    required this.hi,
    required this.lo,
    required this.map,
    required this.recess,
    required this.mapInk,
    required this.mapPill,
  });

  /// The slab every panel, key and field is cut from.
  final Color surface;

  /// A step toward the light source: an unpressed lip, a raised header.
  final Color raised;

  /// Text and icons that carry meaning.
  final Color ink;

  /// Secondary text, placeholders, quiet icons.
  final Color muted;

  /// The brand blue — used sparingly, for what the user should act on.
  final Color accent;

  /// Text or an icon sitting on [accent].
  final Color onAccent;

  /// The highlight cast by the light source at the top left.
  final Color hi;

  /// The shade falling away to the bottom right.
  final Color lo;

  /// The tone the filtered tiles settle at, and what the chrome around them
  /// fades into. In dark mode this tracks the dimmed land colour rather than
  /// the page colour, so the map void and the top scrim do not band against it.
  final Color map;

  /// A control pressed into the card around it. Flutter has no inset shadow, so
  /// "recessed" is painted as a shade darker than the surrounding surface.
  final Color recess;

  /// Text, icons and the scalebar drawn *on* the map. These track the tile
  /// source, not the page: pale tiles take a dark ink, dark tiles take a light
  /// one, or the credit and the distance bar vanish into the paper.
  final Color mapInk;

  /// The chip those labels sit on, and the casing around the route line.
  final Color mapPill;

  static const _Pal light = _Pal(
    surface: Color(0xFFEEF2F7),
    raised: Color(0xFFFFFFFF),
    ink: Color(0xFF0F172A),
    muted: Color(0xFF64748B),
    accent: Color(0xFF1D63D8),
    onAccent: Color(0xFFFFFFFF),
    hi: Color(0xEBFFFFFF),
    lo: Color(0x260F172A),
    map: Color(0xFFD8E0EA),
    recess: Color(0xFFE2E8F0),
    mapInk: Color(0xFF1E293B),
    mapPill: Color(0xF0FFFFFF),
  );

  static const _Pal dark = _Pal(
    surface: Color(0xFF131921),
    raised: Color(0xFF1D2530),
    ink: Color(0xFFF1F5F9),
    muted: Color(0xFF94A3B8),
    accent: Color(0xFF5C9DFF),
    onAccent: Color(0xFF0B111A),
    hi: Color(0x1CFFFFFF),
    lo: Color(0x99000000),
    // The land the tinted dark tiles render at, so the map void, the top scrim
    // and the sheet handle all disappear into the basemap instead of framing it.
    map: Color(0xFF161C24),
    recess: Color(0xFF0E131A),
    mapInk: Color(0xFFE2E8F0),
    mapPill: Color(0xEB0D131B),
  );

  static _Pal of(BuildContext context) => Theme.of(context).extension<_Pal>()!;

  @override
  _Pal copyWith({
    Color? surface,
    Color? raised,
    Color? ink,
    Color? muted,
    Color? accent,
    Color? onAccent,
    Color? hi,
    Color? lo,
    Color? map,
    Color? recess,
    Color? mapInk,
    Color? mapPill,
  }) {
    return _Pal(
      surface: surface ?? this.surface,
      raised: raised ?? this.raised,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      hi: hi ?? this.hi,
      lo: lo ?? this.lo,
      map: map ?? this.map,
      recess: recess ?? this.recess,
      mapInk: mapInk ?? this.mapInk,
      mapPill: mapPill ?? this.mapPill,
    );
  }

  @override
  _Pal lerp(_Pal? other, double t) {
    if (other == null) return this;
    return _Pal(
      surface: Color.lerp(surface, other.surface, t)!,
      raised: Color.lerp(raised, other.raised, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      hi: Color.lerp(hi, other.hi, t)!,
      lo: Color.lerp(lo, other.lo, t)!,
      map: Color.lerp(map, other.map, t)!,
      recess: Color.lerp(recess, other.recess, t)!,
      mapInk: Color.lerp(mapInk, other.mapInk, t)!,
      mapPill: Color.lerp(mapPill, other.mapPill, t)!,
    );
  }
}

// One lookup per role, so the hundreds of call sites stay short:
// `_accentOf(context)` rather than `_Pal.of(context).accent`.
Color _surfaceOf(BuildContext c) => _Pal.of(c).surface;
Color _raisedOf(BuildContext c) => _Pal.of(c).raised;
Color _inkOf(BuildContext c) => _Pal.of(c).ink;
Color _mutedOf(BuildContext c) => _Pal.of(c).muted;
Color _accentOf(BuildContext c) => _Pal.of(c).accent;
Color _onAccentOf(BuildContext c) => _Pal.of(c).onAccent;
Color _hiOf(BuildContext c) => _Pal.of(c).hi;
Color _loOf(BuildContext c) => _Pal.of(c).lo;
Color _mapOf(BuildContext c) => _Pal.of(c).map;
Color _recessOf(BuildContext c) => _Pal.of(c).recess;
Color _mapInkOf(BuildContext c) => _Pal.of(c).mapInk;
Color _mapPillOf(BuildContext c) => _Pal.of(c).mapPill;
String? _dashboardMarkerUrl;

String _resolvedDashboardMarkerUrl(String markerPath) {
  if (markerPath.startsWith('http://') || markerPath.startsWith('https://')) {
    return markerPath;
  }
  final apiUrl = IbsRideApi().baseUrl.replaceFirst(RegExp(r'/+$'), '');
  return '$apiUrl/${markerPath.replaceFirst(RegExp(r'^/+'), '')}';
}

Widget _dashboardMarkerImage(String fallbackAsset) {
  final customUrl = _dashboardMarkerUrl;
  if (customUrl != null && customUrl.isNotEmpty) {
    return Image.network(
      customUrl,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) => Image.asset(
        fallbackAsset,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      ),
    );
  }
  return Image.asset(
    fallbackAsset,
    fit: BoxFit.contain,
    filterQuality: FilterQuality.high,
  );
}

Color _routeLineColor(BuildContext c) =>
    Theme.of(c).brightness == Brightness.dark
    ? const Color(0xFFFF8A3D)
    : const Color(0xFF171A1F);

Color commuterRouteLineColor(BuildContext c) =>
    Theme.of(c).brightness == Brightness.dark
    ? const Color(0xFF3478F6)
    : const Color(0xFF111111);

double commuterRouteStrokeWidth(BuildContext c) =>
    Theme.of(c).brightness == Brightness.dark ? 2.2 : 2.4;

double commuterRouteBorderWidth(BuildContext c) =>
    Theme.of(c).brightness == Brightness.dark ? 0.6 : 1.0;

Color commuterRouteBorderColor(BuildContext c) =>
    Theme.of(c).brightness == Brightness.dark
    ? const Color(0xFF111820)
    : Colors.white;

Polyline commuterRoutePolyline(
  BuildContext context,
  List<LatLng> points, {
  double alpha = 1,
  double? borderAlpha,
}) {
  final borderColor = commuterRouteBorderColor(context);
  return Polyline(
    points: points,
    strokeWidth: commuterRouteStrokeWidth(context),
    color: commuterRouteLineColor(context)
        .withValues(alpha: commuterRouteLineColor(context).a * alpha),
    borderStrokeWidth: commuterRouteBorderWidth(context),
    borderColor: borderAlpha == null
        ? borderColor
        : borderColor.withValues(alpha: borderAlpha),
  );
}

bool shouldDrawCommuterRouteUnderlay({
  required bool dark,
  required bool commuter,
}) => !commuter || !dark;

Marker _navigationVehicleMarker(
  LatLng point, {
  required bool dark,
  String semanticLabel = 'Rider location',
  Key? semanticKey,
  double heading = 0,
  bool compact = false,
  String? riderArtworkAsset,
}) => Marker(
  point: point,
  width: compact ? 34 : 42,
  height: compact ? 34 : 42,
  alignment: Alignment.center,
  child: Semantics(
    key: semanticKey,
    label: semanticLabel,
    image: true,
    child: SizedBox(
      key: const ValueKey('active-trip-rider-vehicle-marker'),
      width: compact ? 34 : 42,
      height: compact ? 34 : 42,
      child: Transform.rotate(
        angle: heading * pi / 180,
        child: _dashboardMarkerImage(riderArtworkAsset ?? 'assets/motorider.png'),
      ),
    ),
  ),
);

Marker commuterYouMapMarker({
  required LatLng point,
  required bool dark,
  String semanticLabel = 'You',
  Key semanticKey = const ValueKey('commuter-you-marker'),
}) => Marker(
  point: point,
  width: 44,
  height: 44,
  alignment: Alignment.center,
  child: Semantics(
    label: semanticLabel,
    image: true,
    child: SizedBox(
      key: semanticKey,
      width: 44,
      height: 44,
      child: Center(
        child: Container(
          key: const ValueKey('commuter-you-marker-artwork'),
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: dark ? Colors.white : const Color(0xFF171A1F),
            shape: BoxShape.circle,
            border: Border.all(
              color: dark
                  ? const Color(0xFF26313C)
                  : Colors.white.withValues(alpha: 0.22),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: (dark ? Colors.black : Colors.white).withValues(
                  alpha: 0.30,
                ),
                blurRadius: 7,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Icon(
            Icons.location_on_rounded,
            key: ValueKey('commuter-you-marker-glyph'),
            size: 17,
            color: dark ? const Color(0xFF1C2732) : Colors.white,
          ),
        ),
      ),
    ),
  ),
);

const Duration _kNeumorphMotion = Duration(milliseconds: 180);

// The map changes tile source with the theme — pale OSM in light mode, a dark
// basemap in dark mode — so anything drawn *on* it (scalebar, credit, marker
// labels, the route casing) follows [_Pal] through [_mapInkOf] and
// [_mapPillOf] rather than one fixed ink.

/// State colours, used only where a colour carries information — whether a
/// position is fresh, whether a Rider is online, which pin needs a decision.
/// Everything else on screen is blue, grey or white, and these are muted enough
/// to sit on a pale map without shouting over it.
const _kStateVehicle = Color(0xFF189A5B);
const _kStateWaiting = Color(0xFFC98200);
const _kStateAlert = Color(0xFFCF3B34);
const _kStateOffline = Color(0xFF7A879A);

/// What a Rider may upload as their own request tone. The server sniffs the
/// bytes and refuses anything that is not really one of these, so this list is
/// only the file picker's hint.
const _kRingtoneExtensions = ['mp3', 'm4a', 'wav', 'ogg', 'webm'];
const _kRingtoneMaxBytes = 2 * 1024 * 1024;

/// Standard OSM tiles are already pale, so a Google-like map is mostly a matter
/// of pulling the saturation out and nudging the hue cool: land falls to
/// `#e8ebf3`, water to a soft blue, road casings stay *lighter* than the land
/// they cross and labels stay dark.
const _kMapFilterLight = <double>[
  0.77953, 0.20026, 0.02022, 0, -9, // red
  0.05953, 0.92026, 0.02022, 0, -4, // green
  0.05953, 0.20026, 0.74022, 0, 8, // blue
  0, 0, 0, 1, 0, // alpha
];

/// Dim the brightest CARTO Dark Matter roads so the slightly brighter place
/// labels stand out more clearly; near-black land and map overlays stay intact.
const _kCartoDarkLabelFilter = <double>[
  1.08,
  0,
  0,
  0,
  -36,
  0,
  1.08,
  0,
  0,
  -36,
  0,
  0,
  1.08,
  0,
  -36,
  0,
  0,
  0,
  1,
  0,
];

/// Desaturate Positron and increase contrast around white so gray labels and
/// streets get darker while the pale land remains light.
const _kCartoLightLabelFilter = <double>[
  0.3189,
  1.0728,
  0.1083,
  0,
  -127.5,
  0.3189,
  1.0728,
  0.1083,
  0,
  -127.5,
  0.3189,
  1.0728,
  0.1083,
  0,
  -127.5,
  0,
  0,
  0,
  1,
  0,
];

/// Dark mode keeps the very same OSM tiles — every place icon and name on them
/// — and reads them as night by inverting: the black labels turn white, the pale
/// land turns dark, and a half-turn of hue keeps the icons their own colour.
/// The chain is invert → hue-rotate(180°) → brightness(95%) → contrast(90%) →
/// saturate(70%), composed into this one matrix. Its offsets also land OSM's
/// `#f2efe9` land on exactly [_Pal.dark.map] (`#161C24`), so an unloaded tile
/// shows no rectangle. A separate dark basemap was tried and dropped: it carries
/// roads and street names but none of the place icons, so half the map vanished
/// the moment the theme switched.
const _kMapFilterDark = <double>[
  0.28895, -1.03938, -0.10466, 0, 224.82, // red
  -0.30960, -0.44075, -0.10465, 0, 232.63, // green
  -0.30960, -1.03925, 0.49385, 0, 244.14, // blue
  0, 0, 0, 1, 0, // alpha
];

const _kTileUrlLight = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

const _kCartoToken = String.fromEnvironment('CARTO_ACCESS_TOKEN');
const _kCartoLightUrl =
    'https://basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png';
const _kCartoDarkUrl =
    'https://basemaps.cartocdn.com/rastertiles/dark_all/{z}/{x}/{y}.png';
const _kCartoDarkLabelsUrl =
    'https://basemaps.cartocdn.com/rastertiles/dark_only_labels/{z}/{x}/{y}.png';

/// Returns a CARTO raster basemap for the active theme, adding the optional key
/// only when one is configured. [token] keeps provider selection testable
/// without embedding a credential in source or test fixtures.
String? _cartoProxyBaseUrl() {
  if (!kIsWeb) return null;

  final appUri = Uri.base;
  if (!appUri.path.endsWith('/frontend/build/web/')) return null;

  final apiBase = appUri
      .resolve('../../../backend/api')
      .toString()
      .replaceFirst(RegExp(r'/$'), '');
  return '$apiBase/map/carto';
}

String cartoBasemapUrl({required bool dark, String? token}) {
  final access = token ?? _kCartoToken;
  final proxy = _cartoProxyBaseUrl();
  if (proxy != null) {
    return '$proxy/${dark ? 'dark_all' : 'voyager'}/{z}/{x}/{y}.png';
  }

  final base = dark ? _kCartoDarkUrl : _kCartoLightUrl;
  return access.isEmpty ? base : '$base?key=$access';
}

String cartoDarkLabelsUrl({String? token}) {
  final access = token ?? _kCartoToken;
  final proxy = _cartoProxyBaseUrl();
  if (proxy != null) {
    return '$proxy/dark_only_labels/{z}/{x}/{y}.png';
  }

  return access.isEmpty
      ? _kCartoDarkLabelsUrl
      : '$_kCartoDarkLabelsUrl?key=$access';
}

bool cartoBasemapTokenConfigured({String? token}) =>
    (token ?? _kCartoToken).isNotEmpty;

String mapAttributionForUrl(String tileUrl) {
  if (tileUrl.contains('cartocdn.com')) {
    return '© CARTO · © OpenStreetMap contributors';
  }
  if (tileUrl.contains('api.mapbox.com')) {
    return '© Mapbox · © OpenStreetMap contributors';
  }
  return '© OpenStreetMap contributors';
}

// Mapbox's navigation styles are the map Waze's own web view is drawn from —
// roads first, land muted, and the route colour that reads against it. A style
// is authenticated by the token in the tile URL itself, so `--dart-define=
// MAPBOX_ACCESS_TOKEN=…` is what switches the app over; until one is compiled
// in, [mapboxBasemapUrl] answers null and both maps keep drawing the same OSM
// tiles, pale by day and inverted by night, rather than a field of error
// tiles. The bundle is public, so the token has to be restricted to this
// domain upstream.
const _kMapboxToken = String.fromEnvironment('MAPBOX_ACCESS_TOKEN');
const _kMapboxStyleDay = 'mapbox/navigation-day-v1';
const _kMapboxStyleNight = 'mapbox/navigation-night-v1';

/// The navigation-style tile URL for [dark], or null when no token was built in.
/// 256-pixel tiles, so flutter_map's camera maths and every saved zoom keep
/// meaning the same ground scale as they do on the OSM tiles. [token] exists so
/// the shape can be checked without a token compiled into the test build.
String? mapboxBasemapUrl({required bool dark, String? token}) {
  final access = token ?? _kMapboxToken;
  if (access.isEmpty) return null;
  return 'https://api.mapbox.com/styles/v1/'
      '${dark ? _kMapboxStyleNight : _kMapboxStyleDay}'
      '/tiles/256/{z}/{x}/{y}?access_token=$access';
}

List<String> _mapTileSources({required bool dark, String? cartoToken}) {
  final cartoUrl = cartoBasemapUrl(dark: dark, token: cartoToken);
  final mapboxUrl = mapboxBasemapUrl(dark: dark);
  return [
    cartoUrl,
    ?mapboxUrl,
    _kTileUrlLight,
    'https://tile.openstreetmap.de/{z}/{x}/{y}.png',
    'https://a.tile.openstreetmap.fr/osmfr/{z}/{x}/{y}.png',
  ];
}

/// Stable identity for the provider/fallback sequence used by the current
/// theme. Tile failure indices belong to this sequence, not to every theme.
String mapTileSourceSequenceKey({required bool dark, String? cartoToken}) =>
    '${dark ? 'dark' : 'light'}\u001F${_mapTileSources(dark: dark, cartoToken: cartoToken).join('\u001F')}';

int resetMapTileSourceIndexForSequence({
  required String sequenceKey,
  required String? previousSequenceKey,
  required int currentIndex,
}) => previousSequenceKey == sequenceKey ? currentIndex : 0;

bool shouldAdvanceMapTileSource({
  required int failedSourceIndex,
  required int sourceCount,
}) => failedSourceIndex >= 0 && failedSourceIndex < sourceCount - 1;

// The sheets that slide up over a dashboard always sit on the map, never on the
// page, so they share one rounded top rather than re-declaring it four times.
const ShapeBorder _kModalSheetShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
);

// Login surfaces: crisp light hero canvas over a pure white bottom sheet,
// following a unified monochrome black-and-white palette for both Passenger
// and Rider.
const _kLoginSurface = Color(0xFFFFFFFF);
const _kLoginMuted = Color(0xFF6B7280);
const _kLoginInk = Color(0xFF111317);
const _kLoginAccent = Color(0xFF111317);
const _kLoginBackdrop = Color(0xFFF3F4F6);
const _kLoginBorder = Color(0xFFE5E7EB);

// The commuter booking sheet starts hidden; the rider dashboard opens at peek.
// A swipe up from the bottom edge brings a hidden panel in. The peek is measured
// to clear the sheet handle, the title and one status line on a 720px phone.
const double _kSheetHidden = 0.0;
const double _kSheetPeek = 0.18;
const double _kSheetHalf = 0.45;
const double _kSheetFull = 1.0;
const double _kCommuterSplitSheet = 0.50;
const double _kCommuterActiveTripSheet = 0.35;
const double _kCommuterActiveTripMap = 0.65;
const double _kCommuterCurrentPlaceLabelRefreshMeters = 150;

/// The height the closed panel leaves at the bottom of a stage: the grabber
/// alone, so nothing that sits over the sheet's resting edge has to be moved
/// twice as the panel opens and closes.
const double _kSheetGrabberInset = 46;

// The tab ids, in the order they were first handed out. Home is the map a trip
// is tracked on, and every existing `_navIndex == _kNavHome` comparison keeps
// its meaning; the overview — the screen a sign-in lands on — takes the next id
// so nothing that was measured against these numbers has to be re-read.
const int _kNavHistory = 0;
const int _kNavNotifications = 1;
const int _kNavHome = 2;
const int _kNavMessages = 3;
const int _kNavProfile = 4;
const int _kNavOverview = 5;
const int _kNavLoad = 6;
const int _kNavTabCount = 7;
const int _kNavFavorites = 7;

// How long a closed ride stays announced on the dashboard — completed or
// cancelled. Long enough that the confirmation is still on screen after a
// reload or a backgrounded tab, short enough that it is never mistaken for a
// live ride.
const Duration _kRideClosureNoticeWindow = Duration(minutes: 30);

// How often a dashboard with no trip on it asks whether the inbox or the points
// balance moved. An administrator's top-up is the event that has to arrive by
// itself, and 20 seconds is well inside anyone's patience while staying cheaper
// than the 15-second poll a live trip already runs.
const Duration _kNoticePollInterval = Duration(seconds: 20);

// The first browser reading is a coarse network estimate — often 100 m or more
// off. Sampling keeps whichever reading the device reported tightest.
const double _kGoodFixMeters = 25;

// Desktop browsers can take ten seconds or more for a first Wi-Fi positioning
// lookup, and a window shorter than that turns "still working" into a timeout
// that blocks the booking. Polls after the first reuse the held fix, so this
// only ever delays the very first reading.
const Duration _kFixSamplingWindow = Duration(seconds: 12);
const Duration _kFixRecoveryWindow = Duration(seconds: 6);

// A reading older than this is the device's cache, not where the person stands
// now, and the server stamps recorded_at from its own clock.
const Duration _kMaxFixAge = Duration(minutes: 2);

// A stationary device's position watch stays silent, so a periodic refresh has
// nothing new to wait for: Chrome will not hand out a second fix inside the
// sampling window and the poll times out. Re-reporting the newest fix held
// keeps current_locations fresh — the server stamps recorded_at with its own
// clock — while staying well inside the matching window it guards.
const Duration _kPositionReuseWindow = Duration(minutes: 5);

// A reading inside the two uncertainties added together is the same place, so
// only a much tighter one may refine the pin — and not once the pin already
// holds a good fix. Without this, successive estimates of one room walk the
// pointer a few metres at a time and the drift stays invisible until someone
// zooms in.
const double _kAccuracyRefineFactor = 0.6;

// City traffic, with room for a highway stretch: a jump further than this from
// where the pointer sits, in the time since that fix, has not been driven. It is
// a network estimate changing towers, and one report of it is not enough to
// move the pointer.
const double _kMaxPlausibleMetresPerSecond = 25;

// Time plausibility alone is not enough: a stationary device scatters 50-200 m
// report to report, and at 25 m/s a 12-second poll interval permits a 300 m
// jump every time. So a leap is taken on a timer only when the last few reports
// describe a drive — the person covered most of the straight line between the
// first and the last of them, instead of wandering around one room.
const int _kReportWindow = 4;
const double _kDrivePathRatio = 0.7;

// How far the point the server holds has to be from this device's own pin before
// it is worth dragging the camera with it. Under this, the accurate device is
// describing the same street and the pin can just move quietly.
const double _kSharedFixReframeMeters = 100;

abstract interface class AppStorage {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
  Future<String?> readPersistent(String key);
  Future<void> writePersistent(String key, String value);
}

class SecureAppStorage implements AppStorage {
  // Web tabs of the same origin share localStorage, so a Commuter and a Rider
  // opened side by side would restore whichever token was written last and both
  // tabs would end up the same role. sessionStorage is per tab.
  SecureAppStorage({
    this._storage = const FlutterSecureStorage(
      webOptions: WebOptions(useSessionStorage: true),
    ),
    this._persistentStorage = const FlutterSecureStorage(
      webOptions: WebOptions(useSessionStorage: false),
    ),
  });

  final FlutterSecureStorage _storage;
  final FlutterSecureStorage _persistentStorage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);

  @override
  Future<String?> readPersistent(String key) =>
      _persistentStorage.read(key: key);

  @override
  Future<void> writePersistent(String key, String value) =>
      _persistentStorage.write(key: key, value: value);
}

void main() {
  runApp(const IbsRidesApp());
}

class IbsRidesApp extends StatefulWidget {
  const IbsRidesApp({super.key, this.storage, this.api});

  final AppStorage? storage;
  final IbsRideApi? api;

  @override
  State<IbsRidesApp> createState() => _IbsRidesAppState();
}

/// The seed the tonal palettes are built from; the roles below override the
/// generated primaries so the app lands on one readable blue in both modes
/// rather than whatever the tonal ramp happens to offer.
const _kBrandSeed = Color(0xFF2F6FE0);

/// Every button in the app shares one silhouette: a 16 px radius that matches
/// the panels it sits on, a 50 px body so it is a thumb target, and heavier
/// text so the label reads as the thing to act on.
const _kBtnShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(16)),
);

/// ThemeData is expensive to build (two tonal palettes each), so the app's
/// light and dark themes are created once instead of on every rebuild. Both
/// are assembled from the same parts and differ only in [_Pal], which is what
/// lets a single toggle move every tab — including the dashboard chrome — from
/// white-on-grey to dark-grey-on-white.
///
/// Public because a dashboard cannot be mounted without this palette: every
/// surface, pill and map tint reads it through [_Pal.of], so a test that wants
/// to render one builds it in here rather than around it.
ThemeData appThemeFor(Brightness brightness) {
  final pal = brightness == Brightness.dark ? _Pal.dark : _Pal.light;
  final dark = brightness == Brightness.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: _kBrandSeed,
        brightness: brightness,
      ).copyWith(
        primary: pal.accent,
        onPrimary: pal.onAccent,
        secondary: pal.accent,
        onSecondary: pal.onAccent,
        surface: pal.raised,
        onSurface: pal.ink,
        onSurfaceVariant: pal.muted,
        outline: pal.muted,
        // A single red cannot carry destructive text in both modes: the mid red
        // that reads on white falls under 3:1 on the dark slab. Light mode gets
        // the deep red, dark mode the pastel, with ink to match.
        error: dark ? const Color(0xFFFF8A80) : const Color(0xFFBE3428),
        onError: dark ? const Color(0xFF420E09) : const Color(0xFFFFFFFF),
      );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? pal.surface : const Color(0xFFF4F7FB),
    splashFactory: InkRipple.splashFactory,
    extensions: [pal],
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        borderSide: BorderSide(color: pal.muted.withValues(alpha: 0.35)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        borderSide: BorderSide(color: pal.ink.withValues(alpha: dark ? 0.14 : 0.11)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        borderSide: BorderSide(color: pal.accent, width: 1.8),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      labelStyle: TextStyle(
        letterSpacing: 0.2,
        fontWeight: FontWeight.w500,
        color: pal.muted,
      ),
      hintStyle: TextStyle(color: pal.muted.withValues(alpha: 0.85)),
      iconColor: pal.muted,
      filled: true,
      fillColor: dark
          ? pal.recess.withValues(alpha: 0.72)
          : pal.surface.withValues(alpha: 0.65),
    ),
    cardTheme: CardThemeData(
      color: pal.raised,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        side: BorderSide(color: pal.ink.withValues(alpha: dark ? 0.10 : 0.07)),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: pal.ink.withValues(alpha: dark ? 0.10 : 0.08),
      thickness: 1,
      space: 1,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: pal.muted,
      textColor: pal.ink,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: pal.raised,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(26)),
        side: BorderSide(color: pal.ink.withValues(alpha: dark ? 0.12 : 0.06)),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: pal.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: _kModalSheetShape,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: dark ? pal.raised : pal.ink,
      contentTextStyle: TextStyle(
        color: dark ? pal.ink : const Color(0xFFF8FAFC),
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
      ),
      behavior: SnackBarBehavior.floating,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        side: dark
            ? BorderSide(color: pal.ink.withValues(alpha: 0.14))
            : BorderSide.none,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        side: WidgetStatePropertyAll(
          BorderSide(color: pal.ink.withValues(alpha: dark ? 0.16 : 0.12)),
        ),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return pal.accent.withValues(alpha: dark ? 0.22 : 0.12);
          }
          return Colors.transparent;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return pal.accent;
          }
          return pal.muted;
        }),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
        ),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: pal.accent,
      linearTrackColor: pal.muted.withValues(alpha: 0.22),
      circularTrackColor: pal.muted.withValues(alpha: 0.22),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: pal.accent,
        foregroundColor: pal.onAccent,
        disabledBackgroundColor: pal.muted.withValues(alpha: 0.28),
        disabledForegroundColor: pal.muted,
        shape: _kBtnShape,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        minimumSize: const Size(0, 52),
        elevation: 0,
        shadowColor: pal.lo,
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 15,
          letterSpacing: 0.1,
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: pal.raised,
        foregroundColor: pal.ink,
        shape: _kBtnShape,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        minimumSize: const Size(0, 52),
        elevation: 2,
        shadowColor: pal.lo,
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 15,
          letterSpacing: 0.1,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: pal.ink,
        side: BorderSide(color: pal.ink.withValues(alpha: dark ? 0.18 : 0.15)),
        shape: _kBtnShape,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        minimumSize: const Size(0, 52),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 15,
          letterSpacing: 0.1,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: pal.accent,
        shape: _kBtnShape,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 14,
          letterSpacing: 0.1,
        ),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: pal.ink, shape: _kBtnShape),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: pal.raised,
      foregroundColor: pal.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: pal.ink,
        fontSize: 20,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
      ),
    ),
  );
}

final ThemeData _kAppTheme = appThemeFor(Brightness.light);

final ThemeData _kAppDarkTheme = appThemeFor(Brightness.dark);

/// The sign-in page is a white card whether or not the app is in dark mode —
/// it is drawn before the stored preference has been read — so it borrows the
/// light theme wholesale and re-pins only the surfaces the card paints on.
/// Built once, because the form redraws on every keystroke.
final ThemeData _kLoginTheme = _kAppTheme.copyWith(
  colorScheme: _kAppTheme.colorScheme.copyWith(
    primary: _kLoginAccent,
    onPrimary: Colors.white,
    surface: _kLoginSurface,
    onSurface: _kLoginInk,
    onSurfaceVariant: _kLoginMuted,
    outline: _kLoginMuted,
  ),
  textTheme: _kAppTheme.textTheme.apply(
    bodyColor: _kLoginInk,
    displayColor: _kLoginInk,
  ),
);

class _RoleSwitchBanner extends StatefulWidget {
  const _RoleSwitchBanner({
    super.key,
    required this.role,
    required this.onDismissed,
  });

  final String role;
  final VoidCallback onDismissed;

  @override
  State<_RoleSwitchBanner> createState() => _RoleSwitchBannerState();
}

class _RoleSwitchBannerState extends State<_RoleSwitchBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _dismissTimer;

  double _relativeLuminance(Color color) {
    double linearize(int channel) {
      final value = channel / 255;
      return value <= 0.04045
          ? value / 12.92
          : pow((value + 0.055) / 1.055, 2.4).toDouble();
    }

    return 0.2126 * linearize(color.red) +
        0.7152 * linearize(color.green) +
        0.0722 * linearize(color.blue);
  }

  double _contrastRatio(Color foreground, Color background) {
    final first = _relativeLuminance(foreground);
    final second = _relativeLuminance(background);
    final lighter = max(first, second);
    final darker = min(first, second);
    return (lighter + 0.05) / (darker + 0.05);
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
      reverseDuration: const Duration(milliseconds: 220),
    )..addStatusListener(_handleAnimationStatus);
    _controller.forward();
    _dismissTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) _controller.reverse();
    });
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed) widget.onDismissed();
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = _Pal.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final isRider = widget.role == 'Rider';
    final accent = isRider ? _kStateVehicle : palette.accent;
    final accentForeground = isRider
        ? Theme.of(context).brightness == Brightness.dark
              ? const Color(0xFF70DDA0)
              : const Color(0xFF126B42)
        : palette.accent;
    final activeBackground = Color.alphaBlend(
      accent.withValues(alpha: 0.08),
      palette.raised,
    );
    final statusForeground =
        _contrastRatio(accentForeground, palette.raised) >= 4.5 &&
            _contrastRatio(accentForeground, activeBackground) >= 4.5
        ? accentForeground
        : palette.ink;
    final checkForeground =
        _contrastRatio(Colors.white, accent) >=
            _contrastRatio(palette.ink, accent)
        ? Colors.white
        : palette.ink;
    final icon = isRider ? Icons.two_wheeler_rounded : Icons.person_rounded;
    final headline = 'Now signed in as a ${widget.role}';

    return Semantics(
      liveRegion: true,
      container: true,
      child: AnimatedBuilder(
        animation: _controller,
        child: Material(
          color: palette.raised,
          elevation: 9,
          shadowColor: accent.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(18),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: accent.withValues(alpha: 0.24)),
              borderRadius: BorderRadius.circular(18),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: 4,
                    child: ColoredBox(color: accent),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 11, 13, 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'ACCOUNT SWITCHED',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: statusForeground,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.85,
                                      height: 1.15,
                                    ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: accent.withValues(alpha: 0.2),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.check_circle_rounded,
                                    color: statusForeground,
                                    size: 12,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'ACTIVE',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: statusForeground,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.4,
                                          height: 1,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            SizedBox(
                              width: 42,
                              height: 42,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          accent.withValues(alpha: 0.17),
                                          accent.withValues(alpha: 0.06),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(13),
                                      border: Border.all(
                                        color: accent.withValues(alpha: 0.16),
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: accent.withValues(alpha: 0.08),
                                          blurRadius: 10,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: SizedBox.expand(
                                      child: Icon(
                                        icon,
                                        color: accent,
                                        size: 23,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    right: -3,
                                    bottom: -3,
                                    child: Container(
                                      width: 16,
                                      height: 16,
                                      decoration: BoxDecoration(
                                        color: accent,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: palette.raised,
                                          width: 2,
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.check_rounded,
                                        color: checkForeground,
                                        size: 10,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                headline,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(
                                      color: palette.ink,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.15,
                                      height: 1.2,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        builder: (context, child) {
          if (reduceMotion) return child!;
          return Opacity(
            opacity: Curves.easeOut.transform(_controller.value),
            child: Transform.translate(
              offset: Offset(
                0,
                -18 * (1 - Curves.easeOutCubic.transform(_controller.value)),
              ),
              child: child,
            ),
          );
        },
      ),
    );
  }
}

class _RiderAvailabilityBanner extends StatefulWidget {
  const _RiderAvailabilityBanner({
    super.key,
    required this.online,
    required this.onDismissed,
  });

  final bool online;
  final VoidCallback onDismissed;

  @override
  State<_RiderAvailabilityBanner> createState() =>
      _RiderAvailabilityBannerState();
}

class _RiderAvailabilityBannerState extends State<_RiderAvailabilityBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _dismissTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
      reverseDuration: const Duration(milliseconds: 220),
    )..addStatusListener(_handleAnimationStatus);
    _controller.forward();
    _dismissTimer = Timer(const Duration(seconds: 3), _dismiss);
  }

  void _dismiss() {
    _dismissTimer?.cancel();
    if (!mounted) return;
    if (_controller.status == AnimationStatus.reverse ||
        _controller.status == AnimationStatus.dismissed) {
      return;
    }
    _controller.reverse();
  }

  void _handleAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed) widget.onDismissed();
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = _Pal.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final online = widget.online;
    final accent = online ? _kStateVehicle : _kStateOffline;
    final accentForeground = online
        ? (isDark ? const Color(0xFF70DDA0) : const Color(0xFF126B42))
        : (isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569));
    final icon = online
        ? Icons.sensors
        : Icons.power_settings_new_rounded;
    final headline = online ? 'You are now online' : 'You are now offline';
    final subtitle = online
        ? 'Ready to receive nearby passenger requests.'
        : 'Ride requests are paused while you are offline.';
    final badgeLabel = online ? 'ONLINE' : 'OFFLINE';

    return Semantics(
      liveRegion: true,
      container: true,
      child: AnimatedBuilder(
        animation: _controller,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Material(
              color: palette.raised,
              elevation: 9,
              shadowColor: accent.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(18),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: accent.withValues(alpha: 0.28)),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(17),
                  child: Stack(
                    children: [
                      Positioned(
                        left: 0,
                        top: 0,
                        bottom: 0,
                        width: 4,
                        child: ColoredBox(color: accent),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 10, 10, 11),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'RIDER STATUS',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: accentForeground,
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.85,
                                          height: 1.15,
                                        ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: 0.10),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: accent.withValues(alpha: 0.24),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 7,
                                        height: 7,
                                        decoration: BoxDecoration(
                                          color: accent,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        badgeLabel,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                              color: accentForeground,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: 0.4,
                                              height: 1,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 4),
                                InkWell(
                                  onTap: _dismiss,
                                  borderRadius: BorderRadius.circular(999),
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: Icon(
                                      Icons.close_rounded,
                                      size: 16,
                                      color: palette.muted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: accent.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: accent.withValues(alpha: 0.20),
                                    ),
                                  ),
                                  child: Icon(
                                    icon,
                                    color: accentForeground,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 11),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        headline,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                              color: palette.ink,
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: -0.15,
                                              height: 1.2,
                                            ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: palette.muted,
                                          fontSize: 12,
                                          height: 1.25,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        builder: (context, child) {
          if (reduceMotion) return child!;
          return Opacity(
            opacity: Curves.easeOut.transform(_controller.value),
            child: Transform.translate(
              offset: Offset(
                0,
                -18 * (1 - Curves.easeOutCubic.transform(_controller.value)),
              ),
              child: child,
            ),
          );
        },
      ),
    );
  }
}

class _IbsRidesAppState extends State<IbsRidesApp> {
  late final IbsRideApi _api = widget.api ?? IbsRideApi();
  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();
  late final AppStorage _storage = widget.storage ?? SecureAppStorage();
  RideSession? _session;
  Map<String, dynamic>? _riderRegistrationUser;
  bool _sessionLoading = true;
  bool _darkMode = false;
  DateTime? _themeOverrideUntil;
  Timer? _themeTimer;
  bool _mapChat = false;
  String _locale = 'en';
  Color _userAccent = _kDefaultAccent;
  String? _restoreError;
  String? _roleSwitchNotice;
  int _roleSwitchNoticeGeneration = 0;

  @override
  void initState() {
    super.initState();
    _darkMode = _isDarkModeTime(DateTime.now());
    _themeTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => unawaited(_refreshTimeBasedTheme()),
    );
    unawaited(_restoreSession());
  }

  Future<void> _applyDashboardCustomization(String role) async {
    if (!{'CLP', 'CLB'}.contains(role)) {
      _dashboardMarkerUrl = null;
      return;
    }
    try {
      final customization = await _api.dashboardCustomization();
      final accentValue = int.tryParse(
        '${customization['accent_hex'] ?? 'FF1D63D8'}',
        radix: 16,
      );
      if (accentValue != null) {
        _userAccent = Color(accentValue);
      }
      final markerPath = '${customization['marker_path'] ?? ''}'.trim();
      _dashboardMarkerUrl = markerPath.isEmpty
          ? null
          : _resolvedDashboardMarkerUrl(markerPath);
      final appearance = '${customization['appearance'] ?? 'auto'}';
      final now = DateTime.now();
      if (appearance == 'light' || appearance == 'dark') {
        final dark = appearance == 'dark';
        _darkMode = dark;
        _themeOverrideUntil = _nextThemeBoundary(now);
      } else {
        _themeOverrideUntil = null;
        _darkMode = _isDarkModeTime(now);
      }
      if (mounted) setState(() {});
    } on ApiException {
      // Keep the existing preference if customization is unavailable.
    }
  }

  Future<void> _restoreSession() async {
    try {
      final now = DateTime.now();
      final automaticDarkMode = _isDarkModeTime(now);
      final savedTheme = await _storage.read('ibs-theme-mode');
      final savedDarkMode = switch (savedTheme) {
        'dark' => true,
        'light' => false,
        _ => null,
      };
      _darkMode = savedDarkMode ?? automaticDarkMode;
      _themeOverrideUntil =
          savedDarkMode != null && savedDarkMode != automaticDarkMode
          ? _nextThemeBoundary(now)
          : null;
      _mapChat = await _storage.read('ibs-map-chat') == 'on';
      final token = await _storage.read('ibs-session-token');
      if (token != null && token.isNotEmpty) {
        _api.restoreToken(token);
        final user = await _api.currentUser();
        _session = RideSession(token: token, user: user);
        final userId = user['id'];
        // Restore per-user locale preference.
        final savedLocale = await _storage.read('ibs-language-$userId');
        if (savedLocale != null && savedLocale.isNotEmpty) {
          _locale = savedLocale;
        }
        // Restore per-user accent first, then role customization overrides it.
        final savedAccent = await _storage.read('ibs-user-accent-$userId');
        if (savedAccent != null && savedAccent.isNotEmpty) {
          final v = int.tryParse(savedAccent, radix: 16);
          if (v != null) _userAccent = Color(v);
        }
        await _applyDashboardCustomization('${user['role'] ?? ''}');
      }
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        _api.clearSession();
        await _storage.delete('ibs-session-token');
      } else {
        _restoreError = error.message;
      }
    } on PlatformException {
      _restoreError = 'Secure session storage is unavailable on this device.';
    } finally {
      if (mounted) setState(() => _sessionLoading = false);
    }
  }

  Future<void> _handleAuthenticated(RideSession session) async {
    await _storage.write('ibs-session-token', session.token);
    // Load per-user preferences for the newly signed-in account.
    final userId = session.user['id'];
    final savedLocale = await _storage.read('ibs-language-$userId');
    await _applyDashboardCustomization('${session.user['role'] ?? ''}');
    if (mounted) {
      setState(() {
        _session = session;
        _locale = (savedLocale != null && savedLocale.isNotEmpty)
            ? savedLocale
            : 'en';
      });
    }
  }

  Future<void> _handleAccountRoleChanged(Map<String, dynamic> user) async {
    final session = _session;
    if (session == null || !mounted) return;
    final previousRole = session.user['role'];
    final nextRole = user['role'];
    setState(() {
      _session = RideSession(token: session.token, user: user);
      if (previousRole != nextRole) {
        _roleSwitchNotice = switch (nextRole) {
          'CLP' => 'Rider',
          'CLB' => 'Passenger',
          _ => null,
        };
        _roleSwitchNoticeGeneration++;
      }
    });
    await _applyDashboardCustomization('${nextRole ?? ''}');
  }

  void _openRiderRegistration(Map<String, dynamic> user) {
    if (!mounted) return;
    setState(() => _riderRegistrationUser = user);
  }

  void _closeRiderRegistration() {
    if (!mounted) return;
    setState(() => _riderRegistrationUser = null);
  }

  Future<void> _handleSignedOut() async {
    try {
      await _storage.delete('ibs-session-token');
    } finally {
      if (mounted) {
        setState(() {
          _session = null;
          _locale = 'en';
          _userAccent = _kDefaultAccent;
          _roleSwitchNotice = null;
          _roleSwitchNoticeGeneration++;
        });
      }
    }
  }

  Future<void> _toggleTheme() async {
    final nextDarkMode = !_darkMode;
    setState(() {
      _darkMode = nextDarkMode;
      _themeOverrideUntil = _nextThemeBoundary(DateTime.now());
    });
    try {
      await _storage.write('ibs-theme-mode', nextDarkMode ? 'dark' : 'light');
    } on PlatformException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Theme preference could not be saved.')),
        );
      }
    }
  }

  Future<void> _refreshTimeBasedTheme() async {
    final now = DateTime.now();
    final overrideUntil = _themeOverrideUntil;
    if (overrideUntil != null && now.isBefore(overrideUntil)) return;

    _themeOverrideUntil = null;
    final automaticDarkMode = _isDarkModeTime(now);
    if (_darkMode == automaticDarkMode || !mounted) return;

    setState(() => _darkMode = automaticDarkMode);
    try {
      await _storage.write('ibs-theme-mode', 'auto');
    } on PlatformException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Theme preference could not be saved.')),
        );
      }
    }
  }

  Future<void> _toggleMapChat(bool enabled) async {
    if (_mapChat == enabled) return;
    setState(() => _mapChat = enabled);
    try {
      await _storage.write('ibs-map-chat', enabled ? 'on' : 'off');
    } on PlatformException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Chat preference could not be saved on this device.'),
          ),
        );
      }
    }
  }

  Future<void> _changeLocale(String code) async {
    if (_locale == code) return;
    setState(() => _locale = code);
    final userId = _session?.user['id'];
    if (userId == null) return;
    try {
      await _storage.write('ibs-language-$userId', code);
    } on PlatformException {
      // non-fatal: preference shows in-session but won't persist.
    }
  }

  Future<void> _changeUserAccent(Color accent) async {
    setState(() => _userAccent = accent);
    final userId = _session?.user['id'];
    if (userId == null) return;
    try {
      // Store as 8-digit hex (ARGB), always fully opaque.
      final hex = accent.toARGB32().toRadixString(16).padLeft(8, '0');
      await _storage.write('ibs-user-accent-$userId', hex);
    } on PlatformException {
      // non-fatal.
    }
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_tr(_locale, 'theme_saved'))));
    }
  }

  Future<void> _resetUserAccent() async {
    final userId = _session?.user['id'];
    if (userId == null) return;

    // Delete the stored custom accent
    try {
      await _storage.delete('ibs-user-accent-$userId');
    } on PlatformException {
      // non-fatal.
    }

    // Reset to default accent and force rebuild
    setState(() {
      _userAccent = _kDefaultAccent;
    });

    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_tr(_locale, 'theme_reset'))));
    }
  }

  @override
  void dispose() {
    _themeTimer?.cancel();
    _api.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use a custom accent theme when the user has picked one; otherwise fall
    // back to the standard app-level themes.
    final bool hasCustomAccent =
        _userAccent.toARGB32() != _kDefaultAccent.toARGB32();
    final ThemeData lightTheme = hasCustomAccent
        ? appThemeWithAccent(_userAccent, Brightness.light)
        : _kAppTheme;
    final ThemeData darkTheme = hasCustomAccent
        ? appThemeWithAccent(_userAccent, Brightness.dark)
        : _kAppDarkTheme;

    return MaterialApp(
      scaffoldMessengerKey: _scaffoldMessengerKey,
      title: 'IBS-RIDES',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
      builder: (context, child) {
        final role = _roleSwitchNotice;
        final generation = _roleSwitchNoticeGeneration;
        return Stack(
          fit: StackFit.expand,
          children: [
            if (child != null) child,
            if (role != null)
              Positioned(
                top: 0,
                left: 16,
                right: 16,
                child: SafeArea(
                  bottom: false,
                  child: KeyedSubtree(
                    key: ValueKey(generation),
                    child: _RoleSwitchBanner(
                      key: const ValueKey('role-switch-banner'),
                      role: role,
                      onDismissed: () {
                        if (!mounted ||
                            _roleSwitchNoticeGeneration != generation) {
                          return;
                        }
                        setState(() => _roleSwitchNotice = null);
                      },
                    ),
                  ),
                ),
              ),
          ],
        );
      },
      home: _sessionLoading
          ? const Scaffold(
              // The mid tone of the sign-in backdrop, so restoring a session
              // does not flash a light screen before the form appears. This is
              // painted by the widget that *provides* the theme, so its own
              // context is above MaterialApp and cannot read the palette.
              backgroundColor: Color(0xFF1A222D),
              body: Center(
                child: SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: _kBrandSeed,
                  ),
                ),
              ),
            )
          : _session == null
          ? LoginPage(
              api: _api,
              storage: _storage,
              initialError: _restoreError,
              onAuthenticated: _handleAuthenticated,
            )
          : _riderRegistrationUser != null
          ? RiderApplicationForm(
              key: const ValueKey('rider-registration-screen'),
              api: _api,
              user: _riderRegistrationUser!,
              onBack: _closeRiderRegistration,
              onSubmitted: _closeRiderRegistration,
            )
          : switch (_session!.user['role']) {
              'CLB' => CommuterDashboard(
                key: ValueKey(_session!.user['id']),
                initialTab: _kNavOverview,
                api: _api,
                storage: _storage,
                user: _session!.user,
                onSignedOut: _handleSignedOut,
                onRoleChanged: _handleAccountRoleChanged,
                onRiderRegistrationRequested: _openRiderRegistration,
                darkMode: _darkMode,
                onToggleTheme: _toggleTheme,
                mapChat: _mapChat,
                onToggleMapChat: _toggleMapChat,
                locale: _locale,
                onChangeLocale: _changeLocale,
                userAccent: _userAccent,
                onChangeAccent: _changeUserAccent,
                onResetAccent: _resetUserAccent,
              ),
              'CLP' => RiderDashboard(
                key: ValueKey(_session!.user['id']),
                api: _api,
                storage: _storage,
                user: _session!.user,
                onSignedOut: _handleSignedOut,
                onRoleChanged: _handleAccountRoleChanged,
                darkMode: _darkMode,
                onToggleTheme: _toggleTheme,
                mapChat: _mapChat,
                onToggleMapChat: _toggleMapChat,
                locale: _locale,
                onChangeLocale: _changeLocale,
                userAccent: _userAccent,
                onChangeAccent: _changeUserAccent,
                onResetAccent: _resetUserAccent,
              ),
              _ => RoleHome(
                key: ValueKey(_session!.user['id']),
                api: _api,
                storage: _storage,
                user: _session!.user,
                onSignedOut: _handleSignedOut,
                onRoleChanged: _handleAccountRoleChanged,
                darkMode: _darkMode,
                onToggleTheme: _toggleTheme,
                mapChat: _mapChat,
                onToggleMapChat: _toggleMapChat,
                locale: _locale,
                onChangeLocale: _changeLocale,
                userAccent: _userAccent,
                onChangeAccent: _changeUserAccent,
                onResetAccent: _resetUserAccent,
              ),
            },
    );
  }

  bool _isDarkModeTime(DateTime time) => time.hour < 6 || time.hour >= 18;

  DateTime _nextThemeBoundary(DateTime time) {
    if (time.hour < 6) {
      return DateTime(time.year, time.month, time.day, 6);
    }
    if (time.hour < 18) {
      return DateTime(time.year, time.month, time.day, 18);
    }
    return DateTime(time.year, time.month, time.day + 1, 6);
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({
    required this.api,
    required this.storage,
    required this.onAuthenticated,
    this.initialError,
    super.key,
  });

  final IbsRideApi api;
  final AppStorage storage;
  final Future<void> Function(RideSession) onAuthenticated;
  final String? initialError;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String? _selectedRole;

  /// The card lit up in the chooser. Tapping a card now selects it rather than
  /// opening the form straight away, so `Continue` can sit under the pair.
  String _pickedRole = 'CLB';
  bool _usePinLogin = false;
  bool _busy = false;
  bool _showPassword = false;
  String? _error;

  /// Held as final widget instances: rebuilding a Lottie loader re-parses its
  /// composition, and these never change. They loop, so nothing sits frozen
  /// mid-gesture during login.
  late final Widget _commuterHero = _loginMascot(
    'assets/commuter.lottie',
    width: 240,
    height: 196,
    key: const ValueKey('hero-commuter'),
  );
  late final Widget _riderHero = _loginMascot(
    'assets/rider.lottie',
    width: 240,
    height: 196,
    key: const ValueKey('hero-rider'),
  );

  /// The boundary is what makes looping affordable: without it a frame of the
  /// mascot repaints the whole sign-in page sixty times a second.
  Widget _loginMascot(
    String asset, {
    double width = 220,
    double height = 180,
    Key? key,
  }) => RepaintBoundary(
    child: Lottie.asset(
      asset,
      key: key,
      width: width,
      height: height,
      fit: BoxFit.contain,
      repeat: true,
    ),
  );

  @override
  void initState() {
    super.initState();
    _error = widget.initialError;
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _activeIsRider => (_selectedRole ?? _pickedRole) == 'CLP';

  Color get _activeAccent => _kLoginAccent;

  Color get _activeBackdrop => _kLoginBackdrop;

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final session = await widget.api.login(
        _email.text,
        _password.text,
        portalRole: _selectedRole!,
        accountIdLogin: _usePinLogin,
      );
      if (session.user['role'] != _selectedRole) {
        try {
          await widget.api.logout();
        } on ApiException {
          widget.api.clearSession();
        } on TimeoutException {
          widget.api.clearSession();
        }
        throw ApiException(
          'This account is not registered as a ${_selectedRole == 'CLP' ? 'Rider' : 'Passenger'}. Choose the correct account type and try again.',
        );
      }
      await widget.onAuthenticated(session);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on PlatformException {
      if (mounted) {
        setState(
          () => _error =
              'Secure session storage is unavailable. Sign-in could not be saved.',
        );
      }
    } on TimeoutException {
      if (mounted) setState(() => _error = 'The sign-in request timed out.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRider = _activeIsRider;
    final accent = _activeAccent;
    final theme = _kLoginTheme.copyWith(
      colorScheme: _kLoginTheme.colorScheme.copyWith(primary: accent),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: _kLoginSurface,
        body: AnimatedContainer(
          duration: const Duration(milliseconds: 360),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_activeBackdrop, _activeBackdrop, _kLoginSurface],
              stops: const [0.0, 0.54, 0.72],
            ),
          ),
          child: SafeArea(
            key: const ValueKey('login-content'),
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxHeight < 700;
                final wide = constraints.maxWidth >= 520;
                final horizontalPad = wide ? 24.0 : 0.0;
                final sheetContent = _buildLoginSurface(
                  theme: theme,
                  compact: compact,
                  wide: wide,
                  child: AnimatedSize(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: _RiseFade(
                      key: ValueKey(_selectedRole),
                      child: _selectedRole == null
                          ? _buildRoleSelection(theme, compact: compact)
                          : _buildSignInForm(
                              theme,
                              isRider: isRider,
                              accent: accent,
                            ),
                    ),
                  ),
                );

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            22,
                            compact ? 8 : 14,
                            22,
                            0,
                          ),
                          child: _RiseFade(
                            slide: 6,
                            duration: const Duration(milliseconds: 300),
                            child: _buildBrandHeader(
                              compact: compact,
                              accent: accent,
                            ),
                          ),
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            reverse: !compact && _selectedRole == null,
                            padding: EdgeInsets.fromLTRB(
                              horizontalPad,
                              compact ? 4 : 8,
                              horizontalPad,
                              wide ? 20 : 0,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildHero(
                                  compact: compact || _selectedRole != null,
                                  isRider: isRider,
                                ),
                                sheetContent,
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Centered hero artwork resting directly above the white sheet, smoothly
  /// cross-fading and scaling as the user toggles between Commuter and Rider.
  Widget _buildHero({required bool compact, required bool isRider}) {
    final heroHeight = compact ? 132.0 : 216.0;
    return SizedBox(
      height: heroHeight,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: compact ? 8 : 14,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 340),
              curve: Curves.easeOutCubic,
              width: compact ? 150 : 210,
              height: compact ? 20 : 26,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: _kLoginInk.withValues(alpha: 0.10),
                    blurRadius: 22,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 20,
              vertical: compact ? 4 : 10,
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.93, end: 1.0).animate(
                    animation,
                  ),
                  child: child,
                ),
              ),
              child: FittedBox(
                key: ValueKey(isRider ? 'hero-rider-box' : 'hero-commuter-box'),
                fit: BoxFit.contain,
                child: isRider ? _riderHero : _commuterHero,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandHeader({required bool compact, required Color accent}) {
    final mark = compact ? 30.0 : 34.0;
    return Row(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          width: mark,
          height: mark,
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.route_rounded,
            color: Colors.white,
            size: mark * 0.56,
          ),
        ),
        const SizedBox(width: 9),
        Text(
          'IBS-RIDES',
          style: TextStyle(
            color: _kLoginInk,
            fontSize: compact ? 18.5 : 21,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
            height: 1.05,
          ),
        ),
      ],
    );
  }

  /// Pure white rounded bottom sheet mirroring the Login.mp4 welcome card.
  Widget _buildLoginSurface({
    required ThemeData theme,
    required bool compact,
    required bool wide,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _kLoginSurface,
        borderRadius: wide
            ? BorderRadius.circular(30)
            : const BorderRadius.vertical(top: Radius.circular(30)),
        border: Border.all(
          color: _kLoginBorder.withValues(alpha: wide ? 0.9 : 0.65),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140F172A),
            blurRadius: 28,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: Theme(
        data: theme,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              compact ? 18 : 22,
              compact ? 16 : 20,
              compact ? 18 : 22,
              compact ? 16 : 22,
            ),
            child: Form(
              key: _formKey,
              child: AutofillGroup(child: child),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleSelection(ThemeData theme, {required bool compact}) {
    final isRider = _pickedRole == 'CLP';
    const accent = _kLoginAccent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _LoginRoleSwitcher(
          isRider: isRider,
          onChanged: (riderSelected) => setState(() {
            _pickedRole = riderSelected ? 'CLP' : 'CLB';
            _error = null;
          }),
        ),
        SizedBox(height: compact ? 12 : 16),
        _LoginPerkCard(isRider: isRider, compact: compact),
        SizedBox(height: compact ? 14 : 18),
        AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          height: compact ? 48 : 52,
          decoration: BoxDecoration(
            color: _busy ? accent.withValues(alpha: 0.45) : accent,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.22),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _busy ? null : _openSignIn,
              child: const Center(
                child: Text(
                  'Continue',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAcOutlinedButton({double height = 52}) => OutlinedButton(
    onPressed: () {},
    style: OutlinedButton.styleFrom(
      backgroundColor: _kLoginSurface,
      foregroundColor: _kLoginInk,
      minimumSize: Size.fromHeight(height),
      side: const BorderSide(color: _kLoginBorder, width: 1.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text.rich(
          TextSpan(
            style: TextStyle(
              fontFamily: 'serif',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -1.3,
            ),
            children: [
              TextSpan(
                text: 'A',
                style: TextStyle(color: _kLoginInk),
              ),
              TextSpan(
                text: '&',
                style: TextStyle(color: Color(0xFFD97706)),
              ),
              TextSpan(
                text: 'C',
                style: TextStyle(color: Color(0xFF15803D)),
              ),
            ],
          ),
          semanticsLabel: 'A and C',
        ),
        const SizedBox(width: 9),
        const Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'Continue with A&C',
              style: TextStyle(
                color: _kLoginInk,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  void _openSignIn() => setState(() {
    _selectedRole = _pickedRole;
    _error = null;
  });

  Widget _buildSignInForm(
    ThemeData theme, {
    required bool isRider,
    required Color accent,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: _kLoginInk,
                minimumSize: const Size(0, 38),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                visualDensity: VisualDensity.compact,
              ),
              onPressed: _busy
                  ? null
                  : () => setState(() {
                      _pickedRole = _selectedRole ?? _pickedRole;
                      _selectedRole = null;
                      _usePinLogin = false;
                      _error = null;
                    }),
              icon: const Icon(Icons.arrow_back_rounded, size: 18),
              label: const Text('Change account type'),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isRider
                        ? Icons.two_wheeler_rounded
                        : Icons.directions_car_filled_rounded,
                    size: 14,
                    color: accent,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    isRider ? 'Rider' : 'Passenger',
                    style: TextStyle(
                      color: accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _LoginSteps(current: 1, accent: accent),
        const SizedBox(height: 16),
        Text(
          'Sign in as ${isRider ? 'Rider' : 'Passenger'}.',
          style: theme.textTheme.headlineSmall?.copyWith(
            color: _kLoginInk,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          isRider
              ? 'Manage requests, trips, and availability.'
              : 'Find a ride and follow your trip.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: _kLoginMuted,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 16),
        if (_selectedRole == 'CLP' || _selectedRole == 'CLB') ...[
          SegmentedButton<bool>(
            style: ButtonStyle(
              shape: WidgetStatePropertyAll(
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              side: const WidgetStatePropertyAll(
                BorderSide(color: _kLoginBorder),
              ),
              backgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return accent;
                }
                return const Color(0xFFF7F8FA);
              }),
              foregroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return Colors.white;
                }
                return _kLoginMuted;
              }),
              textStyle: const WidgetStatePropertyAll(
                TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
            ),
            segments: const [
              ButtonSegment<bool>(
                value: false,
                icon: Icon(Icons.email_outlined, size: 17),
                label: Text('Email'),
              ),
              ButtonSegment<bool>(
                value: true,
                icon: Icon(Icons.badge_outlined, size: 17),
                label: Text('Account ID'),
              ),
            ],
            selected: {_usePinLogin},
            onSelectionChanged: _busy
                ? null
                : (selection) => setState(() {
                    _usePinLogin = selection.first;
                    _email.clear();
                    _password.clear();
                    _error = null;
                  }),
          ),
          const SizedBox(height: 16),
        ],
        TextFormField(
          controller: _email,
          keyboardType: _usePinLogin
              ? TextInputType.number
              : TextInputType.emailAddress,
          textCapitalization: TextCapitalization.none,
          autocorrect: false,
          enableSuggestions: false,
          maxLength: _usePinLogin ? 20 : null,
          decoration: _loginInputDecoration(
            accent: accent,
            label: _usePinLogin ? 'Account ID' : 'Email address',
            hint: _usePinLogin ? '0001' : 'you@example.com',
            icon: _usePinLogin ? Icons.badge_outlined : Icons.email_outlined,
          ).copyWith(counterText: ''),
          autofillHints: _usePinLogin ? null : const [AutofillHints.username],
          textInputAction: TextInputAction.next,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: _kLoginInk,
            letterSpacing: 0.2,
            fontWeight: FontWeight.w500,
          ),
          validator: (value) {
            final identifier = value?.trim() ?? '';
            if (_usePinLogin) {
              return RegExp(r'^\d{4,20}$').hasMatch(identifier)
                  ? null
                  : 'Enter your numeric Account ID.';
            }
            return identifier.contains('@')
                ? null
                : 'Enter a valid email address.';
          },
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _password,
          obscureText: !_showPassword,
          keyboardType: _usePinLogin
              ? TextInputType.number
              : TextInputType.text,
          maxLength: _usePinLogin ? 6 : null,
          autocorrect: false,
          enableSuggestions: false,
          autofillHints: _usePinLogin ? null : const [AutofillHints.password],
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _signIn(),
          style: theme.textTheme.bodyLarge?.copyWith(
            color: _kLoginInk,
            letterSpacing: 0.2,
            fontWeight: FontWeight.w500,
          ),
          decoration:
              _loginInputDecoration(
                accent: accent,
                label: _usePinLogin ? 'Login PIN' : 'Password',
                icon: _usePinLogin ? Icons.pin_outlined : Icons.lock_outline,
              ).copyWith(
                counterText: '',
                suffixIcon: IconButton(
                  tooltip: _showPassword ? 'Hide password' : 'Show password',
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                  icon: Icon(
                    _showPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: _kLoginMuted,
                  ),
                ),
              ),
          validator: (value) {
            final credential = value ?? '';
            if (_usePinLogin) {
              return RegExp(r'^\d{6}$').hasMatch(credential)
                  ? null
                  : 'Enter your 6-digit Login PIN.';
            }
            return credential.isEmpty ? 'Enter your password.' : null;
          },
        ),
        if (_error != null) ...[
          const SizedBox(height: 14),
          _RiseFade(
            key: ValueKey('error-$_error'),
            slide: 6,
            duration: const Duration(milliseconds: 200),
            child: _ErrorMessage(_error!),
          ),
        ],
        const SizedBox(height: 18),
        FilledButton(
          onPressed: _busy ? null : _signIn,
          style: FilledButton.styleFrom(
            backgroundColor: accent,
            foregroundColor: Colors.white,
            disabledBackgroundColor: accent.withValues(alpha: 0.45),
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 160),
            child: _busy
                ? const SizedBox(
                    key: ValueKey('busy'),
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Sign in', key: ValueKey('idle')),
          ),
        ),
        if (!isRider) ...[
          const SizedBox(height: 12),
          const _LoginOrDivider(),
          const SizedBox(height: 12),
          _buildAcOutlinedButton(height: 50),
        ],
      ],
    );
  }

  InputDecoration _loginInputDecoration({
    required Color accent,
    required String label,
    String? hint,
    required IconData icon,
  }) => InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: Icon(icon, color: _kLoginMuted, size: 19),
    filled: true,
    fillColor: const Color(0xFFF7F8FA),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: _kLoginBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: accent, width: 1.7),
    ),
    labelStyle: const TextStyle(
      color: _kLoginMuted,
      fontSize: 14,
      fontWeight: FontWeight.w500,
    ),
  );
}

/// Short rise-and-fade used across the sign-in flow. The opacity floor keeps
/// the child hit-testable from the very first frame, so a fast tap still lands.
class _RiseFade extends StatelessWidget {
  const _RiseFade({
    this.slide = 10,
    this.duration = const Duration(milliseconds: 240),
    required this.child,
    super.key,
  });

  final double slide;
  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween<double>(begin: 0.0, end: 1.0),
    duration: duration,
    curve: Curves.easeOutCubic,
    builder: (context, progress, child) => Opacity(
      opacity: 0.35 + 0.65 * progress,
      child: Transform.translate(
        offset: Offset(0, slide * (1 - progress)),
        child: child,
      ),
    ),
    child: child,
  );
}

/// Sliding two-tab role switcher modeled after Login.mp4 (00:05–00:09):
/// dark charcoal pill for Commuter, rich green pill for Rider.
class _LoginRoleSwitcher extends StatelessWidget {
  const _LoginRoleSwitcher({
    required this.isRider,
    required this.onChanged,
  });

  final bool isRider;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    const activeColor = _kLoginAccent;
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(14),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final halfWidth = constraints.maxWidth / 2;
          return Stack(
            children: [
              AnimatedAlign(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                alignment:
                    isRider ? Alignment.centerRight : Alignment.centerLeft,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  width: halfWidth,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: activeColor,
                    borderRadius: BorderRadius.circular(11),
                    boxShadow: [
                      BoxShadow(
                        color: activeColor.withValues(alpha: 0.24),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: _roleSegment(
                      label: 'Passenger',
                      icon: Icons.directions_car_filled_rounded,
                      selected: !isRider,
                      onTap: () => onChanged(false),
                    ),
                  ),
                  Expanded(
                    child: _roleSegment(
                      label: 'Rider',
                      icon: Icons.two_wheeler_rounded,
                      selected: isRider,
                      onTap: () => onChanged(true),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _roleSegment({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Center(
      child: AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 220),
        style: TextStyle(
          color: selected ? Colors.white : _kLoginMuted,
          fontSize: 13.5,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? Colors.white : _kLoginMuted,
            ),
            const SizedBox(width: 7),
            Text(label),
          ],
        ),
      ),
    ),
  );
}

/// Role highlights card directly beneath the switcher, matching the 3-column
/// perk card shown in Login.mp4 (00:05–00:09).
class _LoginPerkCard extends StatelessWidget {
  const _LoginPerkCard({required this.isRider, required this.compact});

  final bool isRider;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final headline = isRider
        ? 'Drive on your own time'
        : 'Book a ride in a few taps';
    final perks = isRider
        ? const [
            (
              icon: Icons.schedule_rounded,
              tint: _kLoginInk,
              bg: Color(0xFFF3F4F6),
              label: 'Your hours',
            ),
            (
              icon: Icons.near_me_rounded,
              tint: _kLoginInk,
              bg: Color(0xFFF3F4F6),
              label: 'Nearby trips',
            ),
            (
              icon: Icons.bolt_rounded,
              tint: _kLoginInk,
              bg: Color(0xFFF3F4F6),
              label: 'Fast requests',
            ),
          ]
        : const [
            (
              icon: Icons.directions_car_filled_rounded,
              tint: _kLoginInk,
              bg: Color(0xFFF3F4F6),
              label: 'Fast pickup',
            ),
            (
              icon: Icons.my_location_rounded,
              tint: _kLoginInk,
              bg: Color(0xFFF3F4F6),
              label: 'Live tracking',
            ),
            (
              icon: Icons.account_balance_wallet_outlined,
              tint: _kLoginInk,
              bg: Color(0xFFF3F4F6),
              label: 'Load & points',
            ),
          ];

    return Container(
      padding: EdgeInsets.all(compact ? 12 : 15),
      decoration: BoxDecoration(
        color: _kLoginSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _kLoginBorder),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 240),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: Column(
          key: ValueKey(isRider ? 'perks-rider' : 'perks-commuter'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              headline,
              style: TextStyle(
                color: _kLoginInk,
                fontSize: compact ? 13.5 : 14.5,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
              ),
            ),
            SizedBox(height: compact ? 10 : 12),
            Row(
              children: [
                for (var i = 0; i < perks.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: compact ? 8 : 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAFAFB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _kLoginBorder.withValues(alpha: 0.75),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: compact ? 32 : 36,
                            height: compact ? 32 : 36,
                            decoration: BoxDecoration(
                              color: perks[i].bg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              perks[i].icon,
                              size: compact ? 18 : 19,
                              color: perks[i].tint,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            perks[i].label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _kLoginInk,
                              fontSize: compact ? 10.5 : 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The two dashes under the heading. They track which step the sheet is on
/// rather than paging, so they say where in the flow you are.
class _LoginSteps extends StatelessWidget {
  const _LoginSteps({
    required this.current,
    this.accent = _kLoginAccent,
  });

  final int current;
  final Color accent;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final step in const [0, 1])
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          width: step == current ? 28 : 16,
          height: 4,
          margin: EdgeInsets.only(right: step == 0 ? 6 : 0),
          decoration: BoxDecoration(
            color: step == current ? accent : const Color(0xFFE5E7EB),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
    ],
  );
}

/// The hairline-and-word rule between the two calls to action.
class _LoginOrDivider extends StatelessWidget {
  const _LoginOrDivider();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Container(height: 1, color: _kLoginBorder)),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 10),
        child: Text(
          'or',
          style: TextStyle(
            color: _kLoginMuted,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      Expanded(child: Container(height: 1, color: _kLoginBorder)),
    ],
  );
}

class RoleHome extends StatefulWidget {
  const RoleHome({
    required this.api,
    required this.storage,
    required this.user,
    required this.onSignedOut,
    this.onRoleChanged,
    this.onRiderRegistrationRequested,
    this.initialTab = _kNavOverview,
    this.darkMode = false,
    this.onToggleTheme,
    this.mapChat = false,
    this.onToggleMapChat,
    this.locale = 'en',
    this.onChangeLocale,
    this.userAccent = _kDefaultAccent,
    this.onChangeAccent,
    this.onResetAccent,
    super.key,
  });

  final IbsRideApi api;
  final AppStorage storage;
  final Map<String, dynamic> user;
  final Future<void> Function() onSignedOut;
  final Future<void> Function(Map<String, dynamic> user)? onRoleChanged;
  final ValueChanged<Map<String, dynamic>>? onRiderRegistrationRequested;
  final int initialTab;
  final bool darkMode;
  final VoidCallback? onToggleTheme;
  final bool mapChat;
  final ValueChanged<bool>? onToggleMapChat;

  /// BCP-47 language code for this user's preferred language.
  final String locale;

  /// Called when the user picks a new language from their profile.
  final ValueChanged<String>? onChangeLocale;

  /// The user's custom accent color (defaults to the brand blue).
  final Color userAccent;

  /// Called when the user saves a new accent color from the theme customizer.
  final ValueChanged<Color>? onChangeAccent;

  /// Called when the user resets the accent to the default blue.
  final VoidCallback? onResetAccent;

  @override
  State<RoleHome> createState() => _RoleHomeState();
}

class _RoleHomeState extends State<RoleHome>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  AnimationController? _mainMapCameraAnimController;
  Timer? _mainMapCameraAnimTimer;
  int _mainMapAnimGen = 0;
  bool _destinationCameraAnimating = false;
  bool _bottomNavHidden = false;
  double _commuterSheetOverlayPx = 0.0;
  bool? _riderAvailabilityBannerOnline;
  int _riderAvailabilityBannerGeneration = 0;
  final _DashboardMapController _mapController = _DashboardMapController();
  final GlobalKey _mapKey = GlobalKey();
  final GlobalKey _navigationPerspectiveTransformKey = GlobalKey();

  /// The drawer with the destinations that left the bottom bar is opened and
  /// closed from callbacks rather than from a build, so it is reached by key:
  /// this State's own context sits above its Scaffold, where `Scaffold.of`
  /// would find nothing.
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();
  final ScrollController _commuterSplitSheetScrollController =
      ScrollController();
  final TextEditingController _destinationController = TextEditingController();
  final FocusNode _destinationFocusNode = FocusNode();
  final FocusNode _overviewDestinationFocusNode = FocusNode();
  final TextEditingController _commuterPickupController =
      TextEditingController();
  final FocusNode _commuterPickupFocusNode = FocusNode();

  /// Pointers touching the map right now. A pinch is two of these, and the
  /// flag's own drag recognizer has to know the difference.
  int _pointersOnMap = 0;
  List<Map<String, dynamic>> _rides = [];
  int _rideHistoryTotalCount = 0;
  int _completedRideCount = 0;
  int _cancelledRideCount = 0;
  List<Map<String, dynamic>> _rideRequests = [];
  List<Map<String, dynamic>> _notifications = [];

  /// The points this account holds. A ride is charged to it the moment a Rider
  /// accepts, so the figure can be negative when the points run out.
  String _pointsBalance = '0.00';

  /// What moved the balance, newest first. The transaction list shows
  /// reversals; the popup reads the reason out of the notification.
  List<Map<String, dynamic>> _pointsTransactions = [];

  /// Per-user wallet card design, freeze state, monthly limit, and controls.
  _WalletCardConfig _walletCardConfig = const _WalletCardConfig();

  /// This account's top-up requests, newest first. Each transaction row is a
  /// receipt: the amount sent, when it was sent, and when points were awarded.
  List<Map<String, dynamic>> _topupHistory = [];
  List<Map<String, dynamic>> _nearbyRequests = [];
  List<Map<String, dynamic>> _nearbyRiders = [];
  List<String> _nearbyRiderVehicleTypes = [];
  final Map<int, Map<String, dynamic>> _nearbyRiderRatings = {};
  final Map<int, String> _commuterRiderRandomGenders = {};
  final Random _commuterRiderGenderRandom = Random();
  final Set<int> _nearbyRiderRatingAttempts = {};
  final Set<int> _nearbyRiderRatingLoads = {};
  List<Offset> _riderPinOffsets = const [];
  List<Map<String, dynamic>> _nearbyCommuters = [];
  List<Map<String, dynamic>> _destinationSuggestions = [];
  List<Map<String, dynamic>> _commuterPickupSuggestions = [];
  List<Map<String, dynamic>> _commuterSavedPlaces = [];
  Map<String, dynamic>? _activeRideDetails;
  LatLng? _currentLocation;
  String? _riderCurrentLocationLabel;
  LatLng? _riderCurrentLocationLabelPoint;
  int _riderCurrentLocationLabelGeneration = 0;
  double? _currentAccuracyMeters;
  Position? _latestPosition;

  /// The fix the pointer is actually showing, kept apart from [_latestPosition]
  /// so a reading that was refused never becomes the reference the next one is
  /// measured against.
  Position? _pinnedFix;

  /// The last few reports evaluated, whatever was done with them. A leap too
  /// large to have been driven only takes the map when the reports around it
  /// trace a drive rather than the scatter of one room.
  final List<Position> _recentReports = [];

  Position? get _lastReport =>
      _recentReports.isEmpty ? null : _recentReports.last;

  /// Set by the locate control while it works, and cleared when it finishes.
  /// A deliberate tap is the one moment the app may not answer from memory:
  /// this flag steps aside the cached fix, the send throttle, the settle gate,
  /// and the rule that says nothing moves the camera after the last fix.
  bool _pinForced = false;

  /// Once the person has moved the map themselves, nothing moves it for them
  /// again — least of all the first fix arriving a few seconds later.
  bool _cameraMovedByHand = false;
  bool _locationPollInFlight = false;
  String? _locationErrorShown;
  LatLng? _pickup;
  LatLng? _commuterPickupOverride;
  String? _commuterPickupLabel;
  int _commuterPickupGeocodeGeneration = 0;
  LatLng? _commuterCurrentLocationLabelPoint;
  int _commuterCurrentLocationLabelGeneration = 0;
  LatLng? _destination;
  LatLng? _assignedRiderLocation;
  double _assignedRiderHeading = 0;
  LatLng? _mapCenter;
  int? _commuterMapFocusedRequestId;

  String _commuterRandomRiderGender(int? riderId) {
    if (riderId == null || riderId <= 0) {
      return _commuterRiderGenderRandom.nextBool() ? 'F' : 'M';
    }
    return _commuterRiderRandomGenders.putIfAbsent(
      riderId,
      () => _commuterRiderGenderRandom.nextBool() ? 'F' : 'M',
    );
  }

  List<LatLng>? _routePoints;
  String? _routeKey;
  double? _routeMeters;
  double? _dropoffMeters;
  List<LatLng>? _dropoffPoints;
  String? _dropoffKey;

  /// Third-person view, Rider only. On, the map turns to put the way the
  /// vehicle is going at the top of the screen and the road ahead is read as
  /// instructions instead of a line.
  bool _tppEnabled = false;

  /// The course successive fixes trace while the device reports no heading —
  /// browsers never do, and neither does the fix the server hands back. Null
  /// until the vehicle has actually moved somewhere.
  double? _courseHeading;

  /// The route the navigation view speaks from, including its turns. Empty
  /// until a stepped route has been fetched for the leg being driven.
  NavigationRoute _navigationRoute = NavigationRoute.empty;
  ({LatLng point, DateTime at})? _speedAnchor;
  double? _rideSpeedMetersPerSecondValue;
  String? _destinationLabel;

  /// True while the drop-off on screen is the one storage handed back at load,
  /// untouched since. A finished trip's pin is only stale in exactly that case,
  /// so this is what keeps a fresh search from being mistaken for one.
  bool _destinationRestored = false;
  Offset? _destinationDragPosition;
  Offset _destinationDragAnchorOffset = Offset.zero;
  Timer? _destinationEdgePanTimer;
  double _mapZoom = 14;
  bool _busy = false;
  final Map<int, String> _loadingOperations = {};
  int _nextLoadingOperationId = 0;
  final Random _bookingRandom = Random.secure();
  int _bookingSequence = 0;
  final Set<String> _issuedRideRequestIdempotencyKeys = {};
  bool _online = false;
  int? _dismissedActiveRidePreviewId;
  bool _commuterBannerMinimized = false;
  int? _commuterBannerRideId;
  int? _acknowledgedScheduledBannerRideId;

  Map<String, dynamic>? get _commuterBannerRide {
    if (_role == 'CLB' && _activeRides.isNotEmpty) return _activeRides.first;
    final ackId = _acknowledgedScheduledBannerRideId;
    if (ackId == null) return null;
    for (final ride in _rides) {
      if (_intValue(ride['id']) != ackId) continue;
      final status = normalizeRideStatus(ride['status']);
      if (const [
        'Scheduled',
        'Accepted',
        'Arriving',
        'In Progress',
      ].contains(status)) {
        return ride;
      }
    }
    return null;
  }

  bool get _showLiveTripBanner =>
      _commuterBannerRide != null &&
      (_role == 'CLB' || _acknowledgedScheduledBannerRideId != null);

  bool get _hasImminentScheduledRide {
    final now = DateTime.now().toUtc();
    for (final ride in _rides) {
      final status = normalizeRideStatus(ride['status']);
      if (!const ['Scheduled', 'Accepted', 'Arriving'].contains(status)) {
        continue;
      }
      final pickup = _parseUtcTimestamp(ride['scheduled_pickup_at']);
      if (pickup == null) continue;
      final seconds = pickup.difference(now).inSeconds;
      if (seconds >= -60 && seconds <= 120) return true;
    }
    return false;
  }
  bool _available = false;
  bool _approved = false;
  bool _mapReady = false;
  int _mapTileSourceIndex = 0;
  String? _mapTileSourceSequenceKey;
  bool _choosingRider = false;
  bool _riderSelectionSheetOpen = false;
  bool _riderMapFilterExpanded = false;
  String? _riderVehicleFilter;
  bool _ridersFramed = false;
  bool _draggingDestination = false;
  bool _searchingDestination = false;
  bool _refreshInProgress = false;
  final Set<int> _promptedRequestIds = {};
  bool _incomingRequestDialogOpen = false;
  String? _ringtonePath;
  RideRingtonePlayer? _ringtonePlayer;

  /// The account's success and revert/cancel cues for ride outcomes and top-ups,
  /// falling back to the operator's defaults when no personal clip is selected.
  String? _noticeSuccessSound;
  String? _noticeRevertSound;
  String? _messageSound;
  String? _scheduledRideReminderSound;
  bool _scheduledRideReminderMuted = false;
  String? _error;
  StreamSubscription<Position>? _locationSubscription;
  Timer? _riderLocationTimer;
  Timer? _riderIdleFixTimer;
  Timer? _ridePollTimer;
  Duration? _ridePollInterval;
  Timer? _noticePollTimer;
  Timer? _unreadPollTimer;
  Timer? _commuterLocationTimer;
  Timer? _riderDiscoveryTimer;
  Timer? _scheduledRideReminderTimer;
  final Set<int> _scheduledRideReminderShownIds = <int>{};
  final Set<int> _scheduledRideAcceptanceShownIds = <int>{};
  final Set<int> _arrivalNoticeSentRideIds = <int>{};
  bool _scheduledRideReminderDialogOpen = false;

  /// The commuter's own live position watch — see [_startCommuterWatch].
  StreamSubscription<Position>? _commuterWatch;
  Timer? _riderRequestTimer;
  Timer? _assignedLocationTimer;
  Timer? _assignedLocationInterpolationTimer;
  Timer? _destinationSearchTimer;
  Timer? _commuterPickupSearchTimer;
  bool _placeSearchBusy = false;
  ({String query, int generation})? _placeSearchPending;
  int _destinationSearchGeneration = 0;
  final Map<String, List<Map<String, dynamic>>> _placeSearchResults = {};
  DateTime? _lastLocationUpdate;
  DateTime? _positionPostedAt;
  int? _locationStreamDistance;
  Duration? _riderLocationInterval;
  int? _trackedRideId;
  int? _selectedRiderId;
  Map<String, dynamic>? _selectedRiderSnapshot;
  bool _commuterRefreshInFlight = false;
  bool _nearbyRiderLoadInProgress = false;
  bool _commuterFollowingAssignedRider = false;
  bool _requestRefreshInProgress = false;
  bool _commuterFullMapView = false;
  bool _commuterMapExpanded = false;
  bool _commuterFullMapFieldsVisible = true;
  bool _searchingCommuterPickup = false;
  bool _commuterPickupSearchBusy = false;
  String? _commuterPickupSearchPending;

  // The commuter's destination route drawn on the full-screen map.
  List<LatLng> _commuterPreviewRoute = const [];
  bool _commuterPreviewRouteLoading = false;
  bool _hasFreshLocation = false;
  bool _bookingPanelOpen = false;
  bool _sheetAtFull = false;
  bool _sheetAnimating = false;
  bool _hasCompletedInitialRefresh = false;
  int? _sheetSyncedRideId;
  int? _closedRideId;
  int? _shownCompletionRideId;
  int? _shownCancellationRideId;
  int? _ratingPromptRideId;

  /// Highest points notification this device has already popped.
  int? _shownPointsNoticeId;
  int? _dismissedCompletionRideId;
  int? _shownRideRejectedNoticeId;
  int _unreadMessageCount = 0;
  DateTime? _scheduledPickupAt;
  bool _commuterScheduleModeSelected = false;
  bool _commuterGroupRideSelected = false;
  bool _mapChatOpen = false;
  bool _permissionPromptUsed = false;
  DateTime? _notificationsFetchedAt;

  /// Sign-in lands on the overview, not on the map: the map is what a Commuter
  /// opens by booking and a Rider opens by going online.
  final Set<int> _visitedTabs = {};
  int _navIndex = _kNavOverview;
  bool _commuterFavoritesVisible = false;
  Timer? _persistTimer;
  String? _riderVehicleType;
  Map<String, dynamic> _riderVehicleDetails = {};
  String? _photoPath;
  bool _locating = false;

  String get _role => widget.user['role'] as String? ?? '';

  void _applyPhotoPath(String? path) {
    setState(() => _photoPath = path);
    widget.user['photo_path'] = path;
  }

  String get _displayName =>
      '${widget.user['first_name'] ?? ''} ${widget.user['last_name'] ?? ''}'
          .trim();

  List<Map<String, dynamic>> get _activeRides => _rides
      .where(
        (ride) => const [
          'Accepted',
          'Arriving',
          'In Progress',
        ].contains(normalizeRideStatus(ride['status'])),
      )
      .toList(growable: false);

  int _rideProgressRank(Object? status) =>
      switch (normalizeRideStatus(status)) {
        'Scheduled' => -1,
        'Accepted' => 0,
        'Arriving' => 1,
        'In Progress' => 2,
        _ => -1,
      };

  void _setRideStatusLocally(int rideId, String status) {
    _rides = [
      for (final ride in _rides)
        if (_intValue(ride['id']) == rideId)
          {...ride, 'status': normalizeRideStatus(status)}
        else
          ride,
    ];
    final details = _activeRideDetails;
    if (details != null && _intValue(details['id']) == rideId) {
      _activeRideDetails = {...details, 'status': normalizeRideStatus(status)};
    }
  }

  bool get _thirdPersonViewActive => _tppEnabled && _role == 'CLP';

  bool get _immersiveRiderNavigation =>
      _thirdPersonViewActive &&
      _activeRides.isNotEmpty &&
      _navIndex == _kNavHome;

  Map<String, dynamic>? get _selectedRider {
    final riderId = _selectedRiderId;
    if (riderId == null) return null;
    final snapshot = _selectedRiderSnapshot;
    for (final rider in _nearbyRiders) {
      if (_intValue(rider['id']) == riderId) {
        return {
          ...rider,
          if (snapshot != null && _intValue(snapshot['id']) == riderId)
            ...snapshot,
          'id': riderId,
          for (final field in const [
            'latitude',
            'longitude',
            'distance_meters',
          ])
            if (rider.containsKey(field)) field: rider[field],
        };
      }
    }
    return snapshot != null && _intValue(snapshot['id']) == riderId
        ? snapshot
        : null;
  }

  LatLng? get _ridePickupPoint {
    final details = _activeRideDetails;
    if (details == null) return null;
    return _coordinatePoint(
      details['pickup_latitude'],
      details['pickup_longitude'],
    );
  }

  LatLng? get _rideDestinationPoint {
    final details = _activeRideDetails;
    if (details == null) return null;
    return _coordinatePoint(
      details['destination_latitude'],
      details['destination_longitude'],
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _photoPath = widget.user['photo_path'] as String?;
    _navIndex = _role == 'CLP' && widget.initialTab == _kNavOverview
        ? _kNavHome
        : widget.initialTab;
    _visitedTabs.add(_navIndex);
    unawaited(_initializeDashboard());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) return;
    // Browsers throttle timers in a hidden tab, so the shared position can age
    // past the server's matching window before the next tick fires. Post again
    // as soon as the app is visible instead of waiting for the timer.
    _lastLocationUpdate = null;
    // Timers are frozen in a hidden tab, so the reply another tab just sent is
    // still uncounted on this one. Ask for the number straight away instead of
    // waiting for the next tick to be allowed to run.
    _syncUnreadPolling(kick: true);
    // The same reason for the inbox and the ledger: points an administrator
    // added while this tab sat hidden should be on screen the moment it is not.
    unawaited(_pollNotices());
    if (_role == 'CLB') {
      unawaited(_refreshCommuterLocationAndRiders());
      return;
    }
    unawaited(
      _online || _activeRides.isNotEmpty
          ? _pollRiderLocation()
          : _captureLocalPosition(),
    );
    // A hidden tab's 15-second poll is frozen while the browser keeps the tab
    // in the background, so pull whatever the other tab just sent the moment
    // this one becomes visible again.
    if (_online && _activeRides.isEmpty) {
      unawaited(_refreshNearbyRequests());
      unawaited(_refreshNearbyCommuters());
    }
  }

  String get _dashboardStateKey => 'ibs-dashboard-${widget.user['id']}';

  String get _commuterSavedPlacesKey =>
      'ibs-commuter-saved-places-${widget.user['id']}';

  String get _commuterSavedPlacesPendingKey =>
      'ibs-commuter-saved-places-pending-${widget.user['id']}';

  /// Which ride this device last threw a popup for.
  String get _shownCompletionKey =>
      'ibs-completion-shown-v2-${widget.user['id']}';

  /// The same for a cancelled trip, kept separately from completions.
  String get _shownCancellationKey =>
      'ibs-cancellation-shown-v2-${widget.user['id']}';

  /// And the same for points movements, which are a different story: an admin
  /// adding points can happen on any day a ride does not.
  String get _shownPointsKey => 'ibs-points-shown-${widget.user['id']}';

  String get _walletCardConfigKey =>
      'ibs-wallet-card-config-${widget.user['id']}';

  Future<void> _restoreWalletCardConfig() async {
    try {
      final raw = await widget.storage.readPersistent(_walletCardConfigKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic> && mounted) {
        setState(() {
          _walletCardConfig = _WalletCardConfig.fromJson(decoded);
        });
      }
    } catch (_) {
      // Keep default card configuration if stored JSON is unavailable.
    }
  }

  void _saveWalletCardConfig(_WalletCardConfig config) {
    if (mounted) {
      setState(() => _walletCardConfig = config);
    } else {
      _walletCardConfig = config;
    }
    unawaited(
      widget.storage
          .writePersistent(_walletCardConfigKey, jsonEncode(config.toJson()))
          .catchError((_) {}),
    );
  }

  double _currentMonthWalletSpent() {
    final now = DateTime.now();
    var total = 0.0;
    for (final tx in _pointsTransactions) {
      final at = _parseUtcTimestamp(tx['created_at'])?.toLocal();
      if (at == null || at.year != now.year || at.month != now.month) continue;
      if (tx['entry_type'] != 'Debit') continue;
      final reverted = tx['reverted'] == true || _intValue(tx['reverted']) > 0;
      if (reverted) continue;
      final raw = tx['amount'];
      final amount = raw is num
          ? raw.toDouble()
          : (double.tryParse('$raw') ?? 0.0);
      total += amount.abs();
    }
    return total;
  }

  String _formattedWalletBalance() {
    final raw = '₱$_pointsBalance';
    final match = RegExp(r'\d+(?:\.\d+)?').firstMatch(raw);
    if (match == null) return raw;
    final amount = match.group(0)!;
    final parts = amount.split('.');
    final grouped = parts.first.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    final formatted = parts.length == 1 ? grouped : '$grouped.${parts.last}';
    return raw.replaceRange(match.start, match.end, formatted);
  }

  void _openWalletCardDetail({required Object heroTag}) {
    unawaited(
      Navigator.of(context).push<void>(
        _buildWalletCardDetailRoute(
          heroTag: heroTag,
          month: _kMonthNames[DateTime.now().month - 1],
          formattedBalance: _formattedWalletBalance(),
          accountLabel: _role == 'CLP' ? 'RIDER' : 'PASSENGER',
          user: widget.user,
          monthlySpent: _currentMonthWalletSpent(),
          initialConfig: _walletCardConfig,
          onConfigChanged: _saveWalletCardConfig,
          onTopUp: _openTopupSheet,
        ),
      ),
    );
  }

  Future<void> _initializeDashboard() async {
    await _restoreDashboardState();
    await _restoreWalletCardConfig();
    if (_role == 'CLB') await _restoreCommuterSavedPlaces();
    if (_role == 'CLB' && mounted) {
      // Posts the position first, then lists Riders: the server answers from the
      // shared row, so a reload has nothing to match on until that post lands.
      unawaited(_captureLocalPosition());
      unawaited(_refreshCommuterLocationAndRiders());
      _commuterLocationTimer = Timer.periodic(
        const Duration(seconds: 30),
        (_) => unawaited(_refreshCommuterLocationAndRiders()),
      );
      _startCommuterWatch();
    }
    if (mounted && _role == 'CLP') {
      unawaited(_captureLocalPosition());
    }
    if (mounted) await _refresh();
    if (_role == 'CLB' && mounted) {
      if (_activeRides.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _openMapStage();
        });
      } else {
        setState(() {
          _navIndex = _kNavOverview;
          _visitedTabs.add(_kNavOverview);
          _commuterFullMapView = false;
          _commuterMapExpanded = false;
          _choosingRider = false;
          _riderSelectionSheetOpen = false;
          _bookingPanelOpen = false;
          _sheetAtFull = false;
          _destination = null;
          _destinationLabel = null;
          _destinationController.clear();
        });
      }
    }
    _syncScheduledRideReminder();
    _scheduledRideReminderTimer ??= Timer.periodic(
      const Duration(seconds: 10),
      (_) => _syncScheduledRideReminder(),
    );
  }

  /// Streams the commuter's own position, the way the Rider dashboard has since
  /// the beginning.
  ///
  /// The 30-second poll on its own never produced a live reading: each poll
  /// answered from the five-minute cache, so the pin sat on whichever estimate
  /// the browser volunteered first and the pickup inherited it. The watch is the
  /// only place a tighter or genuinely moved reading arrives; the poll stays for
  /// the rider list and for re-stamping the shared row inside the server's
  /// matching window.
  void _startCommuterWatch() {
    if (_commuterWatch != null) return;
    _commuterWatch =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.bestForNavigation,
            distanceFilter: 5,
          ),
        ).listen(
          (position) => unawaited(_onStreamPosition(position)),
          onError: (Object error) {
            if (mounted) {
              setState(() => _error = 'Location updates stopped: $error');
            }
          },
        );
  }

  void _stopCommuterWatch() {
    // Fire-and-forget, as in dispose(): a stream cancel does not always
    // complete, and neither teardown nor sign-out may wait on it.
    unawaited(_commuterWatch?.cancel());
    _commuterWatch = null;
  }

  Future<void> _restoreDashboardState() async {
    try {
      final shown = await Future.wait([
        widget.storage.read(_shownCompletionKey),
        widget.storage.read(_shownCancellationKey),
        widget.storage.read(_shownPointsKey),
      ]);
      if (mounted) {
        _shownCompletionRideId = int.tryParse(shown[0] ?? '');
        _shownCancellationRideId = int.tryParse(shown[1] ?? '');
        _shownPointsNoticeId = int.tryParse(shown[2] ?? '');
      }
    } on PlatformException {
      // Worst case, a notice can show again after a restart.
    }
    try {
      final saved = await widget.storage.read(_dashboardStateKey);
      if (saved == null) return;
      final decoded = jsonDecode(saved);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Invalid saved dashboard state.');
      }
      LatLng? point(String key) {
        final value = decoded[key];
        if (value is! List || value.length != 2) return null;
        final latitude = value[0];
        final longitude = value[1];
        if (latitude is! num || longitude is! num) return null;
        if (latitude < -90 ||
            latitude > 90 ||
            longitude < -180 ||
            longitude > 180) {
          return null;
        }
        return LatLng(latitude.toDouble(), longitude.toDouble());
      }

      final center = point('mapCenter');
      final zoom = decoded['mapZoom'];
      final currentLocation = point('currentLocation');
      final label = decoded['destinationLabel'];
      if (!mounted) return;
      setState(() {
        // The saved position only says where the camera starts. Reusing it as
        // the live location pins the person where they last stood, and a
        // commuter booking from it sends a pickup they are no longer at.
        _pickup = _role == 'CLB' ? null : point('pickup');
        // A commuter starts each fresh session at the booking form instead of
        // reopening a stale destination selected in the previous session.
        _destination = _role == 'CLB' ? null : point('destination');
        _destinationLabel = _role == 'CLB'
            ? null
            : label is String && label.isNotEmpty
            ? label
            : null;
        _destinationRestored = _destination != null;
        _mapCenter = _role == 'CLB' ? null : center ?? currentLocation;
        _tppEnabled = decoded['tpp'] == true && _role == 'CLP';
        // A rider choice is temporary and must be made from the live map on
        // each booking. Restoring an old choice could skip "Choose a rider".
        _selectedRiderId = null;
        if (zoom is num && zoom >= 2 && zoom <= 20) {
          _mapZoom = zoom.toDouble();
        }
      });
      if (_destinationLabel != null) {
        _invalidateDestinationSearch();
        _destinationController.text = _destinationLabel!;
      } else if (_role == 'CLB') {
        _invalidateDestinationSearch();
        _destinationController.clear();
      }
    } on PlatformException {
      if (mounted) {
        setState(
          () => _error = 'The saved dashboard state could not be restored.',
        );
      }
    } on FormatException {
      await widget.storage.delete(_dashboardStateKey);
    }
  }

  /// Map drags report a position on every animation frame; writing the whole
  /// dashboard snapshot to secure storage that often saturates the platform
  /// channel and makes panning feel heavy. Coalesce the writes instead.
  void _setBottomNavHidden(bool hidden) {
    if (_bottomNavHidden == hidden) return;
    setState(() => _bottomNavHidden = hidden);
    _mainMapCameraAnimTimer?.cancel();
    _mainMapCameraAnimTimer = Timer(const Duration(milliseconds: 400), () {
      _mainMapCameraAnimTimer = null;
      if (!mounted || !_mapReady || _navIndex != _kNavHome) return;
      if (_role == 'CLB' &&
          !_commuterFullMapView &&
          !_choosingRider &&
          _activeRides.isEmpty) {
        if (_destination != null && _commuterPreviewRoute.length >= 2) {
          _fitCommuterPreviewRoute(_commuterPreviewRoute);
        } else if (_destination == null) {
          final target = _currentLocation ?? _commuterBookingPickup;
          if (target != null) {
            _animateMainMapTo(
              target,
              15,
              bottomOverlayPx: isMapLibrePlatformSupported
                  ? _commuterSheetOverlayPx
                  : 0,
            );
          }
        }
      }
    });
  }

  void _scheduleDashboardPersist() {
    _persistTimer?.cancel();
    _persistTimer = Timer(
      const Duration(milliseconds: 400),
      () => unawaited(_persistDashboardState()),
    );
  }

  Future<void> _persistDashboardState() async {
    try {
      List<double>? coordinates(LatLng? point) =>
          point == null ? null : [point.latitude, point.longitude];
      await widget.storage.write(
        _dashboardStateKey,
        jsonEncode({
          'currentLocation': coordinates(_currentLocation),
          'pickup': coordinates(_pickup),
          'destination': coordinates(_destination),
          'destinationLabel': _destinationLabel,
          'mapCenter': coordinates(_mapCenter ?? _currentLocation),
          'mapZoom': _mapZoom,
          'tpp': _tppEnabled,
        }),
      );
    } on PlatformException {
      if (mounted) {
        setState(
          () => _error = 'The dashboard state could not be saved securely.',
        );
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _mainMapCameraAnimTimer?.cancel();
    _mainMapCameraAnimController?.dispose();
    _persistTimer?.cancel();
    _destinationSearchTimer?.cancel();
    _destinationSearchGeneration++;
    _placeSearchPending = null;
    _commuterPickupSearchTimer?.cancel();
    _destinationEdgePanTimer?.cancel();
    _destinationController.dispose();
    _commuterSplitSheetScrollController.dispose();
    _destinationFocusNode.dispose();
    _overviewDestinationFocusNode.dispose();
    _commuterPickupController.dispose();
    _commuterPickupFocusNode.dispose();
    unawaited(_locationSubscription?.cancel());
    _riderLocationTimer?.cancel();
    _riderIdleFixTimer?.cancel();
    _ridePollTimer?.cancel();
    _noticePollTimer?.cancel();
    _unreadPollTimer?.cancel();
    _commuterLocationTimer?.cancel();
    _riderDiscoveryTimer?.cancel();
    _scheduledRideReminderTimer?.cancel();
    _stopCommuterWatch();
    _riderRequestTimer?.cancel();
    _assignedLocationTimer?.cancel();
    _assignedLocationInterpolationTimer?.cancel();
    unawaited(_ringtonePlayer?.dispose());
    super.dispose();
  }

  /// The inbox refreshes far less often than the ride state, and a failure
  /// there must never take the dashboard down with it.
  Future<List<Map<String, dynamic>>> _quietNotifications() async {
    final fetchedAt = _notificationsFetchedAt;
    if (fetchedAt != null &&
        DateTime.now().difference(fetchedAt) < const Duration(seconds: 60)) {
      return _notifications;
    }
    try {
      final payload = await widget.api.notifications();
      // The cue paths ride along with the inbox, so a file dropped on the
      // server is heard from the next poll without a rebuild.
      final sounds = payload['notice_sounds'];
      if (sounds is Map<String, dynamic>) {
        _noticeSuccessSound = sounds['success'] is String
            ? sounds['success'] as String
            : null;
        _noticeRevertSound = sounds['revert'] is String
            ? sounds['revert'] as String
            : null;
        _messageSound = sounds['message'] is String
            ? sounds['message'] as String
            : null;
        _scheduledRideReminderSound = sounds['scheduled_reminder'] is String
            ? sounds['scheduled_reminder'] as String
            : null;
      }
      _notificationsFetchedAt = DateTime.now();
      return _listOfMaps(payload['notifications']) ?? [];
    } on ApiException {
      return _notifications;
    } on TimeoutException {
      return _notifications;
    }
  }

  /// The points figure rides along with the refresh; a read that fails leaves
  /// the last balance on screen instead of emptying the chip.
  Future<Map<String, dynamic>> _quietPoints() async {
    try {
      return await widget.api.points();
    } on ApiException {
      return _pointsPayload;
    } on TimeoutException {
      return _pointsPayload;
    }
  }

  Map<String, dynamic> get _pointsPayload => {
    'balance': _pointsBalance,
    'transactions': _pointsTransactions,
  };

  /// Top-up transactions ride along with the refresh; a failed read keeps the
  /// last list on screen instead of emptying the card.
  Future<List<Map<String, dynamic>>> _quietTopupHistory() async {
    try {
      return await widget.api.topupHistory();
    } on ApiException {
      return _topupHistory;
    } on TimeoutException {
      return _topupHistory;
    }
  }

  Future<Map<String, dynamic>?> _quietRiderAvailability() async {
    if (_role != 'CLP') return null;
    try {
      return await widget.api.riderAvailability();
    } on ApiException {
      return null;
    } on TimeoutException {
      return null;
    }
  }

  /// Records a just-submitted top-up so its receipt shows immediately; the next
  /// poll reconciles the status once the administrator decides it.
  void _recordNewTopup(Map<String, dynamic> row) {
    final id = row['id'];
    setState(() {
      _topupHistory = [
        row,
        ..._topupHistory.where((existing) => existing['id'] != id),
      ];
    });
  }

  Future<void> _refresh({bool silent = false}) async {
    if (_refreshInProgress) return;
    _refreshInProgress = true;
    final isInitialRefresh = !_hasCompletedInitialRefresh;
    final loadingOperation = !silent && !_busy
        ? _beginLoadingOverlay('Refreshing your dashboard')
        : null;
    final previousRideId = _activeRides.isEmpty
        ? null
        : _intValue(_activeRides.first['id']);
    final previousRideStatuses = {
      for (final ride in _rides)
        _intValue(ride['id']): normalizeRideStatus(ride['status']),
    };
    final previousStatus = _activeRideDetails?['status'];
    if (!silent) {
      setState(() => _error = null);
    }
    try {
      // Started first and awaited below, so the balance arrives with the rest.
      final pointsTask = _quietPoints();
      final topupTask = _quietTopupHistory();
      final results = await Future.wait<Object>([
        widget.api.rideHistory(),
        _quietNotifications(),
        if (_role == 'CLB') widget.api.rideRequests(),
      ]);
      final history = results[0] as RideHistoryData;
      final rides = history.rides
          .map((ride) {
            final rideId = _intValue(ride['id']);
            final fetchedStatus = normalizeRideStatus(ride['status']);
            final previousStatus = previousRideStatuses[rideId];
            final previousRank = _rideProgressRank(previousStatus);
            final fetchedRank = _rideProgressRank(fetchedStatus);
            if (previousRank > fetchedRank && fetchedRank >= 0) {
              return {...ride, 'status': previousStatus};
            }
            return ride;
          })
          .toList(growable: false);
      final notifications = results[1] as List<Map<String, dynamic>>;
      final rideRequests = _role == 'CLB'
          ? results[2] as List<Map<String, dynamic>>
          : <Map<String, dynamic>>[];
      final points = await pointsTask;
      final topupHistory = await topupTask;
      Map<String, dynamic>? availability;
      if (_role == 'CLP') {
        availability = await widget.api.riderAvailability();
      }

      final previousRideIds = _rides
          .map((ride) => _intValue(ride['id']))
          .toSet();
      final hasNewScheduledRide = rides.any(
        (ride) =>
            normalizeRideStatus(ride['status']) == 'Scheduled' &&
            !previousRideIds.contains(_intValue(ride['id'])),
      );
      final active = rides.where(
        (ride) => const [
          'Accepted',
          'Arriving',
          'In Progress',
        ].contains(normalizeRideStatus(ride['status'])),
      );
      // Initial restoration must not pull the user off another tab; later,
      // the first active ride is a new navigation state and opens the map.
      final shouldOpenRide =
          (_role == 'CLB' || _role == 'CLP') &&
          active.isNotEmpty &&
          (isInitialRefresh || previousRideId == null);
      final shouldReturnHomeForScheduledRide =
          _role == 'CLB' && !isInitialRefresh && hasNewScheduledRide;
      Map<String, dynamic>? details;
      if (active.isNotEmpty) {
        details = await widget.api.rideDetails(_intValue(active.first['id']));
      }
      if (!mounted) return;
      setState(() {
        _rides = rides;
        _rideHistoryTotalCount = history.totalCount;
        _completedRideCount = history.completedCount;
        _cancelledRideCount = history.cancelledCount;
        _rideRequests = rideRequests;
        _notifications = notifications;
        _pointsBalance = points['balance'] is String
            ? points['balance'] as String
            : _pointsBalance;
        _pointsTransactions =
            _listOfMaps(points['transactions']) ?? _pointsTransactions;
        _topupHistory = topupHistory;
        _activeRideDetails = details;
        if (_role == 'CLB' && details != null) {
          // The saved commuter dashboard intentionally forgets local booking
          // choices. When the server confirms an ongoing ride, restore the
          // authoritative pickup/drop-off points instead of falling into the
          // fresh-booking UI.
          final pickup = _coordinatePoint(
            details['pickup_latitude'],
            details['pickup_longitude'],
          );
          final destination = _coordinatePoint(
            details['destination_latitude'],
            details['destination_longitude'],
          );
          if (pickup != null) _pickup = pickup;
          if (destination != null) {
            _destination = destination;
            _destinationRestored = true;
          }
          if (_mapCenter == null) {
            _mapCenter = destination ?? pickup ?? _currentLocation;
          }
        }
        _unreadMessageCount = _intValue(details?['unread_messages']);
        if (availability != null) {
          _online = availability['online'] == true;
          _available = availability['available'] == true;
          _approved = availability['approved'] == true;
          _riderVehicleType = availability['vehicle_type'] as String?;
          _riderVehicleDetails = availability;
          _ringtonePath = availability['ringtone_path'] as String?;
        }
      });
      _hasCompletedInitialRefresh = true;
      _trackRideClosure(previousRideId, rides);
      _retireRestoredDropoff(rides);
      // Also here, not only from the transition: a closed ride can land while
      // the dashboard was backgrounded.
      _maybeShowRideOutcomeDialog();
      _maybeShowRideRejectionNotice(notifications, isInitialRefresh);
      _maybeShowPointsDialog();
      if (details != null && details['status'] != previousStatus) {
        // The Rider accepted, or the trip moved on: pull the inbox straight
        // away instead of letting the badge sit on a minute-old cache.
        _notificationsFetchedAt = null;
        final fresh = await _quietNotifications();
        if (mounted) setState(() => _notifications = fresh);
      }
      _syncActiveRoute();
      _syncBookingPanel();
      await _maybeShowScheduledRideAcceptance(rides, previousRideStatuses);
      if (shouldReturnHomeForScheduledRide) _selectTab(_kNavOverview);
      if (shouldOpenRide) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _activeRides.isNotEmpty) _openMapStage();
        });
      }
      await _syncLocationUpdates();
    } on ApiException catch (error) {
      if (mounted) {
        setState(() => _error = error.message);
      }
    } on TimeoutException {
      if (mounted) {
        setState(() => _error = 'The refresh request timed out.');
      }
    } finally {
      _refreshInProgress = false;
      if (loadingOperation != null) {
        _endLoadingOverlay(loadingOperation);
      }
      if (mounted) {
        // Arming the timers in the finally block is deliberate. Both the
        // availability call and the location sync are Rider-only steps inside
        // the try above, so one failing response there used to abort the refresh
        // before the poll was ever armed — which froze the Rider's unread count
        // while the Commuter's, which never takes those steps, kept updating.
        _syncRidePolling();
        _syncScheduledRideReminder();
        _syncNoticePolling();
        _syncAssignedLocationPolling();
        _syncUnreadPolling();
      }
    }
  }

  /// The ride this account finished most recently, read straight out of history
  /// instead of from a poll that may never have arrived.
  Map<String, dynamic>? get _latestFinishedRide {
    if (_activeRides.isNotEmpty) return null;
    for (final ride in _rides) {
      if (normalizeRideStatus(ride['status']) != 'Completed') continue;
      if (_dismissedCompletionRideId == _intValue(ride['id'])) continue;
      return ride;
    }
    return null;
  }

  Map<String, dynamic>? get _finishedRide {
    if (_activeRides.isNotEmpty) return null;
    for (final ride in _rides) {
      if (ride['status'] == 'Cancelled') continue;
      if (ride['status'] != 'Completed') return null;
      if (_dismissedCompletionRideId == _intValue(ride['id'])) return null;
      final completedAt = _parseUtcTimestamp(ride['completed_at']);
      if (completedAt == null ||
          DateTime.now().difference(completedAt) > _kRideClosureNoticeWindow) {
        return null;
      }
      return ride;
    }
    return null;
  }

  /// The ride this account most recently saw cancelled. Only the newest row in
  /// history qualifies: once a fresh booking has followed the cancellation, the
  /// dead trip is no longer what the dashboard is about, and a popup arriving
  /// then would be about nothing the user still has on screen.
  Map<String, dynamic>? get _cancelledRide {
    if (_rides.isEmpty) return null;
    final ride = _rides.first;
    if (ride['status'] != 'Cancelled') return null;
    final cancelledAt = _parseUtcTimestamp(ride['cancelled_at']);
    if (cancelledAt == null) return null;
    if (DateTime.now().difference(cancelledAt) > _kRideClosureNoticeWindow) {
      return null;
    }
    return ride;
  }

  /// The ride that was active a moment ago is gone from the active set. Either
  /// way it closed, it leaves the same things behind to tidy up — and each ride
  /// is tidied exactly once, because the Commuter and the Rider both learn
  /// about it from their own polls.
  void _trackRideClosure(
    int? previousRideId,
    List<Map<String, dynamic>> rides,
  ) {
    if (_activeRides.isNotEmpty || previousRideId == null) return;
    final closed = rides
        .where((ride) => _intValue(ride['id']) == previousRideId)
        .firstOrNull;
    final status = closed?['status'];
    if (status != 'Completed' && status != 'Cancelled') return;
    _onRideClosed(previousRideId, silenceInbox: status == 'Completed');
  }

  /// The once-per-ride chores when a trip closes: the Commuter's drop-off flag
  /// is retired, the popup gets its showing, and the inbox is dealt with.
  ///
  /// [silenceInbox] is the one thing a cancellation does differently. A closed
  /// trip's "Rider accepted" message is history by then and the popup has just
  /// said everything it had to say, so the badge is cleared. A cancelled ride's
  /// inbox rows are the only record that it happened at all, so they stay
  /// unread instead of being consumed by the same popup that announced them.
  void _onRideClosed(
    int rideId, {
    required bool silenceInbox,
    bool returnToOverview = false,
  }) {
    if (_closedRideId == rideId) return;
    _closedRideId = rideId;
    if (returnToOverview) {
      _selectTab(_kNavOverview);
    } else if (_role == 'CLB' && silenceInbox) {
      _selectTab(_kNavOverview);
    } else if (_role == 'CLP' && silenceInbox) {
      _selectTab(_kNavOverview);
    } else if (_role == 'CLP') {
      _selectTab(_kNavOverview);
    }
    if (silenceInbox) unawaited(_markNotificationsRead());
    _clearClosedRideDropoff();
    _maybeShowRideOutcomeDialog();
  }

  /// A ride that will never run leaves no live plan behind: the Commuter's
  /// drop-off flag marks a place they were not driven to, and left on the map it
  /// is one more thing to read around while the next booking is searched for.
  /// The Rider's own flags come from the trip details, which go away with the
  /// ride itself.
  void _clearClosedRideDropoff() {
    if (_role != 'CLB') return;
    _clearDestination(returnToBooking: false);
  }

  /// The same retirement for the drop-off handed back by storage, which covers
  /// the trip that closed while this app was shut — completed or cancelled. Only
  /// a flag the user has not touched since load is in question, and only one
  /// that names the place that trip was going to.
  void _retireRestoredDropoff(List<Map<String, dynamic>> rides) {
    if (_role != 'CLB' ||
        !_destinationRestored ||
        _activeRides.isNotEmpty ||
        _destination == null) {
      return;
    }
    for (final ride in rides) {
      final status = ride['status'];
      if (status != 'Completed' && status != 'Cancelled') return;
      final closedAt = _parseUtcTimestamp(
        status == 'Cancelled' ? ride['cancelled_at'] : ride['completed_at'],
      );
      if (closedAt == null) return;
      // Older trips are not evidence about this flag.
      if (DateTime.now().difference(closedAt) > _kRideClosureNoticeWindow) {
        return;
      }
      final label = ride['destination_label'];
      if (label is String && label.isNotEmpty && label != _destinationLabel) {
        return;
      }
      _clearDestination(returnToBooking: false);
      return;
    }
  }

  /// The end-of-trip popup, for whichever way the newest ride ended.
  void _maybeShowRideOutcomeDialog() {
    // A Rider mid-prompt already has a modal demanding an answer.
    if (_incomingRequestDialogOpen) return;
    final cancelled = _cancelledRide;
    if (cancelled != null) {
      if (_role == 'CLP' && _navIndex != _kNavOverview) {
        _selectTab(_kNavOverview);
      }
      unawaited(_showRideOutcomeDialog(cancelled, cancelled: true));
      return;
    }
    if (_rides.isNotEmpty && _rides.first['status'] == 'Cancelled') return;
    final finished = _finishedRide;
    if (finished == null) return;
    if (_role == 'CLB' && _navIndex == _kNavHistory) return;
    final rideId = _intValue(finished['id']);
    if ((_role == 'CLB' || _role == 'CLP') && _closedRideId != rideId) {
      // A completion can first appear in history after a refresh or app
      // restart, without the active-ride transition reaching _onRideClosed.
      // Route home once, not on every poll: the next booking deliberately
      // returns to the map while this completed ride remains in history.
      _closedRideId = rideId;
      if (_role == 'CLB') {
        _selectTab(_kNavOverview);
      } else {
        _selectTab(_kNavOverview);
      }
      _clearClosedRideDropoff();
    }
    if (_role == 'CLB' &&
        finished['rated'] != true &&
        _ratingPromptRideId != rideId) {
      _ratingPromptRideId = rideId;
      if (_shownCompletionRideId == rideId) {
        unawaited(_showCommuterRideRatingSheet(finished));
      } else {
        unawaited(_showRideCompletionAndRating(finished));
      }
      return;
    }
    if (_shownCompletionRideId != rideId) {
      unawaited(_showRideOutcomeDialog(finished, cancelled: false));
    }
  }

  Future<void> _showRideCompletionAndRating(Map<String, dynamic> ride) async {
    await _showRideOutcomeDialog(ride, cancelled: false);
    if (!mounted || ride['rated'] == true) return;
    await _showCommuterRideRatingSheet(ride);
  }

  String _rideCompletionMessage(Map<String, dynamic> ride) {
    if (_role != 'CLB') return 'Ride complete';
    final riderName = ride['rider_first_name'];
    return riderName is String && riderName.isNotEmpty
        ? 'Ride with $riderName complete'
        : 'Ride complete';
  }

  Future<void> _showRideOutcomeDialog(
    Map<String, dynamic> ride, {
    required bool cancelled,
  }) {
    final id = _intValue(ride['id']);
    final alreadyShown = cancelled
        ? _shownCancellationRideId
        : _shownCompletionRideId;
    if (alreadyShown == id) return Future<void>.value();
    if (cancelled) {
      _shownCancellationRideId = id;
    } else {
      _shownCompletionRideId = id;
    }
    // The same two cues the top-up uses: a completed ride lands on the success
    // sound, a cancelled one on the revert sound. A missing clip stays silent.
    final cue = cancelled ? _noticeRevertSound : _noticeSuccessSound;
    if (cue != null) {
      unawaited(_ringtone.playNotice(ringtoneUrl(widget.api.baseUrl, cue)));
    }
    // The history row says who flipped the switch, which is the one fact the
    // rides table itself does not keep. Null when it does not say, so the card
    // does not accuse the other party of a cancellation this device caused.
    bool? cancelledByMe;
    if (cancelled) {
      final Object? by = ride['cancelled_by'];
      cancelledByMe = by == null
          ? null
          : _intValue(by) == _intValue(widget.user['id']);
    }
    unawaited(
      _rememberShown(
        cancelled ? _shownCancellationKey : _shownCompletionKey,
        id,
      ),
    );
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.58),
      builder: (_) => _RideOutcomeDialog(
        ride: ride,
        role: _role,
        cancelled: cancelled,
        cancelledByMe: cancelledByMe,
        onStop: () => unawaited(_ringtone.stopNotice()),
      ),
    );
  }

  Future<void> _rememberShown(String key, int id) async {
    try {
      await widget.storage.write(key, '$id');
    } on PlatformException {
      // The popup has already done its job. The in-memory guard still keeps it
      // from repeating this session, so a storage refusal is not worth a
      // banner over a celebration.
    }
  }

  Widget _buildRideSuccessCard() {
    final ride = _finishedRide;
    if (ride == null) return const SizedBox.shrink();
    return _NeuSurface(
      radius: 24,
      depth: 6,
      glow: _kStateVehicle.withValues(alpha: 0.32),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 17,
            backgroundColor: _kStateVehicle,
            foregroundColor: Colors.white,
            child: const Icon(Icons.check, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _rideCompletionMessage(ride),
                  style: TextStyle(
                    color: _inkOf(context),
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Ride #${ride['id']} finished'
                  '${ride['destination_label'] is String && (ride['destination_label'] as String).isNotEmpty ? ' · ${ride['destination_label']}' : ''}',
                  style: TextStyle(color: _mutedOf(context), fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Dismiss',
            onPressed: () => setState(
              () => _dismissedCompletionRideId = _intValue(ride['id']),
            ),
            icon: Icon(Icons.close, color: _mutedOf(context)),
          ),
        ],
      ),
    );
  }

  void _maybeShowRideRejectionNotice(
    List<Map<String, dynamic>> notifications,
    bool isInitialRefresh,
  ) {
    if (_role != 'CLB') return;
    final rejections = notifications.where(
      (notification) => notification['type'] == 'ride.rejected',
    );
    if (rejections.isEmpty) return;

    final newest = rejections.reduce(
      (left, right) =>
          _intValue(left['id']) >= _intValue(right['id']) ? left : right,
    );
    final newestId = _intValue(newest['id']);

    if (isInitialRefresh && _shownRideRejectedNoticeId == null) {
      _shownRideRejectedNoticeId = newestId;
      return;
    }
    if (newestId <= 0 || newestId <= (_shownRideRejectedNoticeId ?? 0)) return;

    _shownRideRejectedNoticeId = newestId;
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Rider rejected your request'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  /// The popup an admin's movement on this account's points raises, and the
  /// reason they gave with it. Same once-per-event rule as the ride outcome:
  /// the highest notification id this device has already announced is kept in
  /// storage, so a reload never re-pops a top-up from last week.
  void _maybeShowPointsDialog() {
    if (_incomingRequestDialogOpen) return;
    final points = _notifications
        .where(
          (message) =>
              (message['type'] is String) &&
              ((message['type'] as String).startsWith('points.') ||
                  (message['type'] as String).startsWith('topup.')),
        )
        .toList();
    if (points.isEmpty) return;
    final newest = points.reduce(
      (a, b) => _intValue(a['id']) >= _intValue(b['id']) ? a : b,
    );
    final newestId = _intValue(newest['id']);
    if (_shownPointsNoticeId == null) {
      // Nothing has been announced on this device yet, so what is already in the
      // inbox is history rather than news. Seed the guard and stay quiet.
      _shownPointsNoticeId = newestId;
      unawaited(_rememberShown(_shownPointsKey, newestId));
      return;
    }
    if (newestId <= _shownPointsNoticeId!) return;
    _shownPointsNoticeId = newestId;
    unawaited(_rememberShown(_shownPointsKey, newestId));
    // Both dashboards announce the movement here, so both hear it: a top-up
    // lands to the success cue, and anything taken back — reverted, removed
    // or deleted — to the revert cue. A missing file stays silent.
    final soundPath = switch (newest['type'] as String) {
      'points.topped_up' => _noticeSuccessSound,
      'points.reverted' ||
      'points.removed' ||
      'points.deleted' ||
      'topup.rejected' => _noticeRevertSound,
      _ => null,
    };
    if (soundPath != null) {
      unawaited(
        _ringtone.playNotice(ringtoneUrl(widget.api.baseUrl, soundPath)),
      );
    }
    unawaited(
      showDialog<void>(
        context: context,
        barrierColor: Colors.black.withValues(alpha: 0.58),
        builder: (_) => _PointsNoticeDialog(
          notification: newest,
          balance: _pointsBalance,
          onStop: () => unawaited(_ringtone.stopNotice()),
        ),
      ),
    );
  }

  void _dismissDashboardError() {
    if (_error == null) return;
    setState(() => _error = null);
  }

  int _beginLoadingOverlay(String message) {
    final operationId = ++_nextLoadingOperationId;
    setState(() => _loadingOperations[operationId] = message);
    return operationId;
  }

  void _endLoadingOverlay(int operationId) {
    if (!mounted || !_loadingOperations.containsKey(operationId)) return;
    setState(() => _loadingOperations.remove(operationId));
  }

  Future<void> _perform(
    Future<void> Function() action, {
    String loadingMessage = 'Working…',
  }) async {
    if (_busy) {
      // A refused tap used to be silent, which looks exactly like a dead
      // button. Say why instead.
      setState(
        () => _error =
            'Still working on the last action — try again in a moment.',
      );
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final loadingOperation = _beginLoadingOverlay(loadingMessage);
    try {
      await action();
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on TimeoutException {
      if (mounted) setState(() => _error = 'The request timed out. Try again.');
    } on _InvalidPositionException catch (error) {
      _showInvalidPositionError(error);
    } on LocationServiceDisabledException {
      if (mounted) {
        setState(() => _error = 'Turn on location services to continue.');
      }
    } on PermissionDeniedException {
      if (mounted) {
        setState(
          () => _error = 'Location permission is needed for this action.',
        );
      }
    } on Object catch (error) {
      // Anything else is an Error rather than an Exception, and those used to
      // escape into the browser console: a button that visibly does nothing
      // with no banner to explain it. Name it on screen instead.
      if (mounted) {
        setState(() => _error = 'That action stopped unexpectedly: $error');
      }
    } finally {
      _endLoadingOverlay(loadingOperation);
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<Position> _currentPosition() async {
    final held = _latestPosition;
    if (!_pinForced &&
        held != null &&
        DateTime.now().difference(held.timestamp) < _kPositionReuseWindow) {
      // Nothing to wait for: the watch would have delivered a tighter reading
      // had the device moved. Polls exist to keep the server-side timestamp
      // current, and the held fix answers that without a new browser request.
      // A deliberate locate is not a poll, so it does not get this answer —
      // that would repeat the very estimate the person is asking about.
      return held;
    }
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationServiceDisabledException();
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied && !_permissionPromptUsed) {
      // One automatic ask, ever. Chrome reports a prompt nobody has answered as
      // `denied`, so every 5-, 15- and 30-second poll used to re-fire the same
      // bubble the person had already dismissed — and hold the shared busy lock
      // for the whole 30 seconds it stayed open.
      _permissionPromptUsed = true;
      // This is the one await that can wait on a person: the browser prompt
      // stays unresolved until it is answered. Bound it so an ignored prompt
      // cannot wedge the dashboard, and keep going with the last known position.
      permission = await Geolocator.requestPermission().timeout(
        const Duration(seconds: 30),
        onTimeout: () => LocationPermission.denied,
      );
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const PermissionDeniedException('Location permission was denied.');
    }
    try {
      return await _collectBestFix();
    } on TimeoutException {
      if (!_pinForced) {
        final lastKnown = await _recentLastKnownPosition();
        if (lastKnown != null) return lastKnown;
      }
      // Some providers never answer a navigation-accuracy request when GPS is
      // cold. Re-open a bounded acquisition at high accuracy rather than
      // presenting an old map center as if it were the device's current fix.
      try {
        return await _collectBestFix(
          accuracy: LocationAccuracy.high,
          samplingWindow: _kFixRecoveryWindow,
        );
      } on TimeoutException {
        if (!_pinForced) {
          final lastKnown = await _recentLastKnownPosition();
          if (lastKnown != null) return lastKnown;
        }
        rethrow;
      }
    }
  }

  Future<Position?> _recentLastKnownPosition() async {
    Position? position;
    if (kIsWeb) {
      position = _latestPosition;
    } else {
      try {
        position = await Geolocator.getLastKnownPosition();
      } on UnsupportedError {
        position = _latestPosition;
      }
    }
    if (position == null) return null;
    final age = DateTime.now().difference(position.timestamp);
    if (age.isNegative || age > _kMaxFixAge) return null;
    return position;
  }

  /// Takes the tightest reading available rather than the first one the browser
  /// volunteers, because the first is usually a block-wide network estimate.
  ///
  /// Two sources are raced: `getCurrentPosition` answers almost immediately,
  /// often from the device cache, while the stream is where a GPS-grade fix
  /// shows up a moment later. Within [_kFixSamplingWindow] the freshest reading
  /// wins and anything at or under [_kGoodFixMeters] ends the wait early. A
  /// any recent reading is usable as the fallback when the sampling window
  /// ends. Readings outside [_kMaxFixAge] are ignored: an old cache entry is not
  /// a safe substitute for the device's current position.
  Future<Position> _collectBestFix({
    LocationAccuracy accuracy = LocationAccuracy.bestForNavigation,
    Duration samplingWindow = _kFixSamplingWindow,
  }) async {
    final completer = Completer<Position>();
    Position? best;
    Object? failure;
    Timer? deadline;
    StreamSubscription<Position>? subscription;

    void finish() {
      if (completer.isCompleted) return;
      deadline?.cancel();
      unawaited(subscription?.cancel());
      final fix = best;
      if (fix != null) {
        completer.complete(fix);
        return;
      }
      final error = failure;
      if (error != null) {
        completer.completeError(error);
        return;
      }
      completer.completeError(
        TimeoutException('No location reading arrived.', samplingWindow),
      );
    }

    void offer(Position position) {
      if (completer.isCompleted) return;
      if (DateTime.now().difference(position.timestamp) > _kMaxFixAge) {
        return;
      }
      if (best == null || position.accuracy < best!.accuracy) {
        best = position;
      }
      if (best!.accuracy <= _kGoodFixMeters) finish();
    }

    void fail(Object error) {
      failure ??= error;
      // A refused permission will not fix itself inside the window, and the
      // stream reports the same refusal, so stop waiting on it.
      if (error is PermissionDeniedException ||
          error is LocationServiceDisabledException) {
        finish();
      }
    }

    subscription = Geolocator.getPositionStream(
      locationSettings: LocationSettings(accuracy: accuracy, distanceFilter: 0),
    ).listen(offer, onError: fail);
    unawaited(
      Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(accuracy: accuracy),
      ).then(offer, onError: fail),
    );
    deadline = Timer(samplingWindow, finish);
    return completer.future;
  }

  void _validatePosition(Position position) {
    final latitude = position.latitude;
    final longitude = position.longitude;
    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      throw const _InvalidPositionException(
        'The device returned invalid location coordinates.',
      );
    }
    if (!position.accuracy.isFinite || position.accuracy < 0) {
      throw const _InvalidPositionException(
        'The device returned invalid location accuracy.',
      );
    }
  }

  void _showInvalidPositionError(_InvalidPositionException error) {
    if (!mounted) return;
    setState(() => _error = error.message);
  }

  /// A location complaint the refresh loop raised itself, kept verbatim so only
  /// that message is safe for it to clear once it recovers. Without this an
  /// unrelated poll wipes a booking error 30 seconds after it appeared.
  void _showLocationError(String message) {
    _locationErrorShown = message;
    if (mounted) setState(() => _error = message);
  }

  /// The fix to put on the map, or null to keep showing the one already there.
  ///
  /// A browser watch answers on a timer rather than when the device moved, so
  /// what arrives here is a stream of repeated estimates of one spot. They
  /// scatter by tens of metres, and a Wi-Fi lookup that changes towers lands
  /// hundreds of metres away while still reporting a tight accuracy. Applied as
  /// they come, that moves the pointer a block at a time — a handful of pixels
  /// at the zoom the map opens at, a different street once it is zoomed in.
  ///
  /// Three rules hold the pointer still while nobody is moving. Readings whose
  /// uncertainties overlap are estimates of the same place, so a tighter one
  /// may re-centre the pointer only as far as the two genuinely disagree —
  /// never the whole centre-to-centre distance, which is what let a 155 m
  /// reading followed by a 90 m one walk the pointer 120 m at a time. A leap
  /// outside both uncertainties is taken when the device reports motion, or
  /// when the elapsed time allows it *and* the last few reports describe a
  /// drive rather than a room. Anything else waits for a second report at the
  /// same new place, and even then only escapes the disc already held.
  Position? _acceptedFix(Position incoming) {
    final pinned = _currentLocation;
    if (pinned == null) return incoming;
    final heldAccuracy = _currentAccuracyMeters ?? incoming.accuracy;
    final metres = Geolocator.distanceBetween(
      pinned.latitude,
      pinned.longitude,
      incoming.latitude,
      incoming.longitude,
    );
    if (metres <= heldAccuracy + incoming.accuracy) {
      if (heldAccuracy <= _kGoodFixMeters) return null;
      if (incoming.accuracy > heldAccuracy * _kAccuracyRefineFactor) {
        return null;
      }
      // How far outside the disc the new reading vouches for the held point
      // still sits: that much of the jump is proven, the rest is scatter.
      final disagreement = metres - incoming.accuracy;
      return disagreement <= 0
          ? null
          : _fixTowards(pinned, incoming, disagreement);
    }
    if (incoming.speed > 1) return incoming;
    final pinnedFix = _pinnedFix;
    final sincePinned = pinnedFix == null
        ? double.infinity
        : incoming.timestamp.difference(pinnedFix.timestamp).inSeconds;
    if (metres <= sincePinned * _kMaxPlausibleMetresPerSecond &&
        _windowShowsDrive()) {
      return incoming;
    }
    final previous = _lastReport;
    if (previous == null) return null;
    final confirmed =
        Geolocator.distanceBetween(
          previous.latitude,
          previous.longitude,
          incoming.latitude,
          incoming.longitude,
        ) <=
        previous.accuracy + incoming.accuracy;
    if (!confirmed) return null;
    // Believed twice, but the disc already held still covers most of the way
    // there: take only the part of the move it cannot explain.
    final escape = metres - heldAccuracy;
    return escape <= 0 ? null : _fixTowards(pinned, incoming, escape);
  }

  /// Whether the reports the gate has looked at describe a drive rather than a
  /// room. Movement puts the end of the window about as far from its start as
  /// the path walked between the two; scatter walks a few hundred metres of
  /// path and arrives back where it began.
  bool _windowShowsDrive() {
    if (_recentReports.length < _kReportWindow) return true;
    var path = 0.0;
    for (var i = 1; i < _recentReports.length; i++) {
      path += Geolocator.distanceBetween(
        _recentReports[i - 1].latitude,
        _recentReports[i - 1].longitude,
        _recentReports[i].latitude,
        _recentReports[i].longitude,
      );
    }
    final first = _recentReports.first;
    final last = _recentReports.last;
    final net = Geolocator.distanceBetween(
      first.latitude,
      first.longitude,
      last.latitude,
      last.longitude,
    );
    return net >= path * _kDrivePathRatio;
  }

  /// Remembers a report for the gate, whatever it decided to do with it.
  void _recordReport(Position position) {
    _recentReports.add(position);
    while (_recentReports.length > _kReportWindow) {
      _recentReports.removeAt(0);
    }
  }

  /// A reading carrying [incoming]'s accuracy and clock but no further along
  /// the line to it than [maxMetres], so a refinement tightens the estimate
  /// instead of throwing the pointer across the screen.
  Position _fixTowards(LatLng from, Position incoming, double maxMetres) {
    final metres = Geolocator.distanceBetween(
      from.latitude,
      from.longitude,
      incoming.latitude,
      incoming.longitude,
    );
    if (metres <= maxMetres) return incoming;
    final share = maxMetres / metres;
    return Position(
      latitude: from.latitude + (incoming.latitude - from.latitude) * share,
      longitude: from.longitude + (incoming.longitude - from.longitude) * share,
      accuracy: incoming.accuracy,
      altitude: incoming.altitude,
      altitudeAccuracy: incoming.altitudeAccuracy,
      heading: incoming.heading,
      headingAccuracy: incoming.headingAccuracy,
      speed: incoming.speed,
      speedAccuracy: incoming.speedAccuracy,
      timestamp: incoming.timestamp,
      isMocked: incoming.isMocked,
    );
  }

  /// The course the fixes trace, for the views that turn with the vehicle. A
  /// parked reading jitters a few metres without going anywhere, so only a
  /// move past the noise floor is allowed to become a heading.
  void _noteCourse(LatLng from, LatLng to) {
    final metres = Geolocator.distanceBetween(
      from.latitude,
      from.longitude,
      to.latitude,
      to.longitude,
    );
    if (metres < 8) return;
    _courseHeading = Geolocator.bearingBetween(
      from.latitude,
      from.longitude,
      to.latitude,
      to.longitude,
    );
  }

  /// Puts a fix on the map and returns whether the camera should follow it.
  bool _applyFix(Position position) {
    final point = LatLng(position.latitude, position.longitude);
    final previous = _currentLocation;
    if (previous != null) _noteCourse(previous, point);
    // Only ever the very first fix, and only while nobody has moved the map: a
    // person zoomed in on their own street does not want the sampling that
    // finishes a second later to throw them back out to zoom 14.
    final shouldCenterMap =
        (!_hasFreshLocation || _mapCenter == null) && !_cameraMovedByHand;
    setState(() {
      _currentLocation = point;
      _currentAccuracyMeters = position.accuracy;
      _pinnedFix = position;
      _latestPosition = position;
      _hasFreshLocation = true;
      if (_role == 'CLB') {
        _pickup = point;
      } else {
        _pickup ??= point;
      }
      if (shouldCenterMap) {
        _mapCenter = point;
        _mapZoom = 14;
      }
    });
    if (_role == 'CLB') {
      _resolveCurrentCommuterPickupLabel(point);
    } else {
      _resolveRiderCurrentLocationLabel(point);
    }
    return shouldCenterMap;
  }

  void _resolveRiderCurrentLocationLabel(LatLng point) {
    final previous = _riderCurrentLocationLabelPoint;
    if (previous != null &&
        Geolocator.distanceBetween(
              previous.latitude,
              previous.longitude,
              point.latitude,
              point.longitude,
            ) <
            20 &&
        _riderCurrentLocationLabel != null) {
      return;
    }

    _riderCurrentLocationLabelPoint = point;
    final generation = ++_riderCurrentLocationLabelGeneration;
    unawaited(_loadRiderCurrentLocationLabel(point, generation));
  }

  Future<void> _loadRiderCurrentLocationLabel(
    LatLng point,
    int generation,
  ) async {
    try {
      final label = await widget.api.reverseGeocode(
        latitude: point.latitude,
        longitude: point.longitude,
      );
      if (!mounted ||
          generation != _riderCurrentLocationLabelGeneration ||
          _riderCurrentLocationLabelPoint == null) {
        return;
      }
      if (label == null || label.trim().isEmpty) {
        Timer(const Duration(seconds: 3), () {
          if (mounted && generation == _riderCurrentLocationLabelGeneration) {
            unawaited(_loadRiderCurrentLocationLabel(point, generation));
          }
        });
        return;
      }
      setState(() => _riderCurrentLocationLabel = label.trim());
    } on ApiException {
      Timer(const Duration(seconds: 3), () {
        if (mounted && generation == _riderCurrentLocationLabelGeneration) {
          unawaited(_loadRiderCurrentLocationLabel(point, generation));
        }
      });
    } on TimeoutException {
      Timer(const Duration(seconds: 3), () {
        if (mounted && generation == _riderCurrentLocationLabelGeneration) {
          unawaited(_loadRiderCurrentLocationLabel(point, generation));
        }
      });
    }
  }

  Future<void> _sendPosition(Position position, {bool force = false}) async {
    _validatePosition(position);
    // One decision covers both ends of the trip: what this tab shares is what
    // the other person's map draws, so a reading refused here must not be the
    // one posted either. The settled fix is re-stamped instead, which keeps
    // current_locations inside the server's matching window without handing the
    // pointer to the browser's next estimate.
    final forced = force || _pinForced;
    final accepted = forced ? position : _acceptedFix(position);
    if (_pinForced) _pinForced = false;
    _recordReport(position);
    final point = accepted == null
        ? _currentLocation!
        : LatLng(accepted.latitude, accepted.longitude);
    final accuracy =
        accepted?.accuracy ?? _currentAccuracyMeters ?? position.accuracy;
    final shared = await widget.api.updateLocation(
      latitude: point.latitude,
      longitude: point.longitude,
      accuracyMeters: accuracy,
      recordedAt: position.timestamp,
    );
    _positionPostedAt = DateTime.now();
    if (!mounted) return;
    // The server keeps one position per user and answers with the point it
    // actually holds, which is not always the one sent. A device that can only
    // estimate from its network keeps losing that argument to a phone reporting
    // real GPS, and the shared row is what the other person's map draws, what the
    // pickup is, and what a request is matched against. So the winner is shown
    // here too, rather than this tab going on displaying its own guess.
    final authoritative = _serverHeldFix(shared);
    if (authoritative != null) {
      _adoptServerFix(authoritative, forced: forced);
      _followNavigationCamera(force: forced);
      await _persistDashboardState();
      return;
    }
    if (accepted == null) return;
    final shouldCenterMap = _applyFix(accepted);
    if (shouldCenterMap) {
      if (_mapReady) _mapController.move(_currentLocation!, 14);
    } else if (forced) {
      _frameMyLocation();
    }
    // A locate asked for is also the re-centre the third-person view needs
    // after a hand moved the map, so it takes the camera back with it.
    _followNavigationCamera(force: forced);
    await _persistDashboardState();
  }

  /// The position the server refused to overwrite with this device's estimate,
  /// or null when it simply stored what was sent.
  Position? _serverHeldFix(Map<String, dynamic> shared) {
    if (shared['held'] != true) return null;
    final latitude = (shared['latitude'] as num?)?.toDouble();
    final longitude = (shared['longitude'] as num?)?.toDouble();
    if (latitude == null || longitude == null) return null;
    return Position(
      latitude: latitude,
      longitude: longitude,
      accuracy: (shared['accuracy_meters'] as num?)?.toDouble() ?? 0,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speed: 0,
      speedAccuracy: 0,
      timestamp: DateTime.now(),
    );
  }

  void _adoptServerFix(Position fix, {required bool forced}) {
    final point = LatLng(fix.latitude, fix.longitude);
    final previous = _currentLocation;
    final metres = previous == null
        ? double.infinity
        : Geolocator.distanceBetween(
            previous.latitude,
            previous.longitude,
            point.latitude,
            point.longitude,
          );
    if (previous != null) _noteCourse(previous, point);
    setState(() {
      _currentLocation = point;
      _currentAccuracyMeters = fix.accuracy;
      // The settle gate measures this tab's next reading against the fix pinned
      // here, so the two-kilometre estimate is refused instead of dragging the
      // shared row back to where the router thinks this device is.
      _pinnedFix = fix;
      _hasFreshLocation = true;
      if (_role == 'CLB') {
        _pickup = point;
      } else {
        _pickup ??= point;
      }
    });
    if (_role == 'CLB') {
      _resolveCurrentCommuterPickupLabel(point);
    } else {
      _resolveRiderCurrentLocationLabel(point);
    }
    if (metres > _kSharedFixReframeMeters && !_cameraMovedByHand && _mapReady) {
      setState(() => _mapCenter = point);
      _mapController.move(point, _mapZoom);
    } else if (forced) {
      _frameMyLocation();
    }
  }

  Future<void> _captureLocation() async {
    final position = await _currentPosition();
    await _sendPosition(position);
  }

  /// The position this tab last shared with the server. The nearby Rider list was
  /// matched against exactly these coordinates, so a booking can use them when the
  /// device refuses to give a newer one — waiting for a fresh fix there means
  /// never booking. Nothing expires: the server keeps accepting the point it holds
  /// for as long as the person's account has one.
  LatLng? _lastSharedPickup() {
    return _positionPostedAt == null ? null : _pickup;
  }

  // Local-only: the position is never shared with the server.
  Future<void> _captureLocalPosition() async {
    if (_locating || !mounted) return;
    _locating = true;
    try {
      final position = await _currentPosition();
      if (!mounted) return;
      _validatePosition(position);
      // The same gate the shared position runs through. This path also fires
      // when the tab is resumed, and a resume is not a reason to hand the
      // pointer to whatever the browser's next estimate happens to say.
      final accepted = _pinForced ? position : _acceptedFix(position);
      _recordReport(position);
      if (accepted == null) return;
      final shouldCenterMap = _applyFix(accepted);
      if (shouldCenterMap) {
        if (_mapReady) _mapController.move(_currentLocation!, 14);
      } else if (_pinForced) {
        _frameMyLocation();
      }
      await _persistDashboardState();
    } on LocationServiceDisabledException {
      if (mounted) {
        setState(() => _error = 'Turn on location services to load the map.');
      }
    } on PermissionDeniedException {
      if (mounted) {
        setState(() => _error = 'Allow location access to load the map.');
      }
    } on TimeoutException {
      if (mounted) {
        setState(() => _error = 'Getting your location timed out.');
      }
    } on _InvalidPositionException catch (error) {
      _showInvalidPositionError(error);
    } on MissingPluginException {
      if (mounted) {
        setState(() => _error = 'Location services are unavailable right now.');
      }
    } on PlatformException {
      if (mounted) {
        setState(() => _error = 'Location is unavailable right now.');
      }
    } finally {
      _locating = false;
    }
  }

  /// Re-runs the capture for the current role. The locate control uses it every
  /// time rather than only before the first fix lands: a reading the person is
  /// disputing has to be replaceable by asking the device for another one.
  Future<void> _relocate() async {
    // A deliberate tap is a new request, not the background poll repeating
    // itself, so it raises the browser prompt once more and outranks the settle
    // gate: the reading it brings takes the pointer wherever the device now says
    // it is, even one the gate would have needed to see twice before believing.
    _permissionPromptUsed = false;
    _pinForced = true;
    try {
      if (_role == 'CLB') {
        await _refreshCommuterLocationAndRiders(force: true);
        return;
      }
      if (_online || _activeRides.isNotEmpty) {
        await _pollRiderLocation();
        return;
      }
      await _captureLocalPosition();
    } finally {
      _pinForced = false;
    }
  }

  /// Frames the map on the fix the person just asked for. A deliberate locate
  /// keeps their zoom: someone reading one street at ten metres per pixel does
  /// not want to be thrown back out to 14 for asking where they are. Lives here
  /// because the dashboard extensions cannot call [setState] from a callback.
  void _frameMyLocation() {
    final location = _currentLocation;
    if (location == null) return;
    if (_role == 'CLB' &&
        _destination == null &&
        _bookingPanelOpen &&
        _activeRides.isEmpty) {
      _centerCommuterCurrentLocation(animate: true);
      return;
    }
    setState(() => _mapCenter = location);
    if (_mapReady) _mapController.move(location, _mapZoom);
  }

  void _focusCommuterRequestRoute(
    int requestId,
    LatLng pickup,
    LatLng destination,
  ) {
    if (!_mapReady || _commuterMapFocusedRequestId == requestId) return;
    _commuterMapFocusedRequestId = requestId;
    final bounds = LatLngBounds.fromPoints([pickup, destination]);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_mapReady) return;
      try {
        _mapController.fitBounds(
          bounds,
          padding: const EdgeInsets.fromLTRB(42, 42, 42, 120),
          maxZoom: 16,
        );
        final camera = _mapController.camera;
        setState(() {
          _mapCenter = camera.center;
          _mapZoom = camera.zoom;
        });
      } on Object {
        _commuterMapFocusedRequestId = null;
      }
    });
  }

  /// Loads the Rider list for the commuter map. Returns false on failure.
  Future<bool> _loadNearbyRiders() async {
    if (_activeRides.isNotEmpty) return true;
    if (_nearbyRiderLoadInProgress) return false;
    _nearbyRiderLoadInProgress = true;
    try {
      final riders = await widget.api.nearbyRiders();
      if (!mounted) return false;
      final currentUserId = _intValue(widget.user['id']);
      final locatedRiders = riders
          .where(
            (rider) =>
                (currentUserId <= 0 ||
                    _intValue(rider['id']) != currentUserId) &&
                _coordinatePoint(rider['latitude'], rider['longitude']) != null,
          )
          .toList(growable: false);
      final uniqueRidersById = <int, Map<String, dynamic>>{};
      final uniqueLocatedRiders = <Map<String, dynamic>>[];
      for (final rider in locatedRiders) {
        final riderId = _intValue(rider['id']);
        if (riderId <= 0) {
          uniqueLocatedRiders.add(rider);
          continue;
        }
        if (uniqueRidersById.containsKey(riderId)) continue;
        uniqueRidersById[riderId] = rider;
        uniqueLocatedRiders.add(rider);
      }
      // A Rider that briefly leaves the server-side matching window must not
      // erase the commuter's choice; rides/request.php reports the real outcome.
      setState(() {
        _nearbyRiders = uniqueLocatedRiders;
        _riderPinOffsets = _pinSpread([
          for (final rider in uniqueLocatedRiders)
            _coordinatePoint(rider['latitude'], rider['longitude'])!,
        ], anchor: _currentLocation);
      });
      return true;
    } on ApiException catch (error) {
      if (_activeRides.isEmpty) _showLocationError(error.message);
      return false;
    } on TimeoutException {
      if (_activeRides.isEmpty) {
        _showLocationError('Nearby Rider search timed out.');
      }
      return false;
    } finally {
      _nearbyRiderLoadInProgress = false;
    }
  }

  Future<bool> _loadNearbyRiderVehicleTypes() async {
    try {
      final types = await widget.api.listVehicleTypes();
      if (!mounted) return false;
      setState(() => _nearbyRiderVehicleTypes = types);
      return true;
    } on ApiException catch (error) {
      _showLocationError('Could not load vehicle filters. ${error.message}');
      return false;
    } on TimeoutException {
      _showLocationError('Loading vehicle filters timed out.');
      return false;
    } on FormatException catch (error) {
      _showLocationError('Could not load vehicle filters. ${error.message}');
      return false;
    }
  }

  void _loadNearbyRiderRatings() {
    for (final rider in _nearbyRiders) {
      final riderId = _intValue(rider['id']);
      if (riderId <= 0 ||
          _commuterRiderRatingValue(rider) != null ||
          _nearbyRiderRatings.containsKey(riderId) ||
          _nearbyRiderRatingLoads.contains(riderId) ||
          !_nearbyRiderRatingAttempts.add(riderId)) {
        continue;
      }
      _nearbyRiderRatingLoads.add(riderId);
      unawaited(() async {
        try {
          final details = await widget.api.riderDetails(riderId);
          if (!mounted) return;
          final average =
              details['rating_average'] ?? details['average_rating'];
          setState(() {
            _nearbyRiderRatings[riderId] = {
              'rating_average': average,
              'rating_count': details['rating_count'],
            };
          });
        } on Object {
          // A rating lookup is optional; the rider remains selectable.
        } finally {
          _nearbyRiderRatingLoads.remove(riderId);
          if (mounted) setState(() {});
        }
      }());
    }
  }

  Future<void> _pollNearbyRidersWhileChoosing() async {
    if (!mounted || !_choosingRider || _nearbyRiderLoadInProgress) return;
    final loaded = await _loadNearbyRiders();
    if (!loaded || !mounted || !_choosingRider) return;
    _loadNearbyRiderRatings();
    if (!_ridersFramed && _nearbyRiders.isNotEmpty) _showRidersOnMap();
  }

  Future<void> _refreshCommuterLocationAndRiders({bool force = false}) async {
    if (_activeRides.isNotEmpty) {
      return;
    }
    // Only the in-flight lock matters here. Skipping while _busy paused the
    // commuter's own position updates too, which is what keeps their pin
    // inside the server's matching window.
    if (_role != 'CLB' || !mounted || (_commuterRefreshInFlight && !force)) {
      return;
    }
    _commuterRefreshInFlight = true;
    try {
      await _sendPosition(await _currentPosition());
      final loaded = await _loadNearbyRiders();
      if (loaded && mounted && _error == _locationErrorShown) {
        _locationErrorShown = null;
        setState(() => _error = null);
      }
      if (loaded && mounted) {
        // Only the choose step shows the pins, so only the choose step may
        // move the camera for them: a background poll that framed a map with
        // no visible Riders just undid whatever pan the commuter made. Later
        // polls leave the camera alone for the same reason.
        if (_choosingRider && !_ridersFramed && _nearbyRiders.isNotEmpty) {
          _showRidersOnMap();
        }
      }
      await _persistDashboardState();
    } on LocationServiceDisabledException {
      _showLocationError('Enable location services to find nearby Riders.');
    } on PermissionDeniedException {
      _showLocationError('Allow location access to find nearby Riders.');
    } on PlatformException {
      _showLocationError('Location access is unavailable on this device.');
    } on MissingPluginException {
      _showLocationError('Location services are unavailable right now.');
    } on TimeoutException {
      if (_activeRides.isEmpty) {
        _showLocationError('Nearby Rider search timed out. Retrying shortly.');
      }
    } on _InvalidPositionException catch (error) {
      _showLocationError(error.message);
    } finally {
      _commuterRefreshInFlight = false;
    }
  }

  void _toggleCommuterFullMapFields() {
    setState(
      () => _commuterFullMapFieldsVisible = !_commuterFullMapFieldsVisible,
    );
  }

  LatLng _offsetCenterForBottomOverlay(
    LatLng targetCenter,
    double targetZoom,
    double bottomOverlayPx,
  ) {
    if (bottomOverlayPx <= 0) return targetCenter;
    final zoomExponent = isMapLibrePlatformSupported
        ? targetZoom + 1
        : targetZoom;
    final metersPerPx =
        (156543.03392 * cos(targetCenter.latitude * pi / 180.0)) /
        pow(2.0, zoomExponent);
    final latOffset = (bottomOverlayPx * 0.5 * metersPerPx) / 111320.0;
    return LatLng(
      (targetCenter.latitude - latOffset).clamp(-85.0, 85.0).toDouble(),
      targetCenter.longitude,
    );
  }

  void _centerCommuterCurrentLocation({bool animate = true}) {
    if (!mounted || _role != 'CLB' || _activeRides.isNotEmpty) return;
    final target = _currentLocation ?? _commuterBookingPickup;
    if (target == null) return;
    final overlayPx = isMapLibrePlatformSupported
        ? (_commuterSheetOverlayPx > 0
              ? _commuterSheetOverlayPx
              : 298.0 + MediaQuery.paddingOf(context).bottom)
        : 0.0;
    final adjustedCenter = _offsetCenterForBottomOverlay(
      target,
      15,
      overlayPx,
    );
    _mapCenter = adjustedCenter;
    _mapZoom = 15;
    if (!_mapReady) return;
    if (animate) {
      _animateMainMapTo(
        target,
        15,
        duration: const Duration(milliseconds: 550),
        bottomOverlayPx: overlayPx,
      );
    } else {
      _mapController.move(adjustedCenter, 15);
    }
  }

  void _animateMainMapTo(
    LatLng targetCenter,
    double targetZoom, {
    Duration duration = const Duration(milliseconds: 550),
    double bottomOverlayPx = 0,
    VoidCallback? onComplete,
  }) {
    if (!_mapReady || !mounted) return;
    final animGen = ++_mainMapAnimGen;
    _mainMapCameraAnimTimer?.cancel();
    _mainMapCameraAnimTimer = null;
    _mainMapCameraAnimController?.stop();
    _mainMapCameraAnimTimer?.cancel();
    _mainMapCameraAnimController?.dispose();
    _mainMapCameraAnimController = null;
    final adjustedCenter = _offsetCenterForBottomOverlay(
      targetCenter,
      targetZoom,
      bottomOverlayPx,
    );
    final startCenter = _mapController.camera.center;
    final startZoom = _mapController.camera.zoom;
    final controller = AnimationController(vsync: this, duration: duration);
    _mainMapCameraAnimController = controller;
    final curved = CurvedAnimation(
      parent: controller,
      curve: Curves.easeInOutCubic,
    );
    controller.addListener(() {
      if (!mounted || !_mapReady) return;
      final t = curved.value;
      _mapController.move(
        LatLng(
          startCenter.latitude +
              (adjustedCenter.latitude - startCenter.latitude) * t,
          startCenter.longitude +
              (adjustedCenter.longitude - startCenter.longitude) * t,
        ),
        startZoom + (targetZoom - startZoom) * t,
      );
    });
    controller.addStatusListener((status) {
      if (status == AnimationStatus.completed ||
          status == AnimationStatus.dismissed) {
        if (_mainMapCameraAnimController == controller) {
          _mainMapCameraAnimController = null;
        }
        controller.dispose();
        if (status == AnimationStatus.completed &&
            mounted &&
            animGen == _mainMapAnimGen) {
          onComplete?.call();
        }
      }
    });
    controller.forward();
  }

  void _setDestination(
    LatLng point, {
    String? label,
    bool showRoutePreview = false,
  }) {
    _invalidateDestinationSearch();
    final mainMapIsVisible =
        !_commuterMapExpanded || _activeRides.isNotEmpty || _choosingRider;
    setState(() {
      _destination = point;
      _destinationRestored = false;
      if (label != null) _destinationLabel = label;
      _destinationSuggestions = const [];
      _searchingDestination = false;
      if (_role == 'CLB') {
        _commuterPreviewRoute = const [];
        _commuterPreviewRouteLoading = true;
      }
    });
    if (_mapReady && mainMapIsVisible) {
      _destinationCameraAnimating = true;
      _animateMainMapTo(
        point,
        15,
        duration: const Duration(milliseconds: 550),
        bottomOverlayPx: isMapLibrePlatformSupported
            ? _commuterSheetOverlayPx
            : 0,
        onComplete: () {
          _destinationCameraAnimating = false;
          if (!mounted || _role != 'CLB' || _destination != point) return;
          if (_commuterPreviewRoute.length >= 2) {
            _fitCommuterPreviewRoute(_commuterPreviewRoute);
          } else if (!_commuterPreviewRouteLoading &&
              _commuterBookingPickup != null) {
            _fitCommuterPreviewRoute([_commuterBookingPickup!, point]);
          }
        },
      );
    } else {
      _destinationCameraAnimating = false;
    }
    _destinationFocusNode.unfocus();
    _overviewDestinationFocusNode.unfocus();
    unawaited(_persistDashboardState());
    // Load the route drawn on the full-screen map.
    if (_role == 'CLB') unawaited(_loadCommuterPreviewRoute(point));
    // Keep the booking form over the map after the destination is set.
    if (_role == 'CLB') {
      setState(() {
        _commuterFullMapView = showRoutePreview;
        _commuterMapExpanded = false;
        _bookingPanelOpen = true;
        _sheetAtFull = !showRoutePreview;
      });
      _animateSheetTo(showRoutePreview ? _kCommuterSplitSheet : _kSheetFull);
    }
  }

  LatLng? get _commuterBookingPickup =>
      _commuterPickupOverride ?? _currentLocation;

  void _resolveCurrentCommuterPickupLabel(LatLng point) {
    if (_commuterPickupOverride != null) return;
    final controllerText = _commuterPickupController.text.trim();
    if (controllerText.isNotEmpty && controllerText != _commuterPickupLabel) {
      return;
    }
    final previous = _commuterCurrentLocationLabelPoint;
    if (previous != null &&
        Geolocator.distanceBetween(
              previous.latitude,
              previous.longitude,
              point.latitude,
              point.longitude,
            ) <
            _kCommuterCurrentPlaceLabelRefreshMeters) {
      return;
    }
    _commuterCurrentLocationLabelPoint = point;
    final generation = ++_commuterCurrentLocationLabelGeneration;
    unawaited(_loadCurrentCommuterPickupLabel(point, generation));
  }

  Future<void> _loadCurrentCommuterPickupLabel(
    LatLng point,
    int generation,
  ) async {
    try {
      final label = await widget.api.reverseGeocode(
        latitude: point.latitude,
        longitude: point.longitude,
      );
      if (!_canApplyCurrentCommuterPickupLabel(generation)) return;
      if (label == null || label.trim().isEmpty) {
        throw const ApiException(
          'The location service could not identify your current place.',
        );
      }
      setState(() {
        _commuterPickupLabel = label;
        _commuterPickupController.text = label;
      });
    } on ApiException catch (error) {
      if (!_canApplyCurrentCommuterPickupLabel(generation)) return;
      final coordinates =
          '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}';
      setState(() {
        _commuterPickupLabel = coordinates;
        _commuterPickupController.text = coordinates;
        _error = 'Could not identify your current place: ${error.message}';
      });
    } on TimeoutException {
      if (!_canApplyCurrentCommuterPickupLabel(generation)) return;
      final coordinates =
          '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}';
      setState(() {
        _commuterPickupLabel = coordinates;
        _commuterPickupController.text = coordinates;
        _error = 'Current place lookup timed out. The coordinates are shown.';
      });
    }
  }

  bool _canApplyCurrentCommuterPickupLabel(int generation) {
    final current = _currentLocation;
    final labelPoint = _commuterCurrentLocationLabelPoint;
    return mounted &&
        generation == _commuterCurrentLocationLabelGeneration &&
        _commuterPickupOverride == null &&
        current != null &&
        labelPoint != null &&
        Geolocator.distanceBetween(
              current.latitude,
              current.longitude,
              labelPoint.latitude,
              labelPoint.longitude,
            ) <
            _kCommuterCurrentPlaceLabelRefreshMeters &&
        (_commuterPickupController.text.trim().isEmpty ||
            _commuterPickupController.text.trim() == _commuterPickupLabel);
  }

  void _onCommuterPickupQueryChanged(String value) {
    _commuterPickupSearchTimer?.cancel();
    final query = value.trim();
    if (query.isEmpty) {
      _clearCommuterPickup();
      return;
    }
    if (query.length < 3) {
      setState(() {
        _commuterPickupSuggestions = const [];
        _searchingCommuterPickup = false;
      });
      return;
    }
    setState(() => _searchingCommuterPickup = true);
    _commuterPickupSearchTimer = Timer(
      const Duration(milliseconds: 600),
      () => unawaited(_searchCommuterPickup(query)),
    );
  }

  Future<void> _searchCommuterPickup(String query) async {
    if (_commuterPickupSearchBusy) {
      _commuterPickupSearchPending = query;
      return;
    }
    _commuterPickupSearchBusy = true;
    final loadingOperation = _beginLoadingOverlay('Searching pickup places');
    try {
      final pickup = _commuterPickupOverride ?? _currentLocation;
      final results = await widget.api.searchPlaces(
        query,
        latitude: pickup?.latitude,
        longitude: pickup?.longitude,
      );
      if (!mounted || _commuterPickupController.text.trim() != query) return;
      setState(() {
        _commuterPickupSuggestions = results;
        _searchingCommuterPickup = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _commuterPickupSuggestions = const [];
        _searchingCommuterPickup = false;
        _error = error.message;
      });
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        _commuterPickupSuggestions = const [];
        _searchingCommuterPickup = false;
        _error = 'Pickup search timed out. Try again.';
      });
    } finally {
      _endLoadingOverlay(loadingOperation);
      _commuterPickupSearchBusy = false;
      final pending = _commuterPickupSearchPending;
      _commuterPickupSearchPending = null;
      if (pending != null && pending != query) {
        unawaited(_searchCommuterPickup(pending));
      }
    }
  }

  void _chooseCommuterPickup(Map<String, dynamic> place) {
    final point = _coordinatePoint(place['latitude'], place['longitude']);
    if (point == null) {
      setState(() => _error = 'That pickup returned invalid map coordinates.');
      return;
    }
    final label = place['label'] as String? ?? '';
    _commuterPickupGeocodeGeneration++;
    _commuterPickupSearchTimer?.cancel();
    _commuterPickupController.text = label;
    setState(() {
      _commuterPickupOverride = point;
      _commuterPickupLabel = label;
      _commuterPickupSuggestions = const [];
      _searchingCommuterPickup = false;
    });
    _commuterPickupFocusNode.unfocus();
    if (_destination case final destination?) {
      unawaited(_loadCommuterPreviewRoute(destination));
    }
    unawaited(_persistDashboardState());
  }

  void _clearCommuterPickup() {
    _commuterPickupSearchTimer?.cancel();
    _commuterPickupGeocodeGeneration++;
    _commuterPickupController.clear();
    setState(() {
      _commuterPickupOverride = null;
      _commuterPickupLabel = null;
      _commuterPickupSuggestions = const [];
      _searchingCommuterPickup = false;
    });
    _commuterCurrentLocationLabelPoint = null;
    if (_currentLocation case final currentPoint?) {
      _resolveCurrentCommuterPickupLabel(currentPoint);
    }
    unawaited(_relocate());
    if (_destination case final destination?) {
      unawaited(_loadCommuterPreviewRoute(destination));
    } else {
      setState(() => _commuterPreviewRoute = const []);
    }
    unawaited(_persistDashboardState());
  }

  void _moveCommuterPickup(LatLng point) {
    if (_commuterPickupOverride == point) return;
    setState(() {
      _commuterPickupOverride = point;
      _commuterPickupLabel = 'Identifying pickup…';
      _commuterPickupController.text = _commuterPickupLabel!;
      _commuterPickupSuggestions = const [];
      _searchingCommuterPickup = false;
      if (_destination != null) {
        _commuterPreviewRoute = [point, _destination!];
      }
    });
  }

  void _finishCommuterPickupMove() {
    final pickup = _commuterPickupOverride;
    if (pickup == null) return;
    unawaited(_reverseGeocodeCommuterPickup(pickup));
    unawaited(_persistDashboardState());
    final destination = _destination;
    if (destination == null) return;
    unawaited(_loadCommuterPreviewRoute(destination));
  }

  Future<void> _reverseGeocodeCommuterPickup(LatLng point) async {
    final generation = ++_commuterPickupGeocodeGeneration;
    try {
      final label = await widget.api.reverseGeocode(
        latitude: point.latitude,
        longitude: point.longitude,
      );
      if (!mounted ||
          generation != _commuterPickupGeocodeGeneration ||
          _commuterPickupOverride != point) {
        return;
      }
      if (label == null) {
        throw const ApiException(
          'The location service could not identify this pickup place.',
        );
      }
      setState(() {
        _commuterPickupLabel = label;
        _commuterPickupController.text = label;
      });
      await _persistDashboardState();
    } on ApiException catch (error) {
      if (!mounted ||
          generation != _commuterPickupGeocodeGeneration ||
          _commuterPickupOverride != point) {
        return;
      }
      final coordinates =
          '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}';
      setState(() {
        _commuterPickupLabel = coordinates;
        _commuterPickupController.text = coordinates;
        _error = 'Could not identify the pickup place: ${error.message}';
      });
    } on TimeoutException {
      if (!mounted ||
          generation != _commuterPickupGeocodeGeneration ||
          _commuterPickupOverride != point) {
        return;
      }
      final coordinates =
          '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}';
      setState(() {
        _commuterPickupLabel = coordinates;
        _commuterPickupController.text = coordinates;
        _error = 'Pickup place lookup timed out. The coordinates are shown.';
      });
    }
  }

  /// Fetches road geometry for the commuter's pickup-to-destination route.
  void _fitCommuterPreviewRoute(List<LatLng> points) {
    if (!_mapReady || points.length < 2) return;
    final bottomPad =
        (isMapLibrePlatformSupported ? _commuterSheetOverlayPx : 0.0) + 56.0;
    final bounds = LatLngBounds.fromPoints(points);
    final padding = EdgeInsets.fromLTRB(52, 84, 52, bottomPad);
    final fitted = _mapController.computeFittedCamera(
      bounds,
      padding: padding,
      maxZoom: 17,
    );
    if (fitted != null) {
      _animateMainMapTo(
        fitted.center,
        fitted.zoom,
        duration: const Duration(milliseconds: 650),
      );
      return;
    }
    _mainMapAnimGen++;
    _mainMapCameraAnimTimer?.cancel();
    _mainMapCameraAnimTimer = null;
    _mapController.fitBounds(
      bounds,
      padding: padding,
      maxZoom: 17,
      duration: const Duration(milliseconds: 650),
    );
  }

  Future<void> _loadCommuterPreviewRoute(LatLng destination) async {
    final from = _commuterBookingPickup;
    if (from == null) {
      if (mounted &&
          _destination == destination &&
          _commuterBookingPickup == from) {
        setState(() {
          _commuterPreviewRoute = const [];
          _commuterPreviewRouteLoading = false;
        });
      }
      return;
    }
    if (mounted) {
      setState(() {
        _commuterPreviewRoute = const [];
        _commuterPreviewRouteLoading = true;
        if (_error?.startsWith('Could not load a road route:') ?? false) {
          _error = null;
        }
      });
    }
    final loadingOperation = _beginLoadingOverlay('Loading route preview');
    try {
      List<LatLng> points;
      try {
        final road = await widget.api.drivingRoute(
          fromLatitude: from.latitude,
          fromLongitude: from.longitude,
          toLatitude: destination.latitude,
          toLongitude: destination.longitude,
        );
        final roadPoints = [for (final pair in road) LatLng(pair[0], pair[1])];
        points = [
          if (roadPoints.first != from) from,
          ...roadPoints,
          if (roadPoints.last != destination) destination,
        ];
      } on ApiException catch (error) {
        if (mounted &&
            _destination == destination &&
            _commuterBookingPickup == from) {
          setState(() {
            _commuterPreviewRoute = const [];
            _commuterPreviewRouteLoading = false;
            _error = 'Could not load a road route: ${error.message}';
          });
        }
        return;
      }
      if (!mounted ||
          _destination != destination ||
          _commuterBookingPickup != from) {
        return;
      }
      setState(() {
        _commuterPreviewRoute = points;
        _commuterPreviewRouteLoading = false;
      });
      if (!_destinationCameraAnimating) {
        _fitCommuterPreviewRoute(points);
      }
      // The route preview owns its MapController and fits itself when these
      // points update. The full-stage map is replaced while a destination is
      // selected, so fitting the dashboard controller here targets a stale map.
    } finally {
      if (mounted &&
          _destination == destination &&
          _commuterBookingPickup == from) {
        setState(() => _commuterPreviewRouteLoading = false);
      }
      _endLoadingOverlay(loadingOperation);
    }
  }

  /// Total road distance in metres for the commuter's current preview route.
  /// Returns null while the route hasn't loaded or could not be fetched.
  double? get _commuterPreviewRouteMeters {
    final points = _commuterPreviewRoute;
    if (points.length < 2) return null;
    var total = 0.0;
    for (var i = 0; i < points.length - 1; i++) {
      total += _distanceMetres(points[i], points[i + 1]) ?? 0;
    }
    // The OSRM road is already road-length; only the two-point straight-line
    // fallback needs the road factor applied, and we can't distinguish them
    // here — using the factor on both slightly over-estimates the road case but
    // that is the right direction for a "how long will this take" label.
    return total > 0 ? total : null;
  }

  /// Human-readable ETA for the commuter's current preview route. Null while
  /// the route hasn't loaded or the distance is unknown.
  String? get _commuterPreviewEta {
    final metres = _commuterPreviewRouteMeters;
    if (metres == null) return null;
    // Nominal motorbike speed (most vehicles are CLP two-wheelers).
    return _etaTextForLeg(metres, null);
  }

  void _invalidateDestinationSearch() {
    _destinationSearchTimer?.cancel();
    _destinationSearchGeneration++;
    _placeSearchPending = null;
  }

  void _onDestinationQueryChanged(String value) {
    _invalidateDestinationSearch();
    final generation = _destinationSearchGeneration;
    final query = value.trim();
    if (query.isEmpty && _destination != null && _role == 'CLB') {
      _clearDestination(returnToBooking: true);
      return;
    }
    if (query.length < 3) {
      setState(() {
        _destinationSuggestions = const [];
        _searchingDestination = false;
      });
      return;
    }
    setState(() => _searchingDestination = true);
    _destinationSearchTimer = Timer(
      const Duration(milliseconds: 700),
      () => unawaited(_searchDestination(query, generation)),
    );
  }

  Future<void> _searchDestination([String query = '', int? generation]) async {
    generation ??= _destinationSearchGeneration;
    final cacheKey = query;
    final cached = _placeSearchResults[cacheKey];
    if (cached != null) {
      if (!_destinationSearchStillCurrent(query, generation)) return;
      setState(() {
        _destinationSuggestions = cached;
        _searchingDestination = false;
      });
      return;
    }
    if (_placeSearchBusy) {
      // The public geocoders throttle past one request per second, so only the
      // newest keystroke is worth running once the request in flight lands.
      if (_destinationSearchStillCurrent(query, generation)) {
        _placeSearchPending = (query: cacheKey, generation: generation);
      }
      return;
    }
    if (!_destinationSearchStillCurrent(query, generation)) return;
    _placeSearchBusy = true;
    final loadingOperation = _beginLoadingOverlay('Searching destinations');
    try {
      final results = await widget.api.searchPlaces(
        query,
        latitude: _currentLocation?.latitude,
        longitude: _currentLocation?.longitude,
      );
      if (_placeSearchResults.length > 40) _placeSearchResults.clear();
      _placeSearchResults[cacheKey] = results;
      if (!_destinationSearchStillCurrent(query, generation)) return;
      setState(() {
        _destinationSuggestions = results;
        _searchingDestination = false;
      });
    } on ApiException catch (error) {
      if (!_destinationSearchStillCurrent(query, generation)) return;
      setState(() {
        _destinationSuggestions = const [];
        _searchingDestination = false;
        _error = error.message;
      });
    } on TimeoutException {
      if (!_destinationSearchStillCurrent(query, generation)) return;
      setState(() {
        _destinationSuggestions = const [];
        _searchingDestination = false;
        _error = 'Place search timed out. Try again.';
      });
    } finally {
      _endLoadingOverlay(loadingOperation);
      _placeSearchBusy = false;
      final pending = _placeSearchPending;
      _placeSearchPending = null;
      if (pending != null &&
          pending.generation != generation &&
          pending.generation == _destinationSearchGeneration &&
          _destinationSearchStillCurrent(pending.query, pending.generation)) {
        unawaited(_searchDestination(pending.query, pending.generation));
      }
    }
  }

  /// A response that arrives after the box moved on must not overwrite
  /// what the commuter is now looking at.
  bool _destinationSearchStillCurrent(String query, [int? generation]) =>
      mounted &&
      (generation == null || generation == _destinationSearchGeneration) &&
      _destinationController.text.trim() == query;

  void _chooseDestinationSuggestion(Map<String, dynamic> place) {
    final label = place['label'];
    final point = _coordinatePoint(place['latitude'], place['longitude']);
    if (point == null) {
      setState(
        () => _error = 'That destination returned invalid map coordinates.',
      );
      return;
    }
    _invalidateDestinationSearch();
    final openedFromOverview = _role == 'CLB' && _navIndex == _kNavOverview;
    if (openedFromOverview) _overviewDestinationFocusNode.unfocus();
    _destinationController.text = label is String ? label : '';
    _setDestination(
      point,
      label: label is String ? label : null,
      showRoutePreview: true,
    );
    if (openedFromOverview) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openCommuterBooking();
      });
    }
  }

  void _clearDestination({bool returnToBooking = true}) {
    _invalidateDestinationSearch();
    _destinationController.clear();
    _destinationFocusNode.unfocus();
    _mainMapAnimGen++;
    _destinationCameraAnimating = false;
    _mainMapCameraAnimTimer?.cancel();
    _mainMapCameraAnimTimer = null;
    final targetLocation = _currentLocation ?? _commuterBookingPickup;
    setState(() {
      _destination = null;
      _destinationLabel = null;
      _destinationRestored = false;
      _destinationSuggestions = const [];
      _searchingDestination = false;
      _choosingRider = false;
      _riderSelectionSheetOpen = false;
      _riderVehicleFilter = null;
      _selectedRiderId = null;
      _selectedRiderSnapshot = null;
      _commuterPreviewRoute = const [];
      _commuterPreviewRouteLoading = false;
      if (_role == 'CLB') {
        _commuterFullMapView = false;
        _commuterMapExpanded = false;
      }
      if (returnToBooking && _role == 'CLB') {
        _bookingPanelOpen = true;
        _sheetAtFull = true;
        if (targetLocation != null) {
          _mapCenter = targetLocation;
          _mapZoom = 15;
        }
      }
    });
    if (_role == 'CLB' && returnToBooking && targetLocation != null) {
      final overlayPx = isMapLibrePlatformSupported
          ? (_commuterSheetOverlayPx > 0
                ? _commuterSheetOverlayPx
                : 298.0 + MediaQuery.paddingOf(context).bottom)
          : 0.0;
      _animateMainMapTo(
        targetLocation,
        15,
        duration: const Duration(milliseconds: 550),
        bottomOverlayPx: overlayPx,
      );
    }
    if (returnToBooking && _role == 'CLB') {
      _selectTab(_kNavHome);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _destination != null) return;
        if (!_bookingPanelOpen || !_sheetAtFull) {
          setState(() {
            _commuterFullMapView = false;
            _bookingPanelOpen = true;
            _sheetAtFull = true;
          });
        }
        _animateSheetTo(_kSheetFull);
      });
    }
    unawaited(_persistDashboardState());
  }

  void _selectRider(int riderId, {Map<String, dynamic>? details}) {
    if (_destination == null) {
      setState(
        () => _error = 'Choose your destination before picking a Rider.',
      );
      _destinationFocusNode.requestFocus();
      return;
    }
    setState(() {
      _selectedRiderId = riderId;
      _choosingRider = false;
      _riderSelectionSheetOpen = false;
      Map<String, dynamic>? nearbyRider;
      for (final rider in _nearbyRiders) {
        if (_intValue(rider['id']) == riderId) {
          nearbyRider = rider;
          break;
        }
      }
      _selectedRiderSnapshot = {...?nearbyRider, ...?details, 'id': riderId};
    });
    _riderDiscoveryTimer?.cancel();
    _riderDiscoveryTimer = null;
    unawaited(_persistDashboardState());
    if (_role == 'CLB') {
      _expandBookingSheet();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _selectedRiderId != riderId) return;
        _keepDestinationMarkerClearOfBookingCard();
      });
    }
  }

  void _keepDestinationMarkerClearOfBookingCard() {
    final destination = _destination;
    final renderBox = _mapKey.currentContext?.findRenderObject();
    if (destination == null || renderBox is! RenderBox || !_mapReady) return;

    final camera = _mapController.camera;
    final markerPoint = camera.latLngToScreenOffset(destination);
    final targetY = renderBox.size.height * 0.4;
    if (markerPoint.dy <= targetY) return;

    final nextCenter = camera.screenOffsetToLatLng(
      Offset(
        renderBox.size.width / 2,
        renderBox.size.height / 2 + markerPoint.dy - targetY,
      ),
    );
    _mapController.move(nextCenter, camera.zoom);
    _mapCenter = _mapController.camera.center;
    _mapZoom = _mapController.camera.zoom;
    unawaited(_persistDashboardState());
  }

  static const String _kGroupRideNotApplicableMessage =
      "Passenger count isn't applicable to this Rider, kindly adjust.";

  int? _riderPassengerCount(Map<String, dynamic>? rider) {
    if (rider == null) return null;
    final direct = _intValue(rider['passenger_count']);
    if (direct > 0) return direct;
    final vehicle = _mapValue(rider['vehicle']);
    final fromVehicle = _intValue(vehicle?['passenger_count']);
    if (fromVehicle > 0) return fromVehicle;
    final vehicleType =
        ((vehicle?['type'] ?? vehicle?['vehicle_type']) as String? ?? '')
            .trim()
            .toLowerCase();
    if (vehicleType == 'motorcycle' || vehicleType == 'motor taxi') {
      return 1;
    }
    return null;
  }

  bool _isRiderApplicableForRideType(Map<String, dynamic>? rider) {
    if (!_commuterGroupRideSelected) return true;
    final capacity = _riderPassengerCount(rider);
    return capacity == null || capacity > 1;
  }

  // Tapping a Rider pin opens their profile before the request goes out, so
  // the commuter can see the vehicle, completed rides and rating they are
  // choosing.
  Future<void> _openRiderDetails(int riderId) async {
    final messenger = ScaffoldMessenger.of(context);
    Map<String, dynamic> details;
    final loadingOperation = _beginLoadingOverlay('Loading Rider details');
    try {
      try {
        details = await widget.api.riderDetails(riderId);
      } on ApiException catch (error) {
        if (!mounted) return;
        setState(() {
          _selectedRiderId = null;
          _selectedRiderSnapshot = null;
          _error = error.message;
        });
        unawaited(_loadNearbyRiders());
        return;
      } on TimeoutException {
        if (mounted) {
          messenger.showSnackBar(
            const SnackBar(
              content: Text('Rider details timed out. Try again.'),
            ),
          );
        }
        return;
      }
    } finally {
      _endLoadingOverlay(loadingOperation);
    }
    if (!mounted) return;

    Map<String, dynamic>? pinRider;
    for (final rider in _nearbyRiders) {
      if (_intValue(rider['id']) == riderId) {
        pinRider = rider;
        break;
      }
    }
    final destinationSelected = _destination != null;
    final riderAvailable =
        pinRider?['available'] != false && details['available'] != false;
    final passengerCount =
        _riderPassengerCount(details) ?? _riderPassengerCount(pinRider);
    final groupRideIncompatible =
        _commuterGroupRideSelected &&
        passengerCount != null &&
        passengerCount <= 1;
    final canRequestRide =
        destinationSelected &&
        riderAvailable &&
        _activeRides.isEmpty &&
        !groupRideIncompatible;
    // Before a ride exists there is no live speed to divide by, so the modal
    // quotes the city figure for this vehicle type against the same road factor
    // the in-ride ETAs use.
    final vehicleType = _mapValue(details['vehicle'])?['type'];
    final citySpeedType = vehicleType is String ? vehicleType : null;
    final riderMetres = _doubleValue(pinRider?['distance_meters']);
    final tripMetres = _distanceMetres(_commuterBookingPickup, _destination);
    final pickupEtaLabel = riderMetres <= 0
        ? null
        : _etaTextForLeg(riderMetres * _kRoadFactor, citySpeedType);
    final tripDistanceLabel = tripMetres == null
        ? null
        : _formatDistance(tripMetres * _kRoadFactor);
    final dropoffEtaLabel = tripMetres == null
        ? null
        : _etaTextForLeg(tripMetres * _kRoadFactor, citySpeedType);
    var adjustRideRequested = false;
    final chosen = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (pageContext) => RiderProfilePage(
          details: details,
          photoUrl: _photoUrl,
          distanceLabel: _formatDistance(pinRider?['distance_meters']),
          positionLabel: _riderPositionAgeLabel(pinRider),
          pickupEtaLabel: pickupEtaLabel,
          tripDistanceLabel: tripDistanceLabel,
          dropoffEtaLabel: dropoffEtaLabel,
          dropoffLabel: _destinationLabel,
          passengerCount: passengerCount,
          passengerMismatchMessage: groupRideIncompatible
              ? _kGroupRideNotApplicableMessage
              : null,
          onAdjustRideType: groupRideIncompatible
              ? () {
                  adjustRideRequested = true;
                  Navigator.pop(pageContext, false);
                }
              : null,
          canChoose: canRequestRide,
          schedulePickup:
              _commuterScheduleModeSelected && _scheduledPickupAt != null,
          chooseDisabledLabel: _activeRides.isNotEmpty
              ? 'Finish your current trip first'
              : !riderAvailable
              ? 'Rider is on a trip'
              : groupRideIncompatible
              ? 'Group Ride not applicable'
              : 'Choose drop-off first',
          onCancel: () => Navigator.pop(pageContext),
          onChoose: () => Navigator.pop(pageContext, true),
          onMessage: () => _openConversationWith(
            _intValue(details['id']),
            details['name'] as String? ?? 'Rider',
          ),
        ),
      ),
    );
    if (!mounted) return;
    if (adjustRideRequested) {
      _returnToCommuterBooking();
      return;
    }
    if (chosen != true) return;
    if (!destinationSelected) {
      // The field lives inside the collapsible sheet, so it has to be revealed
      // before the focus request can be seen.
      _openBookingPanel();
      setState(() => _error = 'Search and choose your drop-off first.');
      _destinationFocusNode.requestFocus();
      return;
    }
    _selectRider(riderId, details: details);
    await _requestRide();
  }

  Future<void> _startChoosingRider() async {
    if (_destination == null) {
      setState(() => _error = 'Search and choose your destination first.');
      _destinationFocusNode.requestFocus();
      return;
    }
    _destinationFocusNode.unfocus();
    setState(() {
      _choosingRider = true;
      _riderSelectionSheetOpen = true;
      _riderMapFilterExpanded = false;
      _riderVehicleFilter = null;
      _ridersFramed = false;
      _bookingPanelOpen = false;
      _sheetAtFull = false;
      _error = null;
    });
    _nearbyRiderRatingAttempts.clear();
    _riderDiscoveryTimer?.cancel();
    _riderDiscoveryTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_choosingRider) {
        _riderDiscoveryTimer?.cancel();
        _riderDiscoveryTimer = null;
        return;
      }
      unawaited(_pollNearbyRidersWhileChoosing());
    });
    _animateSheetTo(_kSheetHidden);
    _showRidersOnMap();

    final loadingOperation = _beginLoadingOverlay('Finding nearby Riders');
    try {
      var locationUpdated = false;
      try {
        await _sendPosition(await _currentPosition());
        locationUpdated = true;
      } on LocationServiceDisabledException {
        _showLocationError('Enable location services to find nearby Riders.');
      } on PermissionDeniedException {
        _showLocationError('Allow location access to find nearby Riders.');
      } on PlatformException {
        _showLocationError('Location access is unavailable on this device.');
      } on MissingPluginException {
        _showLocationError('Location services are unavailable right now.');
      } on TimeoutException {
        _showLocationError('Location search timed out. Try again.');
      } on _InvalidPositionException catch (error) {
        _showLocationError(error.message);
      } on ApiException catch (error) {
        _showLocationError(error.message);
      }

      final loaded = await _loadNearbyRiders();
      if (!mounted) return;
      if (loaded && locationUpdated) setState(() => _error = null);
      await _loadNearbyRiderVehicleTypes();
      if (!mounted) return;
      if (loaded) _loadNearbyRiderRatings();
      _showRidersOnMap();
      if (loaded && locationUpdated && _nearbyRiders.isEmpty) {
        setState(
          () =>
              _error = 'No active Riders nearby right now. Try again shortly.',
        );
      }
      await _persistDashboardState();
    } finally {
      _endLoadingOverlay(loadingOperation);
    }
  }

  // Fits the camera around the Commuter, the destination and every Rider
  // so the "Choose a rider" step always lands on a map with visible pins.
  void _showRidersOnMap() {
    if (!_mapReady) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showRidersOnMap();
      });
      return;
    }
    final points = <LatLng>[
      ?_currentLocation,
      ?_destination,
      for (final rider in _nearbyRiders)
        ?_coordinatePoint(rider['latitude'], rider['longitude']),
    ];
    if (points.isEmpty) {
      final center = _mapCenter ?? const LatLng(0, 0);
      final zoom = _mapCenter == null ? 2.0 : _mapZoom;
      _mapCenter = center;
      _mapZoom = zoom;
      _mapController.move(center, zoom);
      unawaited(_persistDashboardState());
      return;
    }
    final distinctPoints = points.toSet().toList(growable: false);
    if (distinctPoints.length < 2) {
      final center = distinctPoints.first;
      _mapCenter = center;
      _mapZoom = 14;
      _mapController.move(center, 14);
      _ridersFramed = _nearbyRiders.isNotEmpty;
      unawaited(_persistDashboardState());
      return;
    }
    _mapController.fitBounds(
      LatLngBounds.fromPoints(distinctPoints),
      // Keeps the fitted points inside the band that is neither under the
      // header overlays nor under the peeking booking sheet. Photo pins are
      // drawn above their point, so the top needs the extra room.
      padding: const EdgeInsets.fromLTRB(48, 230, 48, 190),
      maxZoom: 16,
    );
    _ridersFramed = true;
    _mapCenter = _mapController.camera.center;
    _mapZoom = _mapController.camera.zoom;
    unawaited(_persistDashboardState());
  }

  void _moveDestinationTo(Offset globalPosition) {
    // A two-finger zoom starts with whichever finger lands first, and quite
    // often that finger is on the flag. Its pan recognizer keeps following it
    // while the map scales, which would re-plant the drop-off mid-gesture, so a
    // drag only counts while the map is holding one pointer.
    if (_pointersOnMap > 1) {
      if (_draggingDestination) _endDestinationDrag();
      return;
    }
    final renderBox = _mapKey.currentContext?.findRenderObject();
    if (!_mapReady || renderBox is! RenderBox) return;
    final point = _mapController.camera.screenOffsetToLatLng(
      renderBox.globalToLocal(globalPosition) + _destinationDragAnchorOffset,
    );
    final movingSavedHome =
        _role == 'CLB' &&
        _sameSavedPlaceCoordinate(_destination, _commuterHomeLocation);
    setState(() {
      _destination = point;
      _destinationRestored = false;
      final pickup = _commuterBookingPickup;
      _commuterPreviewRoute = pickup == null ? const [] : [pickup, point];
      if (movingSavedHome) _moveSavedCommuterHomeTo(point);
      if (_destinationLabel != null) {
        _invalidateDestinationSearch();
        _destinationLabel = null;
        _destinationController.clear();
      }
    });
  }

  void _startDestinationDrag(Offset globalPosition) {
    final destination = _destination;
    final renderBox = _mapKey.currentContext?.findRenderObject();
    if (destination == null || renderBox is! RenderBox || !_mapReady) return;
    final fingerOffset = renderBox.globalToLocal(globalPosition);
    _destinationDragAnchorOffset =
        _mapController.camera.latLngToScreenOffset(destination) - fingerOffset;
    _startDestinationEdgePan(globalPosition);
  }

  void _startDestinationEdgePan(Offset globalPosition) {
    _destinationDragPosition = globalPosition;
    _destinationEdgePanTimer ??= Timer.periodic(
      const Duration(milliseconds: 40),
      (_) => _panMapWithDestinationDrag(),
    );
  }

  void _panMapWithDestinationDrag() {
    final globalPosition = _destinationDragPosition;
    final renderBox = _mapKey.currentContext?.findRenderObject();
    if (!_draggingDestination ||
        globalPosition == null ||
        _pointersOnMap > 1 ||
        !_mapReady ||
        renderBox is! RenderBox) {
      return;
    }

    const edgeSize = 64.0;
    final local = renderBox.globalToLocal(globalPosition);
    final size = renderBox.size;
    double edgeStrength(double position, double extent) {
      if (position < edgeSize) {
        return -((edgeSize - position) / edgeSize).clamp(0.0, 1.0);
      }
      if (position > extent - edgeSize) {
        return ((position - (extent - edgeSize)) / edgeSize).clamp(0.0, 1.0);
      }
      return 0;
    }

    final horizontal = edgeStrength(local.dx, size.width);
    final vertical = edgeStrength(local.dy, size.height);
    if (horizontal == 0 && vertical == 0) return;
    const panPixelsPerTick = 8.0;
    final horizontalPan = horizontal * panPixelsPerTick;
    final verticalPan = vertical * panPixelsPerTick;
    if (horizontalPan == 0 && verticalPan == 0) return;

    final camera = _mapController.camera;
    final center = Offset(size.width / 2, size.height / 2);
    final nextCenter = camera.screenOffsetToLatLng(
      center + Offset(horizontalPan, verticalPan),
    );
    _mapController.move(nextCenter, camera.zoom);
    _cameraMovedByHand = true;
    _mapCenter = _mapController.camera.center;
    _mapZoom = _mapController.camera.zoom;
    _moveDestinationTo(globalPosition);
    _scheduleDashboardPersist();
  }

  void _endDestinationDrag() {
    _destinationEdgePanTimer?.cancel();
    _destinationEdgePanTimer = null;
    _destinationDragPosition = null;
    _destinationDragAnchorOffset = Offset.zero;
    if (mounted) setState(() => _draggingDestination = false);
  }

  // The flag is the drop-off, so a moved pin also re-labels the searched place
  // and the request payload instead of keeping the original suggestion.
  Future<void> _syncDestinationLabelFromFlag() async {
    final point = _destination;
    if (point == null) return;
    final String label;
    try {
      label =
          await widget.api.reverseGeocode(
            latitude: point.latitude,
            longitude: point.longitude,
          ) ??
          '';
    } on ApiException {
      return;
    } on TimeoutException {
      return;
    }
    if (label.isEmpty || !mounted || _destination != point) return;
    _invalidateDestinationSearch();
    setState(() {
      _destinationLabel = label;
      _destinationController.text = label;
      _destinationSuggestions = const [];
    });
    await _persistDashboardState();
  }

  void _expandBookingSheet() {
    if (_role == 'CLB' && _activeRides.isNotEmpty) return;
    if (!_bookingPanelOpen) setState(() => _bookingPanelOpen = true);
    final splitLayout =
        _role == 'CLB' && _destination != null && _activeRides.isEmpty;
    setState(() => _sheetAtFull = !splitLayout);
    _animateSheetTo(splitLayout ? _kCommuterSplitSheet : _kSheetFull);
  }

  void _toggleCommuterBookingHeight() {
    if (_role == 'CLB' && _activeRides.isNotEmpty) return;
    final splitLayout =
        _role == 'CLB' && _destination != null && _activeRides.isEmpty;
    if (!_bookingPanelOpen) {
      _expandBookingSheet();
      return;
    }

    final atFullHeight =
        splitLayout &&
        _sheetController.isAttached &&
        _sheetController.size >= _kSheetFull - 0.01;
    final targetSize = splitLayout
        ? (atFullHeight ? _kCommuterSplitSheet : _kSheetFull)
        : (_sheetAtFull ? _kSheetHalf : _kSheetFull);
    setState(() {
      _sheetAtFull = targetSize == _kSheetFull;
    });
    _animateSheetTo(targetSize);
  }

  // The menu button pulses blue while the Rider is online. The pulse is
  // owned by _PulseBuilder so a tick repaints the button instead of the map.
  void _showRiderAvailabilityBanner({required bool online}) {
    if (!mounted) return;
    setState(() {
      _riderAvailabilityBannerOnline = online;
      _riderAvailabilityBannerGeneration++;
    });
  }

  Future<void> _changeAvailability() async {
    await _perform(() async {
      await _captureLocation();
      try {
        await widget.api.updateAvailability(online: true, available: true);
      } on ApiException catch (error) {
        // A timed-out POST may have committed on the server before its reply
        // was lost. Read back the authoritative state instead of leaving this
        // dashboard offline while Commuters can already see the Rider.
        if (!error.message.toLowerCase().contains('timed out')) rethrow;
        final availability = await widget.api.riderAvailability();
        if (availability['online'] != true ||
            availability['available'] != true) {
          rethrow;
        }
      }
      if (mounted) {
        setState(() {
          _online = true;
          _available = true;
        });
        _showRiderAvailabilityBanner(online: true);
      }
      await _syncLocationUpdates();
      await _persistDashboardState();
    }, loadingMessage: 'Updating Rider availability');
  }

  Future<void> _goOfflineFromMenu() async {
    if (_busy || !_online) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    final loadingOperation = _beginLoadingOverlay('Going offline');
    try {
      await widget.api.updateAvailability(online: false, available: false);
      if (!mounted) return;
      setState(() {
        _online = false;
        _available = false;
      });
      // A tone ringing for a request the Rider can no longer take.
      await _silenceRingtone();
      await _syncLocationUpdates();
      await _persistDashboardState();
      _showRiderAvailabilityBanner(online: false);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    } on TimeoutException {
      if (mounted) {
        setState(() => _error = 'The request timed out. Try again.');
      }
      messenger.showSnackBar(
        const SnackBar(content: Text('The request timed out. Try again.')),
      );
    } finally {
      _endLoadingOverlay(loadingOperation);
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Offline, a Rider has no reason to stream positions — but they still need a
  /// fix to open their map on, and the one attempt made at sign-in lands before
  /// the browser prompt has been answered more often than not. Keep trying,
  /// quietly and without raising the prompt again, until a position arrives.
  void _syncIdleRiderFix() {
    if (_currentLocation != null) {
      _riderIdleFixTimer?.cancel();
      _riderIdleFixTimer = null;
      return;
    }
    _riderIdleFixTimer ??= Timer.periodic(const Duration(seconds: 20), (_) {
      if (_currentLocation != null || _online || _activeRides.isNotEmpty) {
        _riderIdleFixTimer?.cancel();
        _riderIdleFixTimer = null;
        return;
      }
      unawaited(_captureLocalPosition());
    });
  }

  Future<void> _syncLocationUpdates() async {
    if (_role != 'CLP') return;
    if (_activeRides.isEmpty) unawaited(_refreshNearbyRequests());
    _riderRequestTimer ??= Timer.periodic(const Duration(seconds: 5), (_) {
      if (_activeRides.isEmpty) {
        unawaited(_refreshNearbyRequests());
      }
      if (_online) unawaited(_refreshNearbyCommuters());
    });

    final shouldTrack = _online || _activeRides.isNotEmpty;
    if (!shouldTrack) {
      // The geolocator stream cancel may never complete on some platforms, so
      // it must stay fire-and-forget (same as in dispose()).
      unawaited(_locationSubscription?.cancel());
      _locationSubscription = null;
      _locationStreamDistance = null;
      _riderLocationTimer?.cancel();
      _riderLocationTimer = null;
      _riderLocationInterval = null;
      _syncIdleRiderFix();
      return;
    }
    _riderIdleFixTimer?.cancel();
    _riderIdleFixTimer = null;
    final distance = _activeRides.isNotEmpty ? 5 : 10;
    final interval = _activeRides.isNotEmpty
        ? const Duration(seconds: 10)
        : const Duration(seconds: 15);
    if (_locationSubscription == null || _locationStreamDistance != distance) {
      unawaited(_locationSubscription?.cancel());
      _locationStreamDistance = distance;
      _locationSubscription =
          Geolocator.getPositionStream(
            locationSettings: LocationSettings(
              accuracy: LocationAccuracy.bestForNavigation,
              distanceFilter: distance,
            ),
          ).listen(
            (position) => unawaited(_onStreamPosition(position)),
            onError: (Object error) {
              if (mounted) {
                setState(() => _error = 'Location updates stopped: $error');
              }
            },
          );
    }
    if (_riderLocationTimer == null || _riderLocationInterval != interval) {
      _riderLocationTimer?.cancel();
      _riderLocationInterval = interval;
      _riderLocationTimer = Timer.periodic(
        interval,
        (_) => unawaited(_pollRiderLocation()),
      );
    }
    if (_online) {
      unawaited(_refreshNearbyCommuters());
    } else {
      if (_nearbyCommuters.isNotEmpty) {
        setState(() => _nearbyCommuters = []);
      }
    }
  }

  /// The one instance the dashboard ring and the profile previews share. Built
  /// on first use, so a Commuter - or a Rider who never goes near a tone - never
  /// pays for an audio element.
  RideRingtonePlayer get _ringtone => _ringtonePlayer ??= RideRingtonePlayer();

  /// Rings the Rider's chosen tone while an addressed request is still waiting.
  /// The player leaves a ring for the same URL alone, so polling does not
  /// restart the sound from the beginning.
  Future<void> _ringForIncomingRequest() async {
    final path = _ringtonePath;
    if (_role != 'CLP' || path == null || path.isEmpty) return;
    await _ringtone.startRing(ringtoneUrl(widget.api.baseUrl, path));
  }

  /// Stops without creating anything: there is no point building a player just
  /// to be told to stop the one that was never started.
  Future<void> _silenceRingtone() async {
    await _ringtonePlayer?.stopRing();
  }

  /// Keeps the tone aligned with pending requests, including one whose prompt
  /// is currently open or has been dismissed without a decision.
  Future<void> _syncRingtone() async {
    final waiting =
        _role == 'CLP' &&
        _online &&
        _activeRides.isEmpty &&
        _nearbyRequests.isNotEmpty;
    if (waiting && _ringtonePath != null && _ringtonePath!.isNotEmpty) {
      await _ringForIncomingRequest();
    } else {
      await _silenceRingtone();
    }
  }

  /// Name of the tone the Rider hears, for the profile row that opens the
  /// picker. An upload is stored under a random name, so it is described rather
  /// than quoted.
  String get _ringtoneLabel {
    final path = _ringtonePath;
    if (path == null || path.isEmpty) return 'Silent';
    if (path.contains('/rider-ringtones/')) return 'Your own tone';
    final file = path.split('/').last;
    final dot = file.lastIndexOf('.');
    final name = (dot > 0 ? file.substring(0, dot) : file)
        .replaceAll(RegExp(r'[_\-\.]+'), ' ')
        .trim();
    return name.isEmpty ? 'Chosen tone' : name;
  }

  void _applyNoticeSoundPreferences(NoticeSoundPreferences preferences) {
    if (!mounted) return;
    setState(() {
      _noticeSuccessSound = preferences.effectiveSuccessPath;
      _noticeRevertSound = preferences.effectiveRevertPath;
    });
  }

  Future<void> _showRingtonePicker() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * 0.82,
    ),
    builder: (sheetContext) => _RingtonePickerSheet(
      api: widget.api,
      player: _ringtone,
      initialPath: _ringtonePath,
      // The dashboard rings straight from this field, so a tone chosen in the
      // profile page is the tone the next request arrives to.
      onSelected: (path) {
        setState(() => _ringtonePath = path);
        unawaited(_syncRingtone());
      },
    ),
  );

  Future<void> _refreshNearbyRequests() async {
    if (_requestRefreshInProgress || !mounted || _activeRides.isNotEmpty) {
      return;
    }
    _requestRefreshInProgress = true;
    try {
      final requests = await widget.api.nearbyRequests();
      if (!mounted) return;
      final previousIds = _nearbyRequests
          .map((request) => _intValue(request['id']))
          .toSet();
      final arrived = requests.any(
        (request) => !previousIds.contains(_intValue(request['id'])),
      );
      // The same offer back is the common case while idle, and it has nothing
      // to redraw: only a different list is worth rebuilding the dashboard for.
      if (!_sameRows(_nearbyRequests, requests)) {
        setState(() => _nearbyRequests = requests);
      }
      // Requests the server stopped offering are no longer worth remembering,
      // so a re-offered request can prompt again.
      _promptedRequestIds.removeWhere(
        (id) => !requests.any((item) => _intValue(item['id']) == id),
      );
      // Nothing here pulls the panel forward: the sheet is opened by the
      // swipe at the bottom edge, and the modal below is what reaches the
      // Rider when a commuter asks for a ride.
      // Every new request also lands in the inbox, so skip past the cached
      // notification list instead of showing a stale badge for a minute.
      if (arrived) _notificationsFetchedAt = null;
      _promptIncomingRequest();
      // A request that expired, was cancelled, or went to another Rider while
      // this poll was out must not leave the tone running.
      if (_nearbyRequests.isEmpty) {
        unawaited(_silenceRingtone());
      } else if (_online) {
        unawaited(_syncRingtone());
      }
    } on ApiException catch (error) {
      if (mounted && _activeRides.isEmpty) {
        setState(() => _error = error.message);
      }
    } on TimeoutException {
      if (mounted && _activeRides.isEmpty) {
        setState(() => _error = 'Nearby request search timed out.');
      }
    } finally {
      _requestRefreshInProgress = false;
    }
  }

  /// Shows the Accept/Reject modal for the closest request the Rider has not
  /// been shown yet. Prompting is remembered per request id so a dismissed
  /// modal does not come back every 15 seconds.
  void _promptIncomingRequest() {
    // Deliberately not gated on _busy: a prompt costs nothing, and gating it
    // meant a Rider with any action in flight never saw the request at all.
    if (_role != 'CLP' ||
        _incomingRequestDialogOpen ||
        !_online ||
        _activeRides.isNotEmpty) {
      return;
    }
    final pending = _nearbyRequests
        .where(
          (request) => !_promptedRequestIds.contains(_intValue(request['id'])),
        )
        .firstOrNull;
    if (pending == null) return;
    unawaited(_showIncomingRequest(pending));
  }

  Future<void> _showIncomingRequest(Map<String, dynamic> request) async {
    final id = _intValue(request['id']);
    _promptedRequestIds.add(id);
    _incomingRequestDialogOpen = true;
    final String? outcome;
    try {
      outcome = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        backgroundColor: _surfaceOf(context),
        shape: _kModalSheetShape,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.92,
        ),
        builder: (_) => _IncomingRequestSheet(
          request: request,
          photoUrl: _photoUrl,
          api: widget.api,
          acceptBlockedReason:
              request['scheduled_pickup_at'] == null &&
                  _hasImminentScheduledRide
              ? 'Scheduled ride starting within 2 minutes'
              : null,
          onTapCommuter: () => _showCommuterDetails(
            request,
            rideStatus: request['status'] as String? ?? 'Requested',
          ),
        ),
      );
    } finally {
      _incomingRequestDialogOpen = false;
      // However this one ended, the Rider has seen it. Another request that
      // arrived alongside it keeps ringing until its own prompt closes.
      unawaited(_syncRingtone());
    }
    if (!mounted || outcome == null) return;
    if (outcome == 'accept') {
      await _acceptRequest(request);
    } else if (outcome == 'reject') {
      await _rejectRequest(request);
    }
  }

  Future<void> _refreshNearbyCommuters() async {
    if (_activeRides.isNotEmpty) return;
    try {
      final commuters = (await widget.api.nearbyCommuters())
          .where(
            (commuter) =>
                _intValue(commuter['id']) != _intValue(widget.user['id']),
          )
          .toList();
      if (mounted && !_sameRows(_nearbyCommuters, commuters)) {
        setState(() => _nearbyCommuters = commuters);
      }
    } on ApiException catch (error) {
      if (mounted && _activeRides.isEmpty) {
        setState(() => _error = error.message);
      }
    } on TimeoutException {
      if (mounted && _activeRides.isEmpty) {
        setState(() => _error = 'Nearby passenger search timed out.');
      }
    }
  }

  Future<void> _pollRiderLocation({bool force = false}) async {
    // A capture can outlast the poll interval, and stacking browser requests
    // is how the watch ended up starved in the first place.
    if (_locationPollInFlight) return;
    _locationPollInFlight = true;
    try {
      await _onStreamPosition(await _currentPosition(), force: force);
    } on LocationServiceDisabledException {
      if (mounted) {
        setState(
          () => _error = 'Turn on location services to share your location.',
        );
      }
    } on PermissionDeniedException {
      if (mounted) {
        setState(
          () => _error = 'Location permission is needed while you are online.',
        );
      }
    } on TimeoutException {
      if (mounted && _activeRides.isEmpty) {
        setState(
          () => _error =
              'No recent device location is available. Check that Location is enabled and try again.',
        );
      }
    } finally {
      _locationPollInFlight = false;
    }
  }

  /// The ride-state poll. Both ends need it: a pending request can be accepted,
  /// an active ride can move on or finish, and either change can bring a new
  /// message. Leaving the Rider out of it is what made their dashboard hold onto
  /// a ride that had already closed, and their Messages tab then retried a
  /// finished ride every five seconds forever.
  void _syncRidePolling() {
    final hasScheduledRide = _rides.any(
      (ride) => normalizeRideStatus(ride['status']) == 'Scheduled',
    );
    final shouldPoll =
        _activeRides.isNotEmpty ||
        hasScheduledRide ||
        (_role == 'CLB' &&
            _rideRequests.any(
              (request) =>
                  request['status'] == 'Requested' ||
                  request['status'] == 'Scheduled',
            ));
    if (!shouldPoll) {
      _ridePollTimer?.cancel();
      _ridePollTimer = null;
      _ridePollInterval = null;
      return;
    }
    final interval = _role == 'CLB' || hasScheduledRide
        ? const Duration(seconds: 5)
        : const Duration(seconds: 15);
    if (_ridePollTimer == null || _ridePollInterval != interval) {
      _ridePollTimer?.cancel();
      _ridePollInterval = interval;
      _ridePollTimer = Timer.periodic(interval, (_) {
        if (!_busy) unawaited(_refresh(silent: true));
      });
    }
  }

  /// The inbox and the ledger are the two things an administrator can change
  /// under somebody's feet, and until now the only loop that read them was the
  /// ride poll above, which is armed just while a trip is live. A dashboard with
  /// nothing on it was therefore deaf to a top-up until its owner pressed
  /// refresh. This asks those two questions on their own clock, and stands down
  /// while a ride is running because that poll already asks them.
  void _syncNoticePolling() {
    if (_ridePollTimer != null) {
      _noticePollTimer?.cancel();
      _noticePollTimer = null;
      return;
    }
    _noticePollTimer ??= Timer.periodic(_kNoticePollInterval, (_) {
      if (!_busy && !_refreshInProgress) unawaited(_pollNotices());
    });
  }

  /// The cheap half of a refresh: the two reads a points movement needs, with
  /// no ride history, no availability and no location sync behind them. The
  /// inbox cache is dropped first — a poll that answered from the minute-old
  /// copy of the list would report nothing new by definition.
  Future<void> _pollNotices() async {
    final pointsTask = _quietPoints();
    final topupTask = _quietTopupHistory();
    final availabilityTask = _quietRiderAvailability();
    _notificationsFetchedAt = null;
    final messages = await _quietNotifications();
    final points = await pointsTask;
    final topupHistory = await topupTask;
    final availability = await availabilityTask;
    if (!mounted) return;
    final balance = points['balance'] is String
        ? points['balance'] as String
        : _pointsBalance;
    final transactions =
        _listOfMaps(points['transactions']) ?? _pointsTransactions;
    final approved = availability?['approved'] == true;
    final online = availability?['online'] == true;
    final available = availability?['available'] == true;
    final vehicleType = availability?['vehicle_type'] as String?;
    final ringtonePath = availability?['ringtone_path'] as String?;
    final riderAvailabilityChanged =
        availability != null &&
        (approved != _approved ||
            online != _online ||
            available != _available ||
            vehicleType != _riderVehicleType ||
            ringtonePath != _ringtonePath);
    // Nothing arrived and nothing moved: the screen already says all of this,
    // so the tick costs a comparison rather than a rebuild.
    if (!_sameRows(_notifications, messages) ||
        balance != _pointsBalance ||
        !_sameRows(_pointsTransactions, transactions) ||
        !_sameRows(_topupHistory, topupHistory) ||
        riderAvailabilityChanged) {
      setState(() {
        _notifications = messages;
        _pointsBalance = balance;
        _pointsTransactions = transactions;
        _topupHistory = topupHistory;
        if (availability != null) {
          _approved = approved;
          _online = online;
          _available = available;
          _riderVehicleType = vehicleType;
          _riderVehicleDetails = availability;
          _ringtonePath = ringtonePath;
        }
      });
    }
    _maybeShowPointsDialog();
  }

  /// True while a copy of the thread is on screen, i.e. while fetching the
  /// messages is what marks them read.
  bool get _rideThreadOpen =>
      _navIndex == _kNavMessages || (_navIndex == _kNavHome && _mapChatOpen);

  /// The counter comes from the inbox summary, which never marks messages as
  /// read. The thread itself owns read markers when it is on screen.
  void _syncUnreadPolling({bool kick = false}) {
    if (_rideThreadOpen) {
      _unreadPollTimer?.cancel();
      _unreadPollTimer = null;
      return;
    }
    if (_unreadPollTimer != null) {
      if (kick) unawaited(_pollUnreadMessages());
      return;
    }
    unawaited(_pollUnreadMessages());
    _unreadPollTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => unawaited(_pollUnreadMessages()),
    );
  }

  Future<void> _pollUnreadMessages() async {
    try {
      final conversations = await widget.api.conversations();
      if (!mounted) return;
      final next = conversations.fold(
        0,
        (total, thread) => total + _intValue(thread['unread']),
      );
      if (next == _unreadMessageCount) return;
      final hasNewMessage = next > _unreadMessageCount;
      setState(() => _unreadMessageCount = next);
      final messageSound = _messageSound;
      if (hasNewMessage &&
          !_rideThreadOpen &&
          messageSound != null &&
          messageSound.isNotEmpty) {
        unawaited(
          _ringtone.playNotice(ringtoneUrl(widget.api.baseUrl, messageSound)),
        );
      }
    } on ApiException {
      // The dashboard refresh reports the same outage, and a stale count is not
      // worth a second error banner over the map.
    } on TimeoutException {
      // A missed tick only delays the number: the next one, or the dashboard
      // refresh, replaces it.
    }
  }

  Future<void> _maybeShowScheduledRideAcceptance(
    List<Map<String, dynamic>> rides,
    Map<int, String> previousRideStatuses,
  ) async {
    if (!mounted || _role != 'CLB') return;

    for (final ride in rides) {
      final rideId = _intValue(ride['id']);
      if (rideId <= 0 || _scheduledRideAcceptanceShownIds.contains(rideId)) {
        continue;
      }

      final previousStatus = previousRideStatuses[rideId];
      final status = normalizeRideStatus(ride['status']);
      final scheduledPickup = _parseUtcTimestamp(ride['scheduled_pickup_at']);
      if (previousStatus != 'Scheduled' ||
          !const ['Accepted', 'Arriving', 'In Progress'].contains(status) ||
          scheduledPickup == null) {
        continue;
      }

      _scheduledRideAcceptanceShownIds.add(rideId);
      final details = await widget.api.rideDetails(rideId);
      if (!mounted) return;

      final riderName =
          [details['rider_first_name'], details['rider_last_name']]
              .whereType<String>()
              .where((name) => name.trim().isNotEmpty)
              .join(' ')
              .trim();
      final pickupLabel = details['pickup_label'] is String
          ? (details['pickup_label'] as String).trim()
          : 'Pickup location';
      final destinationLabel = details['destination_label'] is String
          ? (details['destination_label'] as String).trim()
          : 'Selected destination';

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black.withValues(alpha: 0.58),
        builder: (_) => _ScheduledRideConfirmationDialog(
          riderName: riderName.isEmpty ? 'Rider' : riderName,
          pickupLabel: pickupLabel,
          destinationLabel: destinationLabel,
          pickupTime: scheduledPickup,
        ),
      );
      return;
    }
  }

  void _syncAssignedLocationPolling() {
    final activeRide = _activeRides.isEmpty ? null : _activeRides.first;
    if (_role != 'CLB' || activeRide == null) {
      _assignedLocationTimer?.cancel();
      _assignedLocationTimer = null;
      _assignedLocationInterpolationTimer?.cancel();
      _assignedLocationInterpolationTimer = null;
      _trackedRideId = null;
      _assignedRiderLocation = null;
      _commuterFollowingAssignedRider = false;
      return;
    }
    final rideId = _intValue(activeRide['id']);
    if (_trackedRideId == rideId && _assignedLocationTimer != null) return;
    _assignedLocationTimer?.cancel();
    _trackedRideId = rideId;
    _commuterFollowingAssignedRider = true;
    _cameraMovedByHand = false;
    if (_assignedRiderLocation case final riderLocation?) {
      _focusAssignedRider(riderLocation);
    }
    unawaited(_pollAssignedLocation(rideId));
    _assignedLocationTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => unawaited(_pollAssignedLocation(rideId)),
    );
  }

  Future<void> _pollAssignedLocation(int rideId) async {
    try {
      final location = await widget.api.assignedLocation(rideId);
      if (!mounted || _trackedRideId != rideId) return;
      final point = _coordinatePoint(
        location['latitude'],
        location['longitude'],
      );
      if (point == null) {
        final reported = location.containsKey('latitude');
        setState(() {
          _assignedRiderLocation = null;
          if (reported) {
            _error = 'The assigned Rider returned invalid map coordinates.';
          }
        });
        return;
      }
      final rawHeading = _doubleValue(location['heading']);
      final targetHeading = rawHeading > 0 && rawHeading <= 360
          ? rawHeading
          : _courseHeading ?? _assignedRiderHeading;
      _assignedLocationInterpolationTimer?.cancel();
      final start = _assignedRiderLocation ?? point;
      final startHeading = _assignedRiderHeading;
      var step = 0;
      _assignedLocationInterpolationTimer = Timer.periodic(
        const Duration(milliseconds: 120),
        (timer) {
          if (!mounted || _trackedRideId != rideId) {
            timer.cancel();
            return;
          }
          step++;
          final progress = Curves.easeInOutCubic.transform(
            (step / 15).clamp(0.0, 1.0).toDouble(),
          );
          final headingDelta =
              ((targetHeading - startHeading + 540) % 360) - 180;
          setState(() {
            _assignedRiderLocation = LatLng(
              start.latitude + (point.latitude - start.latitude) * progress,
              start.longitude + (point.longitude - start.longitude) * progress,
            );
            _assignedRiderHeading =
                (startHeading + headingDelta * progress) % 360;
          });
          if (progress >= 1) timer.cancel();
        },
      );
      if (_commuterFollowingAssignedRider) _focusAssignedRider(point);
      _noteRiderMovement(point);
      _syncActiveRoute();
    } on ApiException catch (error) {
      if (!mounted) return;
      // A ride completes on the server between two ticks, and the next poll is
      // then told the ride is gone. That is the ride ending, not a fault, so it
      // stops asking instead of painting a red banner the commuter has to
      // dismiss; the dashboard refresh drops the ride from the active list.
      if (error.statusCode == 404) {
        _assignedLocationTimer?.cancel();
        setState(() {
          _assignedLocationTimer = null;
          _trackedRideId = null;
          _assignedRiderLocation = null;
        });
        return;
      }
      setState(() => _error = error.message);
    } on TimeoutException {
      if (mounted) {
        setState(() => _error = 'Assigned Rider location timed out.');
      }
    }
  }

  void _focusAssignedRider(LatLng point) {
    if (!_commuterFollowingAssignedRider) return;
    final zoom = max(_mapZoom, 15.0);
    setState(() {
      _mapCenter = point;
      _mapZoom = zoom;
    });
    if (_mapReady) _mapController.move(point, zoom);
    _scheduleDashboardPersist();
  }

  void _syncActiveRoute() {
    final ride = _activeRides.isEmpty ? null : _activeRides.first;
    if (ride == null) {
      _routeKey = null;
      _dropoffKey = null;
      _speedAnchor = null;
      _rideSpeedMetersPerSecondValue = null;
      if (_routePoints != null ||
          _routeMeters != null ||
          _dropoffMeters != null ||
          _dropoffPoints != null) {
        setState(() {
          _routePoints = null;
          _routeMeters = null;
          _dropoffMeters = null;
          _dropoffPoints = null;
          _navigationRoute = NavigationRoute.empty;
        });
      }
      return;
    }
    _syncDropoffLeg(ride);
    final status = ride['status'] as String? ?? '';
    LatLng? from;
    LatLng? to;
    if (_role == 'CLB') {
      if (status == 'Accepted' || status == 'Arriving') {
        from = _assignedRiderLocation;
        to = _ridePickupPoint ?? _pickup ?? _currentLocation;
      } else if (status == 'In Progress') {
        // Once the trip has started the Commuter watches the Rider cover the
        // drop-off leg, so the line — and the time left on it — is drawn from
        // the Rider's live position rather than from where the trip began.
        from = _assignedRiderLocation ?? _pickup ?? _currentLocation;
        to = _destination ?? _rideDestinationPoint;
      }
    } else {
      from = _currentLocation;
      if (status == 'Accepted' || status == 'Arriving') {
        to = _ridePickupPoint;
      } else if (status == 'In Progress') {
        to = _rideDestinationPoint;
      }
    }
    if (from == null || to == null) {
      _routeKey = null;
      if (_routePoints != null || _routeMeters != null) {
        setState(() {
          _routePoints = null;
          _routeMeters = null;
          _navigationRoute = NavigationRoute.empty;
        });
      }
      return;
    }
    final start = from;
    final end = to;
    final key =
        '${ride['id']}-$status-'
        '${start.latitude.toStringAsFixed(3)},${start.longitude.toStringAsFixed(3)}-'
        '${end.latitude.toStringAsFixed(3)},${end.longitude.toStringAsFixed(3)}';
    if (key == _routeKey) return;
    _routeKey = key;
    // Only the Rider driving the leg has turns to read, and only the third-
    // person view asks for them. Everyone else keeps the plain line and the
    // single request it always made.
    final wantsTurns = _thirdPersonViewActive;
    unawaited(() async {
      List<LatLng> points;
      var navigation = NavigationRoute.empty;
      try {
        if (wantsTurns) {
          navigation = await widget.api.navigationRoute(
            fromLatitude: start.latitude,
            fromLongitude: start.longitude,
            toLatitude: end.latitude,
            toLongitude: end.longitude,
          );
          points = navigation.points
              .map((coordinate) => LatLng(coordinate[0], coordinate[1]))
              .toList(growable: false);
        } else {
          final coordinates = await widget.api.drivingRoute(
            fromLatitude: start.latitude,
            fromLongitude: start.longitude,
            toLatitude: end.latitude,
            toLongitude: end.longitude,
          );
          points = coordinates
              .map((coordinate) => LatLng(coordinate[0], coordinate[1]))
              .toList(growable: false);
        }
      } on ApiException {
        points = [start, end];
      } on TimeoutException {
        points = [start, end];
      }
      if (!mounted || _routeKey != key) return;
      final usable = points.length < 2 ? null : points;
      setState(() {
        _routePoints = usable;
        _routeMeters = usable == null ? null : _polylineMeters(usable);
        _navigationRoute = usable == null ? NavigationRoute.empty : navigation;
      });
    }());
  }

  /// Switch the third-person view on or off, for this account only.
  ///
  /// The map has to be handed back to north when the view ends: a street left
  /// pointing sideways reads as a broken map to anyone who did not turn it.
  void _setThirdPersonView(bool enabled) {
    if (_role != 'CLP') return;
    if (_tppEnabled == enabled) return;
    if (enabled) _selectTab(_kNavHome);
    setState(() {
      _tppEnabled = enabled;
      _navigationRoute = NavigationRoute.empty;
      // Turn-by-turn reads at street level. A camera left at the district
      // zoom the trip view uses makes the switch look like it did nothing,
      // so the view arrives at a zoom the next turn can be read from.
      if (enabled && _mapZoom < 16) _mapZoom = 16;
    });
    _scheduleDashboardPersist();
    // The line drawn is the same road either way; only the turns are new, so
    // the cached route is dropped and the leg asked for again in whichever
    // shape this view needs.
    _routeKey = null;
    _syncActiveRoute();
    if (!mounted || !_mapReady) return;
    final center = _mapCenter ?? _currentLocation;
    if (enabled) {
      _followNavigationCamera(force: true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _thirdPersonViewActive) {
          _followNavigationCamera(force: true);
        }
      });
    } else if (center != null) {
      _mapController.moveAndRotate(center, _mapZoom, 0);
    }
  }

  /// Turn the map to put the vehicle's heading at the top and place its marker
  /// in the lower-middle foreground of the perspective view.
  ///
  /// [force] is a deliberate re-centre: it takes the camera back from a hand
  /// that moved it, which is exactly what the person tapping the control wants.
  void _followNavigationCamera({bool force = false}) {
    if (!mounted || !_thirdPersonViewActive || !_mapReady) return;
    final position = _currentLocation;
    if (position == null) return;
    if (_cameraMovedByHand) {
      if (!force) return;
      _cameraMovedByHand = false;
    }
    // A heading of zero from a browser or a server-held fix means "unknown",
    // not "due north": the course the fixes traced is the way the vehicle is
    // really going until the device itself has something to say.
    final deviceHeading = _latestPosition?.heading ?? 0;
    final heading = deviceHeading > 0 && deviceHeading <= 360
        ? deviceHeading
        : _courseHeading ?? 0;
    final rotation = _headingUpRotation(heading);
    final center = _navigationCameraCenter(position, _mapZoom, rotation);
    setState(() => _mapCenter = center);
    _mapController.moveAndRotate(center, _mapZoom, rotation);
  }

  Matrix4 _navigationPerspectiveMatrix() => Matrix4.identity()
    ..setEntry(3, 2, 0.0010)
    ..rotateX(-0.085)
    ..scaleByDouble(1.12, 1.12, 1.0, 1.0);

  Matrix4 _navigationPerspectiveMatrixForSize(Size size) {
    final perspective = Matrix4.identity()
      ..translateByDouble(size.width / 2, size.height, 0, 1)
      ..multiply(_navigationPerspectiveMatrix())
      ..translateByDouble(-size.width / 2, -size.height, 0, 1);
    return perspective;
  }

  Offset _navigationPerspectiveViewportToMap(Offset viewportPoint, Size size) {
    final renderObject = _navigationPerspectiveTransformKey.currentContext
        ?.findRenderObject();
    if (renderObject is RenderTransform && renderObject.parent is RenderBox) {
      final viewport = renderObject.parent! as RenderBox;
      return renderObject.globalToLocal(viewport.localToGlobal(viewportPoint));
    }
    final inverse = _navigationPerspectiveMatrixForSize(size)..invert();
    return MatrixUtils.transformPoint(inverse, viewportPoint);
  }

  LatLng _navigationCameraCenter(
    LatLng position,
    double zoom,
    double rotation,
  ) {
    final camera = _mapController.camera;
    final size = camera.nonRotatedSize;
    final transformTarget = Offset(size.width / 2, size.height * 0.75 - 29);
    final preTransformTarget = _navigationPerspectiveViewportToMap(
      transformTarget,
      size,
    );
    final targetFromCenter = preTransformTarget - size.center(Offset.zero);
    final radians = -rotation * pi / 180;
    final inverseRotated = Offset(
      targetFromCenter.dx * cos(radians) - targetFromCenter.dy * sin(radians),
      targetFromCenter.dx * sin(radians) + targetFromCenter.dy * cos(radians),
    );
    final positionPoint = camera.projectAtZoom(position, zoom);
    final centerPoint = positionPoint - inverseRotated;
    return camera.unprojectAtZoom(centerPoint, zoom);
  }

  /// Great-circle length of a routed polyline. The routing service returns the
  /// road as enough waypoints that summing its segments is the street distance,
  /// which is what the ETA needs — the straight line between the two ends is
  /// not, on a map crossed by rivers and one-ways.
  double _polylineMeters(List<LatLng> points) {
    var total = 0.0;
    for (var i = 1; i < points.length; i++) {
      total += Geolocator.distanceBetween(
        points[i - 1].latitude,
        points[i - 1].longitude,
        points[i].latitude,
        points[i].longitude,
      );
    }
    return total;
  }

  /// The drop-off leg is not the line the Rider is driving, so it is measured
  /// once per ride and kept until either end moves.
  void _syncDropoffLeg(Map<String, dynamic> ride) {
    final from = _ridePickupPoint ?? _pickup ?? _currentLocation;
    final to = _rideDestinationPoint ?? _destination;
    if (from == null || to == null) {
      _dropoffKey = null;
      if (_dropoffMeters != null || _dropoffPoints != null) {
        setState(() {
          _dropoffMeters = null;
          _dropoffPoints = null;
        });
      }
      return;
    }
    final key =
        '${ride['id']}-'
        '${from.latitude.toStringAsFixed(3)},${from.longitude.toStringAsFixed(3)}-'
        '${to.latitude.toStringAsFixed(3)},${to.longitude.toStringAsFixed(3)}';
    if (key == _dropoffKey) return;
    _dropoffKey = key;
    unawaited(() async {
      // A road is never shorter than the line between its ends, and the ratio
      // is what the fallback uses when the routing call cannot answer: it keeps
      // the ETA honest instead of dropping it for one failed request.
      final straight = Geolocator.distanceBetween(
        from.latitude,
        from.longitude,
        to.latitude,
        to.longitude,
      );
      var metres = straight * _kRoadFactor;
      var planned = <LatLng>[from, to];
      try {
        final coordinates = await widget.api.drivingRoute(
          fromLatitude: from.latitude,
          fromLongitude: from.longitude,
          toLatitude: to.latitude,
          toLongitude: to.longitude,
        );
        final points = coordinates
            .map((coordinate) => LatLng(coordinate[0], coordinate[1]))
            .toList(growable: false);
        if (points.length >= 2) {
          metres = _polylineMeters(points);
          planned = points;
        }
      } on ApiException {
        // The estimate stays; the trip itself is unaffected.
      } on TimeoutException {
        // The estimate stays; the next refresh repeats the attempt.
      }
      if (!mounted || _dropoffKey != key) return;
      setState(() {
        _dropoffMeters = metres;
        _dropoffPoints = planned;
      });
    }());
  }

  /// How fast the vehicle is really going, or a city figure while it is parked.
  ///
  /// A Rider divides their own GPS speed. The Commuter never sees it — the
  /// backend only posts positions — so their estimate comes from how far the
  /// pin actually travelled between two 10-second polls, which also cancels the
  /// jitter of a single fix.
  double get _rideSpeedMetersPerSecond {
    final tracked = _rideSpeedMetersPerSecondValue;
    if (tracked != null && tracked > 1) return tracked;
    final details = _activeRideDetails ?? const <String, dynamic>{};
    final vehicle = _role == 'CLB'
        ? details['vehicle_type']
        : _riderVehicleType;
    return _nominalRideMetersPerSecond(vehicle is String ? vehicle : null);
  }

  /// Feeds one position into the speed estimate. [gpsSpeed] is only available
  /// for the vehicle's own owner; everyone else is measured from movement.
  void _noteRiderMovement(LatLng point, {double? gpsSpeed}) {
    final now = DateTime.now();
    if (gpsSpeed != null && gpsSpeed > 1) {
      _rideSpeedMetersPerSecondValue = gpsSpeed;
    }
    final anchor = _speedAnchor;
    if (anchor == null) {
      _speedAnchor = (point: point, at: now);
      return;
    }
    final seconds = now.difference(anchor.at).inSeconds;
    // A window, not consecutive fixes: two samples a second apart measure GPS
    // noise, and a parked vehicle should keep the speed it last had rather than
    // reset to zero every time it waits at a light.
    if (seconds < 15) return;
    final metres = Geolocator.distanceBetween(
      anchor.point.latitude,
      anchor.point.longitude,
      point.latitude,
      point.longitude,
    );
    _speedAnchor = (point: point, at: now);
    if (metres < 30 || metres / seconds > 28) return;
    final observed = metres / seconds;
    _rideSpeedMetersPerSecondValue = _rideSpeedMetersPerSecondValue == null
        ? observed
        : _rideSpeedMetersPerSecondValue! * 0.55 + observed * 0.45;
  }

  /// Minutes the Rider still needs for a leg of the trip.
  double _legMinutes(double metres) => metres / _rideSpeedMetersPerSecond / 60;

  /// [text] with the time left on the leg the Rider is driving appended, so the
  /// pill above the map answers "how long" without opening the sheet.
  String _withEta(String text) {
    final metres = _routeMeters;
    if (metres == null) return text;
    return '$text · ${_etaText(_legMinutes(metres))}';
  }

  /// The two ETAs on the ride card: what the Rider still needs to reach the
  /// pickup, and how long the drop-off leg takes. Both come from the live line
  /// divided by the speed the vehicle is actually making, so they move with the
  /// traffic instead of sitting on a fixed estimate. The drop-off figure is a
  /// forecast until the trip begins — it assumes the same speed and no waiting.
  List<Widget> _rideEtaTiles(String status, {bool commuter = false}) {
    final onTrip = status == 'In Progress';
    final pickup = onTrip ? null : _routeMeters;
    final dropoff = onTrip ? _routeMeters : _dropoffMeters;
    if (pickup == null && dropoff == null) {
      return const [];
    }
    return [
      const SizedBox(height: 10),
      Row(
        children: [
          if (pickup != null) ...[
            Expanded(
              child: _etaTile(
                icon: Icons.near_me,
                caption: 'Pickup',
                minutes: _legMinutes(pickup),
                forecast: false,
              ),
            ),
            const SizedBox(width: 8),
          ],
          if (dropoff != null)
            Expanded(
              child: _etaTile(
                icon: Icons.flag_outlined,
                caption: onTrip ? 'Arrival' : 'Drop-off',
                minutes: _legMinutes(dropoff),
                forecast: !onTrip,
              ),
            ),
        ],
      ),
    ];
  }

  Widget _etaTile({
    required IconData icon,
    required String caption,
    required double minutes,
    required bool forecast,
    bool unavailable = false,
  }) => _NeuSurface(
    // Pressed in, like the status chip: these are read-outs, not buttons.
    radius: 14,
    depth: 3,
    pressed: true,
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    child: Row(
      children: [
        Icon(icon, size: 16, color: _accentOf(context)),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                caption,
                style: TextStyle(
                  color: _mutedOf(context),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                unavailable
                    ? 'Updating'
                    : forecast
                    ? 'about ${_etaText(minutes)}'
                    : _etaText(minutes),
                style: TextStyle(
                  color: _inkOf(context),
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  /// The whole trip on the map, not only the leg the vehicle is driving: the
  /// planned drop-off run is laid underneath the live line, so from the moment
  /// the Rider accepts, the approach to the Commuter and the run to their
  /// drop-off are both readable.
  List<Polyline> get _activeRoutePolylines => [
    ..._plannedRoutePolylines,
    ..._liveRoutePolylines,
  ];

  /// The leg still ahead of the vehicle. While the trip is In Progress the live
  /// line already is this one, so it is drawn only on the way to the pickup.
  List<Polyline> get _plannedRoutePolylines {
    if (_activeRides.isEmpty) return const [];
    if (_activeRides.first['status'] == 'In Progress') return const [];
    final points = _dropoffPoints;
    if (points == null || points.length < 2) return const [];
    return [
      if (shouldDrawCommuterRouteUnderlay(
        dark: Theme.of(context).brightness == Brightness.dark,
        commuter: _role == 'CLB',
      ))
        Polyline(
          points: points,
          strokeWidth: 6,
          color: _loOf(context).withValues(alpha: 0.5),
        ),
      if (_role == 'CLB')
        commuterRoutePolyline(context, points, alpha: 0.68, borderAlpha: 0.5)
      else
        Polyline(
          points: points,
          strokeWidth: _thirdPersonViewActive ? 9 : 4,
          color: _thirdPersonViewActive
              ? const Color(0xFF9B27FF).withValues(alpha: 0.96)
              : _routeLineColor(context).withValues(alpha: 0.68),
          borderStrokeWidth: _thirdPersonViewActive ? 3 : 2,
          borderColor: _thirdPersonViewActive
              ? Colors.white.withValues(alpha: 0.92)
              : _mapPillOf(context).withValues(alpha: 1),
        ),
    ];
  }

  List<Polyline> get _liveRoutePolylines {
    final points = _routePoints;
    if (points == null || points.length < 2) return const [];
    final status = _activeRides.isEmpty
        ? ''
        : (_activeRides.first['status'] as String? ?? '');
    final onTrip = status == 'In Progress';
    // Google draws a route as three strokes, not one: a cast shadow, a casing
    // and the coloured line on top. The painter adds the border width to the
    // stroke, so half of the casing shows on each side of the line. The casing
    // goes opaque because a translucent one lets the tiles bleed through it.
    return [
      if (shouldDrawCommuterRouteUnderlay(
        dark: Theme.of(context).brightness == Brightness.dark,
        commuter: _role == 'CLB',
      ))
        Polyline(points: points, strokeWidth: 6, color: _loOf(context)),
      if (_role == 'CLB')
        commuterRoutePolyline(context, points, alpha: onTrip ? 1 : 0.72)
      else
        Polyline(
          points: points,
          strokeWidth: _thirdPersonViewActive ? 9 : 4,
          color: _thirdPersonViewActive
              ? const Color(0xFF9B27FF).withValues(alpha: onTrip ? 1 : 0.72)
              : _routeLineColor(context).withValues(alpha: onTrip ? 1 : 0.72),
          borderStrokeWidth: _thirdPersonViewActive ? 3 : 2,
          borderColor: _thirdPersonViewActive
              ? Colors.white.withValues(alpha: 0.92)
              : _mapPillOf(context).withValues(alpha: 1),
        ),
    ];
  }

  Future<void> _onStreamPosition(
    Position position, {
    bool force = false,
  }) async {
    final now = DateTime.now();
    // Record it even when the interval below skips this send: the next poll
    // should reuse this reading rather than ask the browser for another one.
    _latestPosition = position;
    _followNavigationCamera();
    if (_activeRides.isNotEmpty && _role != 'CLB') {
      final fix = _coordinatePoint(position.latitude, position.longitude);
      if (fix != null) _noteRiderMovement(fix, gpsSpeed: position.speed);
    }
    final interval = _activeRides.isNotEmpty
        ? const Duration(seconds: 10)
        : const Duration(seconds: 15);
    // The throttle keeps the background watch off the server. It must not
    // swallow a locate the person asked for: dropping the send here would also
    // drop the map move that follows it, and the button would appear dead.
    if (!force &&
        !_pinForced &&
        _lastLocationUpdate != null &&
        now.difference(_lastLocationUpdate!) < interval) {
      return;
    }
    try {
      await _sendPosition(position, force: force);
      _lastLocationUpdate = now;
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on TimeoutException {
      if (mounted) setState(() => _error = 'Location update timed out.');
    } on _InvalidPositionException catch (error) {
      _showInvalidPositionError(error);
    }
  }

  Future<void> _acceptRequest(Map<String, dynamic> request) async {
    final scheduledPickup = _parseUtcTimestamp(request['scheduled_pickup_at']);
    if (scheduledPickup != null) {
      final conflict = _rides.any((ride) {
        if (normalizeRideStatus(ride['status']) == 'Completed' ||
            normalizeRideStatus(ride['status']) == 'Cancelled') {
          return false;
        }
        final existingPickup = _parseUtcTimestamp(
          ride['scheduled_pickup_at'] ??
              (ride['active_ride_details'] is Map
                  ? (ride['active_ride_details'] as Map)['scheduled_pickup_at']
                  : null),
        );
        return existingPickup != null &&
            existingPickup.isAtSameMomentAs(scheduledPickup);
      });
      if (conflict) {
        if (mounted) {
          setState(
            () => _error = "Rider isn't available on that time and Date please adjust your schedule",
          );
        }
        return;
      }
    }

    // Accepting ends the ring straight away, rather than waiting for the
    // refresh below to notice the trip is live.
    unawaited(_silenceRingtone());
    await _perform(() async {
      await widget.api.acceptRideRequest(_intValue(request['id']));
      final scheduledPickup = _parseUtcTimestamp(
        request['scheduled_pickup_at'],
      );
      final futureScheduledRide =
          request['status'] == 'Scheduled' &&
          scheduledPickup != null &&
          scheduledPickup.isAfter(DateTime.now().toUtc());
      if (futureScheduledRide) {
        final commuterName =
            [request['commuter_first_name'], request['commuter_last_name']]
                .whereType<String>()
                .where((name) => name.trim().isNotEmpty)
                .join(' ')
                .trim();
        final pickupLabel = request['pickup_label'] is String
            ? (request['pickup_label'] as String).trim()
            : 'Pickup location';
        final destinationLabel = request['destination_label'] is String
            ? (request['destination_label'] as String).trim()
            : 'Selected destination';
        if (mounted) {
          await showDialog<void>(
            context: context,
            barrierDismissible: false,
            barrierColor: Colors.black.withValues(alpha: 0.58),
            builder: (_) => _ScheduledRideConfirmationDialog(
              riderName: commuterName.isEmpty ? 'Passenger' : commuterName,
              pickupLabel: pickupLabel,
              destinationLabel: destinationLabel,
              pickupTime: scheduledPickup!,
              confirmedForRider: true,
            ),
          );
        }
        _selectTab(_kNavOverview);
      } else {
        _openMapStage();
        unawaited(_publishAcceptedRideLocation());
      }
      await _refresh();
    }, loadingMessage: 'Accepting ride request');
  }

  Future<void> _publishAcceptedRideLocation() async {
    final latest = _latestPosition;
    if (latest != null &&
        DateTime.now().difference(latest.timestamp) <= _kMaxFixAge) {
      await _onStreamPosition(latest, force: true);
      return;
    }
    await _pollRiderLocation(force: true);
  }

  Future<void> _rejectRequest(Map<String, dynamic> request) async {
    await _perform(() async {
      await widget.api.rejectRideRequest(_intValue(request['id']));
      final id = _intValue(request['id']);
      setState(
        () => _nearbyRequests = _nearbyRequests
            .where((item) => _intValue(item['id']) != id)
            .toList(),
      );
      // A second request the Rider has not been shown yet is still worth
      // ringing for; this was the only way to hear about it from the list.
      unawaited(_syncRingtone());
    }, loadingMessage: 'Declining ride request');
  }

  Future<void> _updateRideStatus(
    Map<String, dynamic> ride,
    String status,
  ) async {
    await _perform(() async {
      final rideId = _intValue(ride['id']);
      await widget.api.updateRideStatus(rideId, status);
      if (status == 'Arriving') {
        setState(() {
          _arrivalNoticeSentRideIds.add(rideId);
          _setRideStatusLocally(rideId, status);
        });
      } else if (status == 'In Progress') {
        setState(() => _setRideStatusLocally(rideId, status));
      } else if (status == 'Completed') {
        // The server has the trip closed; the refresh behind this tap is a
        // chain of four round trips, and until it lands the dashboard still
        // shows the ride as live. That gap is what made the popup feel slow
        // and let a second tap on "Ride complete" bounce back as an invalid
        // transition. Settle the trip here so the card and the popup both move
        // on the moment the POST succeeds.
        setState(() => _settleRideAsCompleted(rideId));
        _onRideClosed(rideId, silenceInbox: true);
      } else if (status == 'Cancelled') {
        final wasScheduledRide =
            normalizeRideStatus(ride['status']) == 'Scheduled';
        // Same reasoning as the completion above, and the same one popup for
        // both sides: this tab is the one that pressed Cancel, so it learns the
        // way the other tab will — by finding the trip closed. That includes
        // the map: a cancelled ride's drop-off is a place nobody is going.
        setState(() => _settleRideAsCancelled(rideId));
        // The inbox row is what makes a cancellation still true an hour later,
        // so pull the badge past the cache instead of letting a minute-old list
        // hide the message the other person just received.
        _notificationsFetchedAt = null;
        _onRideClosed(
          rideId,
          silenceInbox: false,
          returnToOverview: wasScheduledRide,
        );
      }
      await _refresh();
    }, loadingMessage: 'Updating ride status');
  }

  /// Rewrite one ride as finished without waiting for the server's copy.
  void _settleRideAsCompleted(int rideId) {
    final settledAt = DateTime.now().toUtc().toIso8601String();
    _rides = <Map<String, dynamic>>[
      for (final ride in _rides)
        if (_intValue(ride['id']) == rideId)
          <String, dynamic>{
            ...ride,
            'status': 'Completed',
            'completed_at': settledAt,
          }
        else
          ride,
    ];
    _activeRideDetails = null;
    _unreadMessageCount = 0;
  }

  /// Rewrite one ride as cancelled without waiting for the server's copy. This
  /// tab is the one that pressed Cancel, so `cancelled_by` is its own user —
  /// which is what lets the popup say "You cancelled this ride" instead of
  /// blaming the person on the other end.
  void _settleRideAsCancelled(int rideId) {
    final settledAt = DateTime.now().toUtc().toIso8601String();
    _rides = <Map<String, dynamic>>[
      for (final ride in _rides)
        if (_intValue(ride['id']) == rideId)
          <String, dynamic>{
            ...ride,
            'status': 'Cancelled',
            'cancelled_at': settledAt,
            'cancelled_by': _intValue(widget.user['id']),
          }
        else
          ride,
    ];
    _activeRideDetails = null;
    _unreadMessageCount = 0;
  }

  Future<void> _requestRide() async {
    final now = DateTime.now().toUtc();
    final scheduledPickup = _commuterScheduleModeSelected
        ? _scheduledPickupAt
        : null;
    final isScheduledRequest = scheduledPickup != null;
    if (scheduledPickup != null) {
      final utc = scheduledPickup.toUtc();
      if (utc.isBefore(now.add(const Duration(minutes: 2)))) {
        setState(
          () => _error =
              'Scheduled pickup must be at least 2 minutes in the future.',
        );
        return;
      }
      if (utc.isAfter(now.add(const Duration(days: 30)))) {
        setState(
          () => _error =
              'Scheduled pickup cannot be more than 30 days in the future.',
        );
        return;
      }
    }
    final activeRequests = _rideRequests.where(
      (request) =>
          (request['status'] == 'Requested' &&
              _requestExpiryAt(request).isAfter(now)) ||
          request['status'] == 'Scheduled',
    );
    final hasScheduledRequest = activeRequests.any(
      (request) => request['status'] == 'Scheduled',
    );
    final hasRequestToSelectedRider =
        _selectedRiderId != null &&
        activeRequests.any(
          (request) =>
              request['status'] == 'Requested' &&
              _intValue(request['selected_rider_user_id']) == _selectedRiderId,
        );
    if (hasScheduledRequest || hasRequestToSelectedRider) {
      setState(() => _error = 'Request already sent.');
      return;
    }

    var pickup = _commuterBookingPickup;
    if (pickup == null) {
      // The button lights up on destination + Rider alone, so a tap can land
      // before this tab has a fix — most often right after a reload, when the
      // chosen Rider and destination come back from saved state but the live
      // position has not. Take one now instead of silently refusing, which is
      // what made an enabled "Request ride" never reach the server.
      try {
        await _captureLocation();
      } on _InvalidPositionException catch (error) {
        _showInvalidPositionError(error);
      } on Object catch (error) {
        _showLocationError('No fresh position from this device ($error).');
      }
      pickup = _commuterBookingPickup ?? _lastSharedPickup();
    }
    if (pickup == null) {
      setState(
        () => _error =
            'Still finding your location. Tap the locate button to try again — '
            'a request needs a pickup point.',
      );
      return;
    }
    final destination = _destination;
    if (destination == null) {
      _openBookingPanel();
      setState(() => _error = 'Search and choose your destination first.');
      _destinationFocusNode.requestFocus();
      return;
    }
    final selectedRiderId = _selectedRiderId;
    if (selectedRiderId == null) {
      setState(() => _error = 'Choose a Rider to send your request to.');
      return;
    }
    if (!_isRiderApplicableForRideType(_selectedRider)) {
      _handleUnavailableRider(
        const ApiException(_kGroupRideNotApplicableMessage, statusCode: 409),
      );
      return;
    }
    final resolvedPickup = pickup;
    final riderName = _selectedRider?['name'];
    final fallbackRiderName = _selectedRider?['first_name'];
    final requestRiderName = riderName is String && riderName.trim().isNotEmpty
        ? riderName.trim()
        : fallbackRiderName is String && fallbackRiderName.trim().isNotEmpty
        ? fallbackRiderName.trim()
        : 'Rider';
    await _perform(
      () async {
        final pickupLabel = await widget.api.reverseGeocode(
          latitude: resolvedPickup.latitude,
          longitude: resolvedPickup.longitude,
        );
        if (pickupLabel == null) {
          throw const ApiException(
            'Could not identify the pickup place. Check your connection and try again.',
          );
        }

        Future<void> sendRequest(String key) async {
          await widget.api.requestRide(
            pickupLatitude: resolvedPickup.latitude,
            pickupLongitude: resolvedPickup.longitude,
            destinationLatitude: destination.latitude,
            destinationLongitude: destination.longitude,
            selectedRiderUserId: selectedRiderId,
            idempotencyKey: key,
            pickupLabel: pickupLabel,
            destinationLabel: _destinationLabel,
            scheduledPickupAt: scheduledPickup,
            rideType: _commuterGroupRideSelected ? 'group' : 'single',
          );
        }

        ApiException? requestError;
        for (var attempt = 0; attempt < 3; attempt++) {
          try {
            await sendRequest(_newRideRequestIdempotencyKey());
            requestError = null;
            break;
          } on ApiException catch (error) {
            if (attempt < 2 && _isIdempotencyConflict(error)) continue;
            requestError = error;
          }
        }
        if (requestError case final error?) {
          if (error.statusCode == 409 &&
              error.message == 'Request already sent.') {
            throw error;
          }
          if ((error.statusCode == 409 || error.statusCode == 404) &&
              !_isIdempotencyConflict(error)) {
            _handleUnavailableRider(error);
            return;
          }
          throw error;
        }
        if (!mounted) return;
        setState(() {
          _scheduledPickupAt = null;
          _commuterScheduleModeSelected = false;
          _selectedRiderId = null;
          _selectedRiderSnapshot = null;
          _choosingRider = false;
          _riderSelectionSheetOpen = false;
        });
        _expandBookingSheet();
        await _persistDashboardState();
        await _refresh();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isScheduledRequest
                    ? 'Ride scheduled with $requestRiderName.'
                    : requestRiderName != 'Rider'
                    ? 'Request sent to $requestRiderName.'
                    : 'Ride request sent.',
              ),
            ),
          );
        }
      },
      loadingMessage: isScheduledRequest
          ? 'Scheduling ride with $requestRiderName'
          : 'Sending your request to $requestRiderName',
    );
  }

  String _newRideRequestIdempotencyKey() {
    String key;
    do {
      final nonce = List.generate(
        4,
        (_) => _bookingRandom.nextInt(1 << 30).toRadixString(16),
      ).join();
      key =
          'rr-${widget.user['id']}-'
          '${DateTime.now().microsecondsSinceEpoch}-$nonce-'
          '${++_bookingSequence}';
    } while (!_issuedRideRequestIdempotencyKeys.add(key));
    return key;
  }

  bool _isIdempotencyConflict(ApiException error) =>
      error.statusCode == 409 &&
      error.message.contains('Idempotency key was already used');

  void _handleUnavailableRider(ApiException error) {
    if (!mounted) return;
    setState(() {
      _selectedRiderId = null;
      _selectedRiderSnapshot = null;
      _choosingRider = true;
      _riderSelectionSheetOpen = true;
      _error = error.message;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error.message)),
    );
    unawaited(
      _loadNearbyRiders().then((_) {
        if (mounted) {
          _loadNearbyRiderRatings();
          _showRidersOnMap();
        }
      }),
    );
  }

  Future<void> _cancelRequest(Map<String, dynamic> request) async {
    await _perform(() async {
      await widget.api.cancelRideRequest(_intValue(request['id']));
      await _refresh();
    }, loadingMessage: 'Cancelling ride request');
  }

  Future<void> _addVehicle() async {
    final details = await showDialog<List<String>>(
      context: context,
      builder: (dialogContext) => _AddVehicleDialog(
        onPickPhoto: () => _pickImageBytes(dialogContext),
        loadVehicleTypes: widget.api.listVehicleTypes,
      ),
    );
    if (details == null || !mounted) return;
    await _perform(() async {
      await widget.api.createVehicle(
        vehicleType: details[4],
        make: details[0],
        model: details[1],
        color: details[2],
        plateNumber: details[3],
        photoBase64: details[5].isEmpty ? null : details[5],
      );
      await _refresh(silent: true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vehicle submitted for AEX approval.')),
        );
      }
    }, loadingMessage: 'Saving vehicle details');
  }

  Future<void> _signOut() async {
    await _locationSubscription?.cancel();
    _riderLocationTimer?.cancel();
    _ridePollTimer?.cancel();
    _noticePollTimer?.cancel();
    _commuterLocationTimer?.cancel();
    _stopCommuterWatch();
    _riderRequestTimer?.cancel();
    _assignedLocationTimer?.cancel();
    try {
      await widget.storage.delete(_dashboardStateKey);
    } on PlatformException {
      if (mounted) {
        setState(() => _error = 'Saved dashboard data could not be cleared.');
      }
      return;
    }
    try {
      await widget.api.logout();
    } on ApiException {
      widget.api.clearSession();
    } on TimeoutException {
      widget.api.clearSession();
    }
    if (mounted) await widget.onSignedOut();
  }

  /// Tabs share this Scaffold instead of being pushed over it, so the bottom
  /// bar stays visible and the selected tab keeps its highlight.
  void _selectTab(int index) {
    if (!mounted) return;
    final targetIndex = _role == 'CLP' && index == _kNavOverview
        ? _kNavHome
        : index;
    final mustCloseCommuterFavorites =
        _role == 'CLB' &&
        targetIndex == _kNavOverview &&
        _commuterFavoritesVisible;
    if (_navIndex == targetIndex && !mustCloseCommuterFavorites) {
      if (targetIndex == _kNavHistory) unawaited(_refresh(silent: true));
      return;
    }
    if (targetIndex != _kNavHome) _destinationFocusNode.unfocus();
    if (targetIndex != _kNavOverview) _overviewDestinationFocusNode.unfocus();
    setState(() {
      _navIndex = targetIndex;
      _visitedTabs.add(targetIndex);
      if (targetIndex != _kNavOverview || mustCloseCommuterFavorites) {
        _commuterFavoritesVisible = false;
      }
    });
    if (targetIndex == _kNavHistory) {
      unawaited(_refresh(silent: true));
    }
    // Opening a thread is what reads it, so the separate counter poll stands
    // down while one is on screen and resumes the moment it is closed.
    _syncUnreadPolling();
  }

  void _closeCommuterFavorites() {
    if (!mounted) return;
    setState(() => _commuterFavoritesVisible = false);
  }

  void _showCommuterFavoritesPage() {
    if (!mounted || _commuterFavoritesVisible) return;
    _selectTab(_kNavOverview);
    setState(() => _commuterFavoritesVisible = true);
    unawaited(_refresh(silent: true));
  }

  void _routeFromCommuterFavorites(Map<String, dynamic> place) {
    _selectTab(_kNavHome);
    _useCommuterSavedPlace(place, showRoutePreview: true);
  }

  void _openNotifications() => _selectTab(_kNavNotifications);

  Widget _messagePage() {
    return ConversationInboxPage(
      api: widget.api,
      currentUserId: _intValue(widget.user['id']),
      active: _navIndex == _kNavMessages,
      activeRidePreviewBuilder: () => _showLiveTripBanner
          ? _commuterLiveTripOverlay(inConversation: true)
          : _activeRides.isEmpty
          ? null
          : _activeRideMapPreview(inConversation: true),
      onUnreadChanged: (count) {
        if (mounted && count != _unreadMessageCount) {
          setState(() => _unreadMessageCount = count);
        }
      },
    );
  }

  Future<void> _openConversationWith(int partnerId, String name) async {
    try {
      final conversation = await widget.api.openConversation(partnerId);
      if (!mounted) return;
      final conversationId = _intValue(conversation['id']);
      if (conversationId <= 0) {
        throw const ApiException('The conversation could not be opened.');
      }
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => RideMessagesPage(
            api: widget.api,
            rideId: null,
            conversationId: conversationId,
            currentUserId: _intValue(widget.user['id']),
            title: 'Chat with $name',
            emptyMessage: 'This conversation is not available.',
            active: true,
            activeRidePreviewBuilder: () => _showLiveTripBanner
                ? _commuterLiveTripOverlay(inConversation: true)
                : _activeRides.isEmpty
                ? null
                : _activeRideMapPreview(inConversation: true),
          ),
        ),
      );
      if (mounted) _syncUnreadPolling(kick: true);
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } on TimeoutException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Opening the conversation timed out.')),
        );
      }
    }
  }

  /// Who the docked conversation is with. The ride details carry the partner's
  /// first name, so until they arrive each side is told whose end they are on
  /// rather than shown a blank header.
  String _mapChatPartnerLabel() {
    // A nullable map indexed inside a conditional does not parse, so the
    // details are read through a guaranteed map first.
    final details = _activeRideDetails ?? const <String, dynamic>{};
    final first = _role == 'CLB'
        ? details['rider_first_name']
        : details['commuter_first_name'];
    final name = first is String ? first.trim() : '';
    if (name.isNotEmpty) return 'Chat with $name';
    return _role == 'CLB' ? 'Chat with your Rider' : 'Chat with your Passenger';
  }

  void _setMapChatPanel(bool open) {
    if (_mapChatOpen == open) return;
    setState(() => _mapChatOpen = open);
    // Minimising the panel puts the counting back on its own poll; opening it
    // hands the thread over, which marks it read as it arrives.
    _syncUnreadPolling();
  }

  /// The ride conversation docked onto the map, for anyone who switched the
  /// preference on in their profile. It exists only while the Home tab is up
  /// with a live ride, so it can never poll the same thread as the Messages tab
  /// and it disappears with the trip it belongs to.
  /// Keyed as one slot, so a stage that inserts or removes other children above
  /// it — the third-person card does — moves this one instead of re-creating it
  /// and losing the thread's scroll position and polling.
  Widget? _mapChatStage(BuildContext context, {required double stageHeight}) {
    if (!widget.mapChat ||
        _navIndex != _kNavHome ||
        _immersiveRiderNavigation) {
      return null;
    }
    final activeRide = _activeRides.isEmpty ? null : _activeRides.first;
    if (activeRide == null) return null;
    final aboveSheet = _sheetEdge(stageHeight);
    if (!_mapChatOpen) {
      return Positioned(
        key: const ValueKey('map-chat-stage'),
        right: 14,
        bottom: aboveSheet,
        child: _MobileRoundButton(
          // The bubble fills in and carries the number, so an unread reply is
          // obvious without looking for a badge that may be off-screen.
          icon: _unreadMessageCount > 0
              ? Icons.chat_bubble
              : Icons.chat_bubble_outline,
          tooltip: _unreadMessageCount > 0
              ? 'Ride chat ($_unreadMessageCount unread)'
              : 'Ride chat',
          badgeCount: _unreadMessageCount,
          onPressed: () => _setMapChatPanel(true),
        ),
      );
    }
    return Positioned(
      key: const ValueKey('map-chat-stage'),
      left: 12,
      right: 12,
      bottom: aboveSheet - 2,
      height: stageHeight * 0.52,
      child: RideMessagesPage(
        api: widget.api,
        rideId: _intValue(activeRide['id']),
        currentUserId: _intValue(widget.user['id']),
        title: _mapChatPartnerLabel(),
        // The thread only docks over a ride that already exists, so the closed
        // copy is for the trip ending while the panel is still open.
        emptyMessage: 'This ride has ended, so its conversation is closed.',
        // Home is the visible tab here, so this copy owns the polling and the
        // tab copy stays quiet.
        active: true,
        embedded: true,
        onCollapse: () => _setMapChatPanel(false),
        onMessagesSeen: () {
          if (mounted) setState(() => _unreadMessageCount = 0);
        },
      ),
    );
  }

  Widget _commuterLiveTripOverlay({bool inConversation = false}) {
    final activeRide = _commuterBannerRide!;
    final rideId = _intValue(activeRide['id']);
    if (_commuterBannerRideId != rideId) {
      _commuterBannerRideId = rideId;
      _commuterBannerMinimized = false;
    }
    return Positioned(
      top: inConversation ? 8 : MediaQuery.of(context).padding.top + 8,
      left: 16,
      right: 16,
      child: Center(
        child: _CommuterLiveTripBanner(
          activeContextKey: '$_navIndex-$_commuterFavoritesVisible',
          minimized: _commuterBannerMinimized,
          onMinimizedChanged: (value) {
            _commuterBannerMinimized = value;
          },
          ride: activeRide,
          details: _activeRideDetails,
          riderLocation: _assignedRiderLocation,
          pickupPoint: _coordinatePoint(
            _activeRideDetails?['pickup_latitude'] ??
                activeRide['pickup_latitude'],
            _activeRideDetails?['pickup_longitude'] ??
                activeRide['pickup_longitude'],
          ),
          destinationPoint: _coordinatePoint(
            _activeRideDetails?['destination_latitude'] ??
                activeRide['destination_latitude'],
            _activeRideDetails?['destination_longitude'] ??
                activeRide['destination_longitude'],
          ),
          routeMeters: _routeMeters,
          vehiclePhotoUrl: _photoUrl(
            _activeRideDetails?['vehicle_photo_path'] ??
                activeRide['vehicle_photo_path'],
          ),
          onTap: () {
            if (inConversation) {
              Navigator.of(context).pop();
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _openMapStage();
              });
            } else {
              _openMapStage();
            }
          },
        ),
      ),
    );
  }

  Widget _activeRideMapPreview({bool inConversation = false}) {
    final activeRide = _activeRides.first;
    final rideId = _intValue(activeRide['id']);
    if (_dismissedActiveRidePreviewId == rideId) return const SizedBox.shrink();
    final status = normalizeRideStatus(activeRide['status']);
    final statusLabel = switch (status) {
      'Scheduled' =>
        'Pickup scheduled for ${_parseUtcTimestamp(activeRide['scheduled_pickup_at']) == null ? 'soon' : _formatScheduledPickup(_parseUtcTimestamp(activeRide['scheduled_pickup_at'])!)}',
      'Accepted' =>
        _role == 'CLB'
            ? _tr(widget.locale, 'rider_on_the_way')
            : 'Heading to pickup',
      'Arriving' =>
        _role == 'CLB'
            ? _tr(widget.locale, 'rider_nearby')
            : 'Waiting at pickup',
      'In Progress' =>
        _role == 'CLB'
            ? _tr(widget.locale, 'trip_in_progress')
            : 'Trip to destination',
      _ => 'Active ride',
    };
    final etaMeters = _routeMeters;
    final statusText =
        status != 'Scheduled' && etaMeters != null && etaMeters > 0
        ? _withEta(statusLabel)
        : statusLabel;
    final pickup = _ridePickupPoint;
    final destination = _rideDestinationPoint;
    final riderLocation = _role == 'CLB'
        ? _assignedRiderLocation ?? pickup
        : _currentLocation ?? _assignedRiderLocation ?? pickup;
    final center = riderLocation ?? destination;
    final markers = <Marker>[
      if (riderLocation case final location?)
        if (status == 'In Progress')
          _navigationVehicleMarker(
            location,
            compact: true,
            dark: Theme.of(context).brightness == Brightness.dark,
            semanticLabel: 'Rider location',
            semanticKey: const ValueKey('active-trip-preview-rider-marker'),
            riderArtworkAsset:
                'assets/with-${_commuterRandomRiderGender(_intValue(activeRide['rider_id'])).toLowerCase()}.png',
          )
        else
          commuterYouMapMarker(
            point: location,
            dark: Theme.of(context).brightness == Brightness.dark,
            semanticLabel: 'Rider location',
            semanticKey: const ValueKey('active-trip-preview-rider-marker'),
          ),
    ];
    final screenWidth = MediaQuery.sizeOf(context).width;
    final previewWidth = min(152.0, screenWidth * 0.4);

    return _ActiveRideMapPreview(
      key: ValueKey('active-ride-preview-$rideId'),
      width: previewWidth,
      top: inConversation ? 8 : MediaQuery.of(context).padding.top + 10,
      status: statusText,
      center: center,
      onClose: () {
        setState(() => _dismissedActiveRidePreviewId = rideId);
      },
      onTap: () {
        if (inConversation) {
          Navigator.of(context).pop();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _openMapStage();
          });
        } else {
          _openMapStage();
        }
      },
      mapBuilder: (controller, key, onMapReady) => _buildMap(
        key: key,
        controller: controller,
        centerOverride: center,
        zoomOverride: 13,
        miniature: true,
        onMapReady: onMapReady,
        markers: markers,
        polylines: _activeRoutePolylines,
        onTap: null,
        height: 152,
        flush: true,
      ),
    );
  }

  Widget _tabPage(int index) => switch (index) {
    _kNavHistory =>
      _role == 'CLB'
          ? buildCommuterRideHistoryPage(_rides)
          : buildRiderRideHistoryPage(_rides),
    _kNavNotifications => _NotificationsPage(
      messages: _notifications,
      onMarkAllRead: _markNotificationsRead,
    ),
    _kNavMessages => _messagePage(),
    _kNavProfile =>
      _role == 'CLB' ? buildCommuterProfilePage() : buildRiderProfilePage(),
    _kNavLoad => buildRiderLoadPage(),
    _kNavOverview => _overviewPage(),
    _ => _dashboardPage(),
  };

  Widget _overviewPage() => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: _role == 'CLP'
        ? buildRiderOverview()
        : _commuterFavoritesVisible
        ? CommuterFavoritesPage(
            savedPlaces: _commuterSavedPlaces,
            homeDistanceMeters: _commuterHomeDistanceMeters,
            completedRides: _rides,
            onBackToHome: _closeCommuterFavorites,
            onRoute: _routeFromCommuterFavorites,
            onRemove: _removeCommuterSavedPlace,
          )
        : buildCommuterOverview(),
  );

  Widget _dashboardPage() => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: _role == 'CLP'
        ? buildRiderDashboardContent()
        : KeyedSubtree(
            key: const ValueKey('commuter-map-page'),
            child: buildCommuterDashboardContent(),
          ),
  );

  Future<void> _markNotificationsRead() async {
    if (!_notifications.any((message) => message['read_at'] == null)) return;
    try {
      await widget.api.markNotificationsRead();
    } on ApiException {
      return;
    } on TimeoutException {
      return;
    }
    if (!mounted) return;
    _notificationsFetchedAt = null;
    setState(() {
      _notifications = [
        for (final message in _notifications)
          {...message, 'read_at': message['read_at'] ?? 'read'},
      ];
    });
  }

  void _openBookingPanel() {
    if (_role == 'CLB' && _activeRides.isNotEmpty) return;
    if (_bookingPanelOpen) return;
    final splitLayout =
        _role == 'CLB' &&
        _commuterFullMapView &&
        !_commuterMapExpanded &&
        _destination != null &&
        _activeRides.isEmpty;
    final sheetSize = _role == 'CLB'
        ? splitLayout
              ? _kCommuterSplitSheet
              : _kSheetFull
        : _kSheetHalf;
    setState(() {
      _bookingPanelOpen = true;
      _sheetAtFull = _role == 'CLB' && !splitLayout;
    });
    _animateSheetTo(sheetSize);
  }

  void _openFullCommuterBooking() {
    if (!mounted) return;
    if (_role == 'CLB' && _activeRides.isNotEmpty) return;
    setState(() {
      _bookingPanelOpen = true;
      _sheetAtFull = true;
      if (_role == 'CLB' && _destination == null) {
        _commuterFullMapView = false;
        _commuterMapExpanded = false;
      }
    });
    if (_sheetController.isAttached) {
      _sheetController.jumpTo(_kSheetFull);
    } else {
      _animateSheetTo(_kSheetFull);
    }
    if (_role == 'CLB' && _destination == null) {
      _centerCommuterCurrentLocation(animate: _mapReady);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _destination != null) return;
        if (_mapReady) {
          _centerCommuterCurrentLocation(animate: true);
        }
      });
    }
  }

  /// The map, opened from the overview. The tab is shown first so the sheet is
  /// in the tree, then brought to full height for Commuters or half height for
  /// Riders. The open flag alone is not enough: a sign-in
  /// sets it from the refresh while the map tab is still unbuilt, so a sheet
  /// that has never been laid down has nothing to animate yet.
  void _openMapStage() {
    _selectTab(_kNavHome);
    if (_role == 'CLB' && _destination == null && _activeRides.isEmpty) {
      _centerCommuterCurrentLocation(animate: _mapReady);
    }
    if (_role == 'CLB' && _activeRides.isNotEmpty) {
      // An active Commuter trip is a navigation state, not a booking state.
      // Its fixed progress panel is part of the map stage, not the booking
      // sheet, so no draggable-sheet animation is needed.
      setState(() {
        _commuterFullMapView = false;
        _commuterMapExpanded = false;
        _choosingRider = false;
        _riderSelectionSheetOpen = false;
        _bookingPanelOpen = true;
        _sheetAtFull = false;
      });
      return;
    }
    if (_bookingPanelOpen) {
      final splitLayout =
          _role == 'CLB' &&
          _commuterFullMapView &&
          !_commuterMapExpanded &&
          _destination != null &&
          _activeRides.isEmpty;
      final sheetSize = _role == 'CLB'
          ? splitLayout
                ? _kCommuterSplitSheet
                : _kSheetFull
          : _kSheetHalf;
      setState(() => _sheetAtFull = _role == 'CLB' && !splitLayout);
      _animateSheetTo(sheetSize);
    } else {
      _openBookingPanel();
    }
  }

  /// Alerts the bell is counting. Opening the inbox marks every row read, so
  /// the badge clears the moment the list is looked at.
  int get _unreadNotificationCount =>
      _notifications.where((message) => message['read_at'] == null).length;

  double get _pointsValue => double.tryParse(_pointsBalance) ?? 0;

  void _closeBookingPanel() {
    if (!_bookingPanelOpen) return;
    setState(() {
      _bookingPanelOpen = false;
      _sheetAtFull = false;
    });
    if (_role == 'CLB' &&
        _activeRides.isNotEmpty &&
        _sheetController.isAttached) {
      _sheetController.jumpTo(_kSheetHidden);
    } else {
      _animateSheetTo(_kSheetHidden);
    }
  }

  /// The band the bottom of a map stage keeps clear for the panel: its resting
  /// edge once opened, and only the grabber while it is put away.
  double _sheetEdge(double stageHeight) =>
      _bookingPanelOpen ? stageHeight * _kSheetPeek + 14 : _kSheetGrabberInset;

  /// The booking sheet is closed whenever the tracked ride changes. The Rider
  /// trip-action sheet is independent and remains available for the live ride.
  void _syncBookingPanel() {
    final rideId = _activeRides.isEmpty
        ? null
        : _intValue(_activeRides.first['id']);
    if (rideId == _sheetSyncedRideId) return;
    _sheetSyncedRideId = rideId;
    // The booking form used to unfold when a trip ended, which put a panel back
    // over a map the person had just finished using. The trip is over, so the
    // screen goes back to the map and the grabber is enough.
    _closeBookingPanel();
  }

  /// Keeps the toggle honest when the sheet is dragged instead of tapped.
  ///
  /// Ignored while this side is moving the sheet: an animation to half height
  /// passes through every extent under it, and reading those as drags would
  /// flash the grabber back on screen mid-open.
  void _syncBookingPanelFromDrag(double extent) {
    if (_sheetAnimating) return;
    final open = extent > _kSheetPeek / 2;
    final full = extent >= _kSheetFull - 0.01;
    if (open != _bookingPanelOpen || full != _sheetAtFull) {
      setState(() {
        _bookingPanelOpen = open;
        _sheetAtFull = full;
      });
    }
  }

  void _animateSheetTo(double size) {
    if (!_sheetController.isAttached) {
      // The sheet may not be mounted yet (locating stage); retry once it is.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _sheetController.isAttached) _driveSheetTo(size);
      });
      return;
    }
    _driveSheetTo(size);
  }

  void _driveSheetTo(double size) {
    _sheetAnimating = true;
    unawaited(
      _sheetController
          .animateTo(
            size,
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
          )
          .whenComplete(() => _sheetAnimating = false),
    );
  }

  @override
  Widget build(BuildContext context) {
    final supported = _role == 'CLP' || _role == 'CLB';
    if (!supported) {
      return Scaffold(
        appBar: AppBar(title: const Text('IBS-RIDES')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'This application is for CLP Riders and CLB Passengers. '
              'Use the web administration portal for your account role.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    final hideBottomNav =
        _navIndex == _kNavHome &&
        _bottomNavHidden &&
        !_choosingRider &&
        !_immersiveRiderNavigation;
    return Stack(
      fit: StackFit.expand,
      children: [
        Scaffold(
          key: _scaffoldKey,
          drawer: _sideDestinations(),
          body: IndexedStack(
            index: _navIndex,
            children: [
              // Untouched tabs stay unbuilt until first opened, then keep their
              // state (and their map tiles) for the rest of the session.
              for (var index = 0; index < _kNavTabCount; index++)
                _visitedTabs.contains(index)
                    ? _tabPage(index)
                    : const SizedBox.shrink(),
            ],
          ),
          bottomNavigationBar: _choosingRider || _immersiveRiderNavigation
              ? null
              : KeyedSubtree(
                  key: const ValueKey('commuter-bottom-navigation'),
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onVerticalDragEnd: (details) {
                      final velocity = details.primaryVelocity ?? 0;
                      if (_navIndex == _kNavHome && velocity > 140) {
                        _setBottomNavHidden(true);
                      }
                    },
                    onVerticalDragUpdate: (details) {
                      if (_navIndex == _kNavHome &&
                          !_bottomNavHidden &&
                          details.delta.dy > 8) {
                        _setBottomNavHidden(true);
                      }
                    },
                    child: ClipRect(
                      child: AnimatedAlign(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeInOutCubic,
                        alignment: Alignment.topCenter,
                        heightFactor: hideBottomNav ? 0.0 : 1.0,
                        child: AnimatedSlide(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeInOutCubic,
                          offset: hideBottomNav
                              ? const Offset(0, 1)
                              : Offset.zero,
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 220),
                            opacity: hideBottomNav ? 0.0 : 1.0,
                            child: _interceptMapPointers(
                              _MobileNavBar(
                                role: _role,
                                favoritesVisible:
                                    _role == 'CLB' && _commuterFavoritesVisible,
                                selectedIndex: _navIndex,
                                unreadMessageCount: _unreadMessageCount,
                                onSelect: (index) {
                                  if (_bottomNavHidden) {
                                    _setBottomNavHidden(false);
                                  }
                                  if (index == _kNavFavorites &&
                                      _role == 'CLB') {
                                    _showCommuterFavoritesPage();
                                  } else if (index == _kNavHome &&
                                      _role == 'CLB') {
                                    _openMapStage();
                                  } else {
                                    _selectTab(index);
                                  }
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
        ),
        if (hideBottomNav)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 28 + MediaQuery.paddingOf(context).bottom,
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onVerticalDragUpdate: (details) {
                if (details.delta.dy < -6) {
                  _setBottomNavHidden(false);
                }
              },
              onVerticalDragEnd: (details) {
                final velocity = details.primaryVelocity ?? 0;
                if (velocity < -120) {
                  _setBottomNavHidden(false);
                }
              },
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: max(6.0, MediaQuery.paddingOf(context).bottom + 2),
                  ),
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: _mutedOf(context).withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (_navIndex != _kNavHome &&
            _activeRides.isNotEmpty &&
            !_showLiveTripBanner)
          _activeRideMapPreview(),
        if (_navIndex != _kNavHome && _showLiveTripBanner)
          _commuterLiveTripOverlay(),
        if (_riderAvailabilityBannerOnline case final bannerOnline?)
          _riderAvailabilityBannerOverlay(
            bannerOnline,
            _riderAvailabilityBannerGeneration,
          ),
        if (_loadingOperations.isNotEmpty)
          _LoadingOverlay(
            key: const ValueKey('app-loading-overlay'),
            message: _loadingOperations.values.last,
          ),
      ],
    );
  }

  Widget _riderAvailabilityBannerOverlay(bool online, int generation) =>
      Positioned(
        top: 0,
        left: 16,
        right: 16,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: _interceptMapPointers(
              KeyedSubtree(
                key: ValueKey(generation),
                child: _RiderAvailabilityBanner(
                  key: ValueKey(
                    online
                        ? 'rider-availability-banner-online'
                        : 'rider-availability-banner-offline',
                  ),
                  online: online,
                  onDismissed: () {
                    if (!mounted ||
                        _riderAvailabilityBannerGeneration != generation) {
                      return;
                    }
                    setState(() => _riderAvailabilityBannerOnline = null);
                  },
                ),
              ),
            ),
          ),
        ),
      );

  /// Notifications and Ride History, behind a swipe from the left edge. That
  /// gesture is the stock drawer one and only claims the first twenty pixels of
  /// the screen, so the map keeps every drag that starts anywhere else; the menu
  /// key on the Home screen opens the same panel for anyone who does not know to
  /// swipe. Messages also remains available in the panel.
  Widget _sideDestinations() {
    final unread = _notifications
        .where((message) => message['read_at'] == null)
        .length;
    final initial = _displayName.isEmpty
        ? (_role == 'CLP' ? 'R' : 'C')
        : _displayName.characters.first.toUpperCase();
    return Drawer(
      backgroundColor: _surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(28)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _IoCard(
                radius: 20,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                _accentOf(context),
                                Color.lerp(
                                  _accentOf(context),
                                  Colors.black,
                                  0.18,
                                )!,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(13),
                            boxShadow: [
                              BoxShadow(
                                color: _accentOf(context).withValues(
                                  alpha: 0.28,
                                ),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            initial,
                            style: TextStyle(
                              color: _onAccentOf(context),
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'INBOX',
                                style: TextStyle(
                                  color: _accentOf(context),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _displayName.isEmpty
                                    ? 'IBS-RIDES'
                                    : _displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _inkOf(context),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _displayName.isEmpty
                          ? 'Conversations, alerts and trips.'
                          : 'Conversations, alerts and trips, $_displayName.',
                      style: TextStyle(
                        color: _mutedOf(context),
                        fontSize: 12.5,
                        height: 1.35,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _DrawerKey(
                icon: Icons.chat_bubble_outline,
                label: 'Messages',
                caption: 'Negotiate with nearby Riders and Passengers.',
                badge: _activeRides.isEmpty ? 0 : _unreadMessageCount,
                selected: _navIndex == _kNavMessages,
                onTap: () => _openDrawerTab(_kNavMessages),
              ),
              const SizedBox(height: 10),
              _DrawerKey(
                icon: Icons.notifications_outlined,
                label: 'Notifications',
                caption: unread == 0
                    ? 'Nothing unread right now.'
                    : '$unread unread message${unread == 1 ? '' : 's'}.',
                badge: unread,
                selected: _navIndex == _kNavNotifications,
                onTap: () => _openDrawerTab(_kNavNotifications),
              ),
              const SizedBox(height: 10),
              _DrawerKey(
                icon: Icons.history,
                label: 'Ride History',
                caption: 'Every trip, with the option to rate it.',
                selected: _navIndex == _kNavHistory,
                onTap: () => _openDrawerTab(_kNavHistory),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: _raisedOf(context).withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _hairlineOf(context)),
                ),
                child: Text(
                  'Swipe from the left edge to open this panel again.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _mutedOf(context),
                    fontSize: 11.5,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// A drawer destination: the tab is switched first, then the panel steps
  /// aside so the screen it opened is the one you see.
  void _openDrawerTab(int index) {
    _selectTab(index);
    _scaffoldKey.currentState?.closeDrawer();
  }

  Widget _commuterAvatarControl(
    Map<String, dynamic> commuter, {
    double diameter = 44,
  }) {
    final firstName = commuter['commuter_first_name'] is String
        ? (commuter['commuter_first_name'] as String).trim()
        : '';
    final name = firstName.isEmpty ? 'Passenger' : firstName;
    final photo = _photoUrl(commuter['commuter_photo_path']);
    return Tooltip(
      message: 'View passenger details',
      child: Semantics(
        button: true,
        label: 'View $name’s details',
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => _showCommuterDetails(
              commuter,
              rideStatus: commuter['status'] as String?,
            ),
            child: CircleAvatar(
              radius: diameter / 2,
              backgroundColor: _raisedOf(context),
              foregroundImage: photo == null ? null : NetworkImage(photo),
              onForegroundImageError: photo == null ? null : (_, _) {},
              child: Icon(
                Icons.person_outline_rounded,
                size: diameter * 0.53,
                color: _accentOf(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showCommuterDetails(
    Map<String, dynamic> commuter, {
    String? rideStatus,
  }) async {
    final rawName = commuter['commuter_first_name'] ?? commuter['first_name'];
    final name = rawName is String && rawName.trim().isNotEmpty
        ? rawName.trim()
        : 'Passenger';
    final commuterId = _intValue(
      commuter['commuter_user_id'] ??
          commuter['commuter_id'] ??
          (rideStatus == 'Nearby' ? commuter['id'] : null),
    );
    final requestId = _intValue(commuter['request_id']);
    final rideId = _intValue(commuter['id']);
    final reference = rideStatus == 'Nearby'
        ? 'Nearby Passenger'
        : requestId > 0
        ? 'Request #$requestId'
        : rideId > 0
        ? 'Ride #$rideId'
        : 'Ride details';
    final status = rideStatus?.trim().isNotEmpty == true
        ? rideStatus!.trim()
        : 'Requested';
    final photoUrl = _photoUrl(
      commuter['commuter_photo_path'] ?? commuter['photo_path'],
    );
    final pickup =
        commuter['pickup_label'] is String &&
            (commuter['pickup_label'] as String).trim().isNotEmpty
        ? (commuter['pickup_label'] as String).trim()
        : 'Pickup location unavailable';
    final destination =
        commuter['destination_label'] is String &&
            (commuter['destination_label'] as String).trim().isNotEmpty
        ? (commuter['destination_label'] as String).trim()
        : 'Destination unavailable';
    final membership = _accountTenureLabel(commuter['commuter_created_at']);
    final distance = _formatDistance(commuter['distance_meters']);
    final vehicleParts =
        [
              commuter['vehicle_type'],
              commuter['color'],
              commuter['make'],
              commuter['model'],
            ]
            .whereType<String>()
            .map((part) => part.trim())
            .where((part) => part.isNotEmpty);
    final vehicleSummary = vehicleParts.join(' · ');

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: _surfaceOf(context),
      shape: _kModalSheetShape,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          10,
          20,
          MediaQuery.viewInsetsOf(sheetContext).bottom + 22,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 29,
                    backgroundColor: _raisedOf(sheetContext),
                    foregroundImage: photoUrl == null
                        ? null
                        : NetworkImage(photoUrl),
                    onForegroundImageError: photoUrl == null ? null : (_, _) {},
                    child: Icon(
                      Icons.person_outline_rounded,
                      size: 31,
                      color: _accentOf(sheetContext),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: TextStyle(
                            color: _inkOf(sheetContext),
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          reference,
                          style: TextStyle(
                            color: _mutedOf(sheetContext),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close passenger details',
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    icon: Icon(
                      Icons.close_rounded,
                      color: _mutedOf(sheetContext),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _commuterDetailTile(
                icon: Icons.verified_user_outlined,
                title: 'Account tenure',
                value: membership ?? 'Unavailable',
              ),
              const SizedBox(height: 10),
              _commuterDetailTile(
                icon: Icons.route_outlined,
                title: 'Ride status',
                value: status,
              ),
              if (distance.isNotEmpty) ...[
                const SizedBox(height: 10),
                _commuterDetailTile(
                  icon: Icons.near_me_outlined,
                  title: 'Pickup distance',
                  value: distance,
                ),
              ],
              if (vehicleSummary.isNotEmpty) ...[
                const SizedBox(height: 10),
                _commuterDetailTile(
                  icon: Icons.two_wheeler_outlined,
                  title: 'Vehicle',
                  value: vehicleSummary,
                ),
              ],
              if (rideStatus != 'Nearby') ...[
                const SizedBox(height: 16),
                _rideDetailPoint(
                  context: sheetContext,
                  icon: Icons.trip_origin_rounded,
                  color: _RideProgressPalette.green,
                  title: 'Pickup',
                  value: pickup,
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 12, top: 3, bottom: 3),
                  child: Container(
                    width: 2,
                    height: 18,
                    color: _RideProgressPalette.green.withValues(alpha: 0.5),
                  ),
                ),
                _rideDetailPoint(
                  context: sheetContext,
                  icon: Icons.flag_rounded,
                  color: _kStateAlert,
                  title: 'Destination',
                  value: destination,
                ),
              ],
              if (commuterId > 0) ...[
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const ValueKey('commuter-details-negotiate'),
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      unawaited(_openConversationWith(commuterId, name));
                    },
                    icon: const Icon(Icons.chat_bubble_outline_rounded),
                    label: const Text('Message to negotiate'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _commuterDetailTile({
    required IconData icon,
    required String title,
    required String value,
  }) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: _raisedOf(context),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: _hairlineOf(context).withValues(alpha: 0.55)),
    ),
    child: Row(
      children: [
        Icon(icon, size: 20, color: _accentOf(context)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: _mutedOf(context),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  color: _inkOf(context),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _rideDetailPoint({
    required BuildContext context,
    required IconData icon,
    required Color color,
    required String title,
    required String value,
  }) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: color, size: 20),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: _mutedOf(context),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                color: _inkOf(context),
                fontSize: 13,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _buildActiveRide(
    Map<String, dynamic> ride, {
    required bool rider,
    bool showCancel = true,
  }) {
    final status = ride['status'] as String? ?? '';
    final details = _activeRideDetails;
    final pickupLabel = details?['pickup_label'] is String
        ? details!['pickup_label'] as String
        : 'Current location';
    final destinationLabel = details?['destination_label'] is String
        ? details!['destination_label'] as String
        : 'Selected destination';
    final statusLabel = switch (status) {
      'Scheduled' =>
        'Pickup scheduled for ${_parseUtcTimestamp(ride['scheduled_pickup_at']) == null ? 'soon' : _formatScheduledPickup(_parseUtcTimestamp(ride['scheduled_pickup_at'])!)}',
      'Accepted' => rider ? 'Heading to pickup' : 'Rider on the way',
      'Arriving' => rider ? 'At the pickup point' : 'Rider is nearby',
      'In Progress' => rider ? 'Heading to destination' : 'Trip in progress',
      _ => status,
    };
    final nextStatus = switch ((rider, status)) {
      (true, 'Accepted') || (true, 'Arriving') => 'In Progress',
      (true, 'In Progress') => 'Completed',
      _ => null,
    };
    final nextLabel = switch (nextStatus) {
      'Completed' => 'Ride complete',
      'In Progress' => 'Successful pickup',
      _ => null,
    };
    // Telling the Commuter the Rider is close is optional, so it stays out of
    // the way of the button that actually moves the ride forward.
    final canReportArrival =
        rider && (status == 'Accepted' || status == 'Arriving');
    final canCancel =
        status == 'Scheduled' ||
        status == 'Accepted' ||
        status == 'Arriving' ||
        status == 'In Progress';
    if (rider) {
      return _buildRiderProgressCard(
        ride,
        details: details,
        status: status,
        statusLabel: statusLabel,
        nextStatus: nextStatus,
        nextLabel: nextLabel,
        canReportArrival: canReportArrival,
        canCancel: canCancel,
      );
    }
    if (!showCancel) return _buildCommuterActiveRide(ride);
    return _NeuSurface(
      radius: 24,
      depth: 7,
      base: _raisedOf(context),
      glow: _accentOf(context).withValues(alpha: 0.32),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: _accentOf(context),
                foregroundColor: _onAccentOf(context),
                child: Icon(Icons.local_taxi, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Current ride · #${ride['id']}',
                  style: TextStyle(
                    color: _inkOf(context),
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _NeuSurface(
                // A chip pressed into the card, so the status reads as a label
                // rather than a second raised panel.
                radius: 12,
                depth: 3,
                pressed: true,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    color: _accentOf(context),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _riderRequestPoint(icon: Icons.trip_origin, label: pickupLabel),
          Padding(
            padding: const EdgeInsets.only(left: 8, top: 3, bottom: 3),
            child: Container(width: 2, height: 14, color: _surfaceOf(context)),
          ),
          _riderRequestPoint(
            icon: Icons.flag_outlined,
            label: destinationLabel,
          ),
          ..._rideEtaTiles(status, commuter: !rider),
          if (!rider && details != null) ...[
            const SizedBox(height: 10),
            Text(
              'Rider: ${details['rider_first_name'] ?? 'Assigned'} '
                      '${details['rider_last_name'] ?? ''}'
                  .trim(),
              style: TextStyle(color: _inkOf(context)),
            ),
            if (details['make'] != null)
              Text(
                'Vehicle: '
                '${details['vehicle_type'] == null ? '' : '${details['vehicle_type']} · '}'
                '${details['color']} ${details['make']} ${details['model']}'
                '${details['plate_number'] == null ? '' : ' · ${details['plate_number']}'}',
                style: TextStyle(color: _mutedOf(context)),
              ),
            if (_assignedRiderLocation != null)
              Text(
                'Rider location: ${_coordinateText(_assignedRiderLocation)}',
                style: TextStyle(color: _mutedOf(context), fontSize: 12),
              ),
          ],
          if (nextLabel != null) ...[
            const SizedBox(height: 12),
            _MobilePrimaryAction(
              label: nextLabel,
              icon: nextStatus == 'Completed'
                  ? Icons.flag_outlined
                  : Icons.check_circle_outline,
              onPressed: () => _updateRideStatus(ride, nextStatus!),
              busy: _busy,
            ),
            if (canReportArrival) ...[
              const SizedBox(height: 6),
              TextButton.icon(
                onPressed: _busy || status == 'Arriving'
                    ? null
                    : () => _updateRideStatus(ride, 'Arriving'),
                style: TextButton.styleFrom(
                  foregroundColor: _inkOf(context),
                  visualDensity: VisualDensity.compact,
                ),
                icon: Icon(
                  status == 'Arriving'
                      ? Icons.check_circle_outline
                      : Icons.near_me_outlined,
                  size: 18,
                ),
                label: Text(
                  status == 'Arriving'
                      ? 'Close pickup sent'
                      : 'Tell the Passenger I am close',
                ),
              ),
            ],
          ],
          if (canCancel && showCancel) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: _busy ? null : () => _confirmRideCancel(ride),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                  side: BorderSide(
                    color: Theme.of(context).colorScheme.error
                        .withValues(alpha: 0.55),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  backgroundColor: Theme.of(context).colorScheme.error
                      .withValues(alpha: 0.08),
                ),
                icon: const Icon(Icons.close, size: 18),
                label: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Cancel ride',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRiderProgressCard(
    Map<String, dynamic> ride, {
    required Map<String, dynamic>? details,
    required String status,
    required String statusLabel,
    required String? nextStatus,
    required String? nextLabel,
    required bool canReportArrival,
    required bool canCancel,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final commuter = details ?? const <String, dynamic>{};
    final name =
        commuter['commuter_first_name'] is String &&
            (commuter['commuter_first_name'] as String).trim().isNotEmpty
        ? (commuter['commuter_first_name'] as String).trim()
        : 'Passenger';
    final vehicleParts =
        [
              commuter['vehicle_type'],
              commuter['color'],
              commuter['make'],
              commuter['model'],
            ]
            .whereType<String>()
            .map((part) => part.trim())
            .where((part) => part.isNotEmpty);
    final vehicleSummary = vehicleParts.join(' · ');
    final cardBase = isDark ? const Color(0xFF101714) : _raisedOf(context);
    const routeBase = _RideProgressPalette.routeSurface;

    return _NeuSurface(
      radius: 20,
      depth: isDark ? 3 : 5,
      base: cardBase,
      glow: _RideProgressPalette.green.withValues(alpha: 0.22),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _commuterAvatarControl(commuter, diameter: 48),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _inkOf(context),
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Ride #${ride['id']}',
                      style: TextStyle(
                        color: _mutedOf(context),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: _RideProgressPalette.green,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  statusLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF082311),
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(
              color: routeBase,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: _RideProgressPalette.green.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              children: [
                _riderProgressPoint(
                  icon: Icons.trip_origin_rounded,
                  label: commuter['pickup_label'] is String
                      ? commuter['pickup_label'] as String
                      : 'Pickup location',
                  textColor: Colors.white,
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8, top: 3, bottom: 3),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 2,
                      height: 12,
                      color: _RideProgressPalette.green,
                    ),
                  ),
                ),
                _riderProgressPoint(
                  icon: Icons.flag_rounded,
                  label: commuter['destination_label'] is String
                      ? commuter['destination_label'] as String
                      : 'Destination',
                  textColor: Colors.white,
                ),
              ],
            ),
          ),
          if (vehicleSummary.isNotEmpty ||
              _rideEtaTiles(status).isNotEmpty) ...[
            const SizedBox(height: 10),
            if (vehicleSummary.isNotEmpty)
              Row(
                children: [
                  Icon(
                    Icons.two_wheeler_outlined,
                    size: 17,
                    color: _mutedOf(context),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      vehicleSummary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _mutedOf(context),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ..._rideEtaTiles(status),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _selectTab(_kNavMessages),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
                backgroundColor: _RideProgressPalette.green,
                foregroundColor: const Color(0xFF082311),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: Badge(
                isLabelVisible: _unreadMessageCount > 0,
                backgroundColor: const Color(0xFF082311),
                textColor: _RideProgressPalette.green,
                label: Text('$_unreadMessageCount'),
                child: const Icon(Icons.chat_bubble_outline_rounded, size: 19),
              ),
              label: Text(
                'Chat with $name',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
          if (nextLabel != null) ...[
            const SizedBox(height: 9),
            _MobilePrimaryAction(
              label: nextLabel,
              icon: nextStatus == 'Completed'
                  ? Icons.flag_outlined
                  : Icons.check_circle_outline,
              onPressed: () => _updateRideStatus(ride, nextStatus!),
              busy: _busy,
            ),
            if (canReportArrival) ...[
              const SizedBox(height: 4),
              TextButton.icon(
                onPressed: _busy || status == 'Arriving'
                    ? null
                    : () => _updateRideStatus(ride, 'Arriving'),
                style: TextButton.styleFrom(
                  foregroundColor: _inkOf(context),
                  visualDensity: VisualDensity.compact,
                ),
                icon: Icon(
                  status == 'Arriving'
                      ? Icons.check_circle_outline
                      : Icons.near_me_outlined,
                  size: 18,
                ),
                label: Text(
                  status == 'Arriving'
                      ? 'Close pickup sent'
                      : 'Tell the Passenger I am close',
                ),
              ),
            ],
          ],
          if (canCancel) ...[
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: _busy ? null : () => _confirmRideCancel(ride),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                  side: BorderSide(
                    color: Theme.of(context).colorScheme.error
                        .withValues(alpha: 0.55),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  backgroundColor: Theme.of(context).colorScheme.error
                      .withValues(alpha: 0.08),
                ),
                icon: const Icon(Icons.close, size: 18),
                label: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Cancel ride',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRiderMapRideCard(Map<String, dynamic> ride) {
    final details = _activeRideDetails ?? const <String, dynamic>{};
    String? commuterPhone;
    for (final source in <Object?>[details, details['commuter']]) {
      if (source is! Map) continue;
      for (final field in const [
        'commuter_phone',
        'phone',
        'phone_number',
        'mobile',
        'mobile_number',
      ]) {
        final value = source[field];
        if (value is String &&
            value.trim().replaceAll(RegExp(r'[^0-9]'), '').length >= 7) {
          commuterPhone = value.trim();
          break;
        }
      }
      if (commuterPhone != null) break;
    }
    final name =
        details['commuter_first_name'] is String &&
            (details['commuter_first_name'] as String).trim().isNotEmpty
        ? (details['commuter_first_name'] as String).trim()
        : 'Passenger';
    final vehicleSummary =
        [
              details['vehicle_type'],
              details['color'],
              details['make'],
              details['model'],
            ]
            .whereType<String>()
            .map((part) => part.trim())
            .where((part) => part.isNotEmpty)
            .join(' · ');
    final pickup = details['pickup_label'] is String
        ? details['pickup_label'] as String
        : 'Pickup location';
    final destination = details['destination_label'] is String
        ? details['destination_label'] as String
        : 'Destination';
    final status = switch (normalizeRideStatus(ride['status'])) {
      'Scheduled' =>
        'Pickup scheduled for ${_parseUtcTimestamp(ride['scheduled_pickup_at']) == null ? 'soon' : _formatScheduledPickup(_parseUtcTimestamp(ride['scheduled_pickup_at'])!)}',
      'Accepted' => 'Heading to pickup',
      'Arriving' => 'At pickup',
      'In Progress' => 'In progress',
      _ => 'Ride active',
    };
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return KeyedSubtree(
      key: const ValueKey('rider-active-ride-map-card'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            key: const ValueKey('rider-active-ride-map-identity'),
            children: [
              _commuterAvatarControl(details, diameter: 30),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: _inkOf(context),
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: _RideProgressPalette.green.withValues(
                                alpha: 0.16,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              status,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: isDark
                                    ? _RideProgressPalette.green
                                    : const Color(0xFF245C3E),
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (vehicleSummary.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            Icons.two_wheeler_outlined,
                            size: 13,
                            color: _mutedOf(context),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              vehicleSummary,
                              key: const ValueKey(
                                'rider-active-ride-map-vehicle',
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: _mutedOf(context),
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 5),
              IconButton.filledTonal(
                key: const ValueKey('rider-active-ride-map-phone'),
                tooltip: commuterPhone == null
                    ? 'Phone number unavailable'
                    : 'Call $name',
                onPressed: commuterPhone == null
                    ? null
                    : () => _callRideContact(commuterPhone!),
                constraints: const BoxConstraints.tightFor(
                  width: 44,
                  height: 44,
                ),
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.standard,
                style: IconButton.styleFrom(
                  backgroundColor: _mutedOf(context).withValues(alpha: 0.12),
                  foregroundColor: _inkOf(context),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.phone_outlined, size: 19),
              ),
              const SizedBox(width: 3),
              IconButton.filledTonal(
                key: const ValueKey('rider-active-ride-map-chat'),
                tooltip: 'Chat with $name',
                onPressed: _openRideChatFromMapCard,
                constraints: const BoxConstraints.tightFor(
                  width: 44,
                  height: 44,
                ),
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.standard,
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFF2F80ED)
                      .withValues(alpha: 0.14),
                  foregroundColor: const Color(0xFF2F80ED),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: Badge(
                  isLabelVisible: _unreadMessageCount > 0,
                  label: Text('$_unreadMessageCount'),
                  child: const Icon(Icons.chat_bubble_outline_rounded),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Container(
            key: const ValueKey('rider-active-ride-map-route'),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1B2721) : const Color(0xFFEAF0EC),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: _mutedOf(context).withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _riderMapRouteColumn(
                    key: const ValueKey('rider-active-ride-map-pickup'),
                    label: 'PICKUP',
                    place: pickup,
                    icon: Icons.trip_origin_rounded,
                  ),
                ),
                Container(
                  width: 1,
                  height: 32,
                  margin: const EdgeInsets.symmetric(horizontal: 9),
                  color: _mutedOf(context).withValues(alpha: 0.2),
                ),
                Expanded(
                  child: _riderMapRouteColumn(
                    key: const ValueKey('rider-active-ride-map-destination'),
                    label: 'DESTINATION',
                    place: destination,
                    icon: Icons.flag_rounded,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 5),
          if (ride['status'] == 'Accepted' || ride['status'] == 'Arriving')
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const ValueKey('rider-active-ride-map-arriving'),
                    onPressed: _busy || ride['status'] == 'Arriving'
                        ? null
                        : () => _updateRideStatus(ride, 'Arriving'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(44),
                      foregroundColor: _inkOf(context),
                      side: BorderSide(color: _hairlineOf(context)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    icon: Icon(
                      ride['status'] == 'Arriving'
                          ? Icons.check_circle_outline
                          : Icons.near_me_outlined,
                      size: 18,
                    ),
                    label: Text(
                      ride['status'] == 'Arriving'
                          ? 'Close pickup sent'
                          : 'Tell the Passenger I am close',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MobilePrimaryAction(
                    key: const ValueKey('rider-active-ride-map-pickup-action'),
                    label: 'Successful pickup',
                    icon: Icons.check_circle_outline,
                    onPressed: () => _updateRideStatus(ride, 'In Progress'),
                    busy: _busy,
                    compact: false,
                    actionHeight: 44,
                  ),
                ),
              ],
            ),
          if (ride['status'] == 'In Progress')
            SizedBox(
              width: double.infinity,
              child: _MobilePrimaryAction(
                key: const ValueKey('rider-active-ride-map-complete-action'),
                label: 'Ride complete',
                icon: Icons.flag_outlined,
                onPressed: () => _updateRideStatus(ride, 'Completed'),
                busy: _busy,
                compact: false,
                actionHeight: 44,
              ),
            ),
          if (ride['status'] == 'Scheduled' ||
              ride['status'] == 'Accepted' ||
              ride['status'] == 'Arriving' ||
              ride['status'] == 'In Progress') ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                key: const ValueKey('rider-active-ride-map-cancel-action'),
                onPressed: _busy ? null : () => _confirmRideCancel(ride),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                  side: BorderSide(
                    color: Theme.of(context).colorScheme.error
                        .withValues(alpha: 0.55),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  backgroundColor: Theme.of(context).colorScheme.error
                      .withValues(alpha: 0.08),
                ),
                icon: const Icon(Icons.close, size: 18),
                label: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Cancel ride',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _openRideChatFromMapCard() {
    if (widget.mapChat && _navIndex == _kNavHome) {
      _setMapChatPanel(true);
    } else {
      _selectTab(_kNavMessages);
    }
  }

  Future<void> _callRideContact(String phone) async {
    try {
      final opened = await launchUrl(Uri(scheme: 'tel', path: phone));
      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_tr(widget.locale, 'call_unavailable'))),
        );
      }
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_tr(widget.locale, 'call_unavailable'))),
        );
      }
    }
  }

  Widget _riderMapRouteColumn({
    required Key key,
    required String label,
    required String place,
    required IconData icon,
  }) => Column(
    key: key,
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        label,
        style: TextStyle(
          color: _mutedOf(context),
          fontSize: 8,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
        ),
      ),
      const SizedBox(height: 3),
      Row(
        children: [
          Icon(icon, size: 13, color: _mutedOf(context)),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              place,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _inkOf(context),
                fontSize: 10,
                height: 1.15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    ],
  );

  Widget _riderProgressPoint({
    required IconData icon,
    required String label,
    Color? textColor,
    bool compact = false,
  }) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: compact ? 15 : 17, color: _RideProgressPalette.green),
      SizedBox(width: compact ? 7 : 8),
      Expanded(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: textColor ?? _inkOf(context),
            fontSize: compact ? 11 : 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ],
  );

  Widget _riderRequestPoint({required IconData icon, required String label}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: _accentOf(context)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: _inkOf(context), fontSize: 13),
          ),
        ),
      ],
    );
  }

  void _syncScheduledRideReminder() {
    if (!mounted || _scheduledRideReminderDialogOpen) return;
    for (final ride in _rides) {
      final rideId = _intValue(ride['id']);
      if (rideId <= 0 || _scheduledRideReminderShownIds.contains(rideId))
        continue;
      final status = normalizeRideStatus(ride['status']);
      if (!const ['Scheduled', 'Accepted', 'Arriving'].contains(status))
        continue;
      final pickup = _parseUtcTimestamp(ride['scheduled_pickup_at']);
      if (pickup == null) continue;
      final seconds = pickup.difference(DateTime.now().toUtc()).inSeconds;
      if (seconds <= 0 || seconds > 120) continue;

      _scheduledRideReminderShownIds.add(rideId);
      _scheduledRideReminderDialogOpen = true;
      final cue = _scheduledRideReminderMuted
          ? null
          : (_scheduledRideReminderSound ?? _noticeSuccessSound);
      if (cue != null && cue.isNotEmpty) {
        unawaited(
          _ringtone.playNotice(
            ringtoneUrl(widget.api.baseUrl, cue),
            loop: true,
          ),
        );
      }

      final pickupLabel = ride['pickup_label'] is String
          ? (ride['pickup_label'] as String).trim()
          : 'Pickup location';
      final destinationLabel = ride['destination_label'] is String
          ? (ride['destination_label'] as String).trim()
          : 'Destination';
      final counterparty = _role == 'CLB'
          ? [ride['rider_first_name'], ride['rider_last_name']]
          : [ride['commuter_first_name'], ride['commuter_last_name']];
      final name = counterparty
          .whereType<String>()
          .map((part) => part.trim())
          .where((part) => part.isNotEmpty)
          .join(' ');

      unawaited(
        showDialog<void>(
          context: context,
          barrierDismissible: false,
          barrierColor: Colors.black.withValues(alpha: 0.58),
          builder: (_) => _ScheduledRideReminderDialog(
            pickupTime: pickup,
            name: name.isEmpty ? 'your trip contact' : name,
            pickupLabel: pickupLabel,
            destinationLabel: destinationLabel,
            muted: _scheduledRideReminderMuted,
            onMuteChanged: (muted) {
              setState(() => _scheduledRideReminderMuted = muted);
              if (muted) unawaited(_ringtone.stopNotice());
            },
            onDone: () {
              unawaited(_ringtone.stopNotice());
              if (mounted) {
                setState(() {
                  _acknowledgedScheduledBannerRideId = rideId;
                  _commuterBannerRideId = rideId;
                  _commuterBannerMinimized = false;
                });
              }
            },
          ),
        ).whenComplete(() {
          _scheduledRideReminderDialogOpen = false;
        }),
      );
      return;
    }
  }

  Future<void> _showCancellationReviewSheet(Map<String, dynamic> ride) async {
    var rating = 0;
    var reason = '';
    var comment = '';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: _surfaceOf(context),
      shape: _kModalSheetShape,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          final reasons = const [
            'Changed plans',
            'Rider unavailable',
            'Wrong location',
            'Too long to wait',
            'Other',
          ];
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: FractionallySizedBox(
              heightFactor: 0.62,
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: _mutedOf(context).withValues(alpha: 0.28),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'How was the cancellation?',
                            style: TextStyle(
                              color: _inkOf(context),
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Close',
                          onPressed: () => Navigator.pop(sheetContext),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var star = 1; star <= 5; star++)
                              IconButton(
                                key: ValueKey('cancellation-review-star-$star'),
                                tooltip: '$star star${star == 1 ? '' : 's'}',
                                onPressed: () =>
                                    setSheetState(() => rating = star),
                                icon: Icon(
                                  star <= rating
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  size: 38,
                                  color: star <= rating
                                      ? const Color(0xFFF59E0B)
                                      : _mutedOf(context)
                                            .withValues(alpha: 0.42),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: reasons.map((item) {
                            final selected = reason == item;
                            return ChoiceChip(
                              key: ValueKey(
                                'cancellation-review-${item.replaceAll(' ', '-').toLowerCase()}',
                              ),
                              label: Text(item),
                              selected: selected,
                              onSelected: (_) =>
                                  setSheetState(() => reason = item),
                              selectedColor: _accentOf(context)
                                  .withValues(alpha: 0.16),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          key: const ValueKey('cancellation-review-comment'),
                          maxLength: 280,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Comment (optional)',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (value) => comment = value,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        key: const ValueKey('cancellation-review-submit'),
                        onPressed: rating == 0
                            ? null
                            : () async {
                                await _perform(() async {
                                  await widget.api.rateRide(
                                    rideId: _intValue(ride['id']),
                                    rating: rating,
                                    comment: [
                                      if (reason.isNotEmpty) 'Reason: $reason',
                                      if (comment.trim().isNotEmpty)
                                        comment.trim(),
                                    ].join('\n'),
                                  );
                                }, loadingMessage: 'Submitting review');
                                if (sheetContext.mounted) {
                                  Navigator.pop(sheetContext);
                                }
                              },
                        style: FilledButton.styleFrom(
                          backgroundColor: _accentOf(context),
                          foregroundColor: _onAccentOf(context),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text('Submit review'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmRideCancel(Map<String, dynamic> ride) async {
    final status = ride['status'] as String? ?? '';
    final pickedUp = status == 'In Progress';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel this ride?'),
        content: Text(
          pickedUp
              ? 'The Passenger is already on board. Cancel only if a conflict makes the trip impossible.'
              : 'The ride will be cancelled for both of you.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep ride'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB3261E),
              foregroundColor: Colors.white,
            ),
            child: const Text('Cancel ride'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _updateRideStatus(ride, 'Cancelled');
      if (mounted) await _showCancellationReviewSheet(ride);
    }
  }

  /// Shown only when there is no reading at all.
  String? get _locationHealth {
    if (_currentLocation != null) return null;
    return _role == 'CLP'
        ? 'Waiting for a location reading. Requests addressed to you still arrive.'
        : 'Waiting for a location reading. Your pickup is set as soon as it lands.';
  }

  void _advanceMapTileSource(int failedSourceIndex) {
    if (!mounted || failedSourceIndex != _mapTileSourceIndex) {
      return;
    }
    final dark = Theme.of(context).brightness == Brightness.dark;
    final sources = _mapTileSources(dark: dark);
    if (!shouldAdvanceMapTileSource(
      failedSourceIndex: failedSourceIndex,
      sourceCount: sources.length,
    )) {
      return;
    }
    setState(() => _mapTileSourceIndex = failedSourceIndex + 1);
  }

  Widget _buildFlutterMap({
    required GlobalKey key,
    required _DashboardMapController controller,
    required LatLng? center,
    required double? zoomOverride,
    required bool retina,
    required String tileUrl,
    required List<String> tileSources,
    required int tileSourceIndex,
    required bool usesCarto,
    required bool usesStyledTiles,
    required bool darkMap,
    required bool miniature,
    required void Function(TapPosition, LatLng)? onTap,
    required VoidCallback? onMapReady,
    required List<Polyline> polylines,
    required List<Marker> markers,
    required List<LatLng> directionRoute,
    required double height,
    required double chromeInset,
    required bool perspectiveMap,
  }) {
    void handleMapReady() {
      if (miniature) {
        onMapReady?.call();
        return;
      }
      _mapReady = true;
      if (_thirdPersonViewActive && _currentLocation != null) {
        _followNavigationCamera(force: true);
      } else if (_role == 'CLB' &&
          _commuterFollowingAssignedRider &&
          _assignedRiderLocation != null) {
        _focusAssignedRider(_assignedRiderLocation!);
      } else if (_role == 'CLB' && _choosingRider && !_ridersFramed) {
        _showRidersOnMap();
      } else if (_role == 'CLB' &&
          _destination == null &&
          _bookingPanelOpen &&
          _activeRides.isEmpty) {
        _centerCommuterCurrentLocation(animate: false);
      } else if (_mapCenter != null) {
        _mapController.move(_mapCenter!, _mapZoom);
      }
      onMapReady?.call();
    }

    void handlePositionChanged(
      LatLng nextCenter,
      double nextZoom,
      bool hasGesture,
    ) {
      if (miniature) return;
      if (!hasGesture && !_thirdPersonViewActive) return;
      if (hasGesture && _mainMapCameraAnimController != null) {
        _mainMapAnimGen++;
        _destinationCameraAnimating = false;
        _mainMapCameraAnimController?.stop();
        _mainMapCameraAnimController?.dispose();
        _mainMapCameraAnimController = null;
      }
      final zoomed = (nextZoom - _mapZoom).abs() > 1e-6;
      final panned = nextCenter != _mapCenter;
      if (_thirdPersonViewActive && zoomed) {
        _cameraMovedByHand = false;
      } else if (!_thirdPersonViewActive || !zoomed) {
        _cameraMovedByHand = true;
      }
      if (_role == 'CLB' && _commuterFollowingAssignedRider && panned) {
        _commuterFollowingAssignedRider = false;
      }
      setState(() {
        _mapCenter = nextCenter;
        _mapZoom = nextZoom;
      });
      if (_thirdPersonViewActive && zoomed && _currentLocation != null) {
        _cameraMovedByHand = false;
        final heading = (_latestPosition?.heading ?? 0) > 0
            ? (_latestPosition?.heading ?? 0)
            : _courseHeading ?? 0;
        final rotation = _headingUpRotation(heading);
        final centered = _navigationCameraCenter(
          _currentLocation!,
          nextZoom,
          rotation,
        );
        _mapController.moveAndRotate(centered, nextZoom, rotation);
        setState(() => _mapCenter = centered);
      }
      _scheduleDashboardPersist();
    }

    return Listener(
      onPointerDown: (_) => _pointersOnMap++,
      onPointerUp: (_) => _pointersOnMap = max(0, _pointersOnMap - 1),
      onPointerCancel: (_) => _pointersOnMap = max(0, _pointersOnMap - 1),
      child: isMapLibrePlatformSupported
          ? _MapLibreDashboardCanvas(
              mapKey: key,
              controller: controller,
              center: center,
              initialZoom: center == null ? 2 : zoomOverride ?? _mapZoom,
              darkMap: darkMap,
              miniature: miniature,
              interactive: !miniature,
              perspectiveMap: perspectiveMap,
              chromeInset: chromeInset,
              polylines: polylines,
              markers: markers,
              onTap: onTap,
              onMapReady: handleMapReady,
              onPositionChanged: handlePositionChanged,
            )
          : FlutterMap(
              key: key,
              mapController: controller.flutterMapController,
              options: MapOptions(
                initialCenter: center ?? const LatLng(0, 0),
                initialZoom: center == null ? 2 : zoomOverride ?? _mapZoom,
                maxZoom: retina ? 18.0 : 19.0,
                onTap: onTap,
                onMapReady: handleMapReady,
                onPositionChanged: (camera, hasGesture) =>
                    handlePositionChanged(camera.center, camera.zoom, hasGesture),
              ),
              children: [
                TileLayer(
                  key: ValueKey('map-basemap-$darkMap-$tileSourceIndex'),
                  urlTemplate: tileUrl,
                  retinaMode: retina,
                  keepBuffer: miniature ? 1 : 4,
                  panBuffer: miniature ? 0 : 2,
                  userAgentPackageName: 'com.example.frontend',
                  tileBuilder: usesCarto
                      ? darkMap
                            ? _cartoDarkMapTiles
                            : _cartoLightMapTiles
                      : usesStyledTiles
                      ? null
                      : darkMap
                      ? _darkGoogleLikeMapTiles
                      : _lightGoogleLikeMapTiles,
                  errorTileCallback: (_, _, _) =>
                      _advanceMapTileSource(tileSourceIndex),
                ),
                if (usesCarto && darkMap)
                  TileLayer(
                    key: const ValueKey('map-dark-place-labels'),
                    urlTemplate: cartoDarkLabelsUrl(),
                    keepBuffer: 4,
                    panBuffer: 2,
                    userAgentPackageName: 'com.example.frontend',
                    tileBuilder: _cartoWhiteLabelTiles,
                  ),
                if (polylines.isNotEmpty) PolylineLayer(polylines: polylines),
                MarkerLayer(markers: markers),
                if (!miniature && directionRoute.length >= 2)
                  _CommuterRouteDirectionLayer(
                    route: directionRoute,
                    color: _accentOf(context),
                  ),
              ],
            ),
    );
  }

  Widget _buildMap({
    required List<Marker> markers,
    required void Function(TapPosition, LatLng)? onTap,
    required double height,
    bool flush = false,
    bool perspectiveMap = false,
    List<Polyline> polylines = const [],
    List<LatLng> directionRoute = const [],
    GlobalKey? key,
    _DashboardMapController? controller,
    LatLng? centerOverride,
    double? zoomOverride,
    bool miniature = false,
    VoidCallback? onMapReady,
  }) {
    final center =
        centerOverride ??
        _mapCenter ??
        _currentLocation ??
        (markers.isEmpty ? null : markers.first.point);
    // The booking sheet rests over the bottom of the stage, so the map's own
    // furniture is lifted to just above its resting edge — or just above the
    // grabber, once the panel is put away.
    final chromeInset = flush ? _sheetEdge(height) : 12.0;
    final darkMap = Theme.of(context).brightness == Brightness.dark;
    final carto = cartoBasemapUrl(dark: darkMap);
    final mapbox = mapboxBasemapUrl(dark: darkMap);
    final tileSources = _mapTileSources(dark: darkMap);
    final sequenceKey = mapTileSourceSequenceKey(dark: darkMap);
    _mapTileSourceIndex = resetMapTileSourceIndexForSequence(
      sequenceKey: sequenceKey,
      previousSequenceKey: _mapTileSourceSequenceKey,
      currentIndex: _mapTileSourceIndex,
    );
    _mapTileSourceSequenceKey = sequenceKey;
    final tileSourceIndex = _mapTileSourceIndex.clamp(
      0,
      tileSources.length - 1,
    );
    final tileUrl = tileSources[tileSourceIndex];
    final usesCarto = tileUrl == carto;
    final usesMapbox = mapbox != null && tileUrl == mapbox;
    final usesStyledTiles = usesCarto || usesMapbox;
    // High-density screens stretch each 256px tile over several physical
    // pixels, which softens the names. The retina simulation fetches one zoom
    // level deeper and draws the tiles half-size, so the text lands on real
    // pixels at the same apparent size; it spends one native level to do it,
    // hence the lower ceiling below.
    final retina =
        !miniature && !usesStyledTiles && RetinaMode.isHighDensity(context);
    final map = Container(
      decoration: BoxDecoration(
        // Tiles load over this, so a slow network shows the land colour the
        // filter settles on rather than a white rectangle flashing through.
        color: darkMap ? const Color(0xFF0A1117) : _mapOf(context),
        borderRadius: BorderRadius.all(Radius.circular(flush ? 0 : 20)),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(flush ? 0 : 20)),
        border: Border.all(color: _loOf(context).withValues(alpha: 0.45)),
      ),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Listener(
              // A pinch is two pointers, and the marker draggers below need to know
              // when one is in progress rather than mistaking it for a drag.
              onPointerDown: (_) => _pointersOnMap++,
              onPointerUp: (_) => _pointersOnMap = max(0, _pointersOnMap - 1),
              onPointerCancel: (_) =>
                  _pointersOnMap = max(0, _pointersOnMap - 1),
              child: perspectiveMap && !isMapLibrePlatformSupported
                  ? ClipRect(
                      child: KeyedSubtree(
                        key: const ValueKey('rider-navigation-perspective-map'),
                        child: Transform(
                          key: _navigationPerspectiveTransformKey,
                          alignment: Alignment.bottomCenter,
                          transform: _navigationPerspectiveMatrix(),
                          child: _buildFlutterMap(
                            key: key ?? _mapKey,
                            controller: controller ?? _mapController,
                            center: center,
                            zoomOverride: zoomOverride,
                            retina: retina,
                            tileUrl: tileUrl,
                            tileSources: tileSources,
                            tileSourceIndex: tileSourceIndex,
                            usesCarto: usesCarto,
                            usesStyledTiles: usesStyledTiles,
                            darkMap: darkMap,
                            miniature: miniature,
                            onTap: onTap,
                            onMapReady: onMapReady,
                            polylines: polylines,
                            markers: markers,
                            directionRoute: directionRoute,
                            height: height,
                            chromeInset: chromeInset,
                            perspectiveMap: true,
                          ),
                        ),
                      ),
                    )
                  : _buildFlutterMap(
                      key: key ?? _mapKey,
                      controller: controller ?? _mapController,
                      center: center,
                      zoomOverride: zoomOverride,
                      retina: retina,
                      tileUrl: tileUrl,
                      tileSources: tileSources,
                      tileSourceIndex: tileSourceIndex,
                      usesCarto: usesCarto,
                      usesStyledTiles: usesStyledTiles,
                      darkMap: darkMap,
                      miniature: miniature,
                      onTap: onTap,
                      onMapReady: onMapReady,
                      polylines: polylines,
                      markers: markers,
                      directionRoute: directionRoute,
                      height: height,
                      chromeInset: chromeInset,
                      perspectiveMap: false,
                    ),
            ),
          ],
        ),
      ),
    );
    // Tiles, camera moves and the looping pin repaint the map on their own
    // clock. Giving it a layer of its own keeps that work from re-rasterising
    // the chrome drawn over it every time the dashboard refreshes.
    return RepaintBoundary(child: map);
  }

  Widget _destinationArt({bool homeDestination = false}) {
    if (_dashboardMarkerUrl != null && _dashboardMarkerUrl!.isNotEmpty) {
      return SizedBox(
        width: _kDestinationMarkerWidth,
        height: _kDestinationMarkerHeight,
        child: _dashboardMarkerImage('assets/motorider.png'),
      );
    }
    return _role == 'CLB'
        ? (homeDestination
              ? const _AnimatedHomeMapMarker()
              : const CommuterDropoffMarker())
        : const _DestinationPin();
  }

  /// The drop-off marker both roles see. [child] lets the Commuter wrap the
  /// pin in drag recognizers without moving where its tip lands.
  Marker _destinationMarker(
    LatLng point, {
    Widget? child,
    double width = _kDestinationMarkerWidth,
    double height = _kDestinationMarkerHeight,
    Alignment alignment = Alignment.topCenter,
  }) => Marker(
    point: point,
    width: width,
    height: height,
    alignment: alignment,
    child: child ?? _destinationArt(),
  );

  Marker _marker(LatLng point, IconData icon, Color color) => Marker(
    point: point,
    width: 38,
    height: 44,
    child: Icon(icon, size: 32, color: color),
  );

  String? _photoUrl(Object? path) {
    if (path is! String || path.isEmpty) return null;
    return '${widget.api.baseUrl}/$path';
  }

  Marker _photoMarker(
    LatLng point,
    String? photoUrl,
    IconData icon,
    Color color, {
    VoidCallback? onTap,
    String? label,
    Offset spread = Offset.zero,
    Key? semanticKey,
    String semanticLabel = 'Passenger pickup profile marker',
  }) {
    Widget spreadWidget(Widget child) {
      if (semanticKey != null) {
        child = Semantics(key: semanticKey, label: semanticLabel, child: child);
      }
      return spread == Offset.zero
          ? child
          : Transform.translate(offset: spread, child: child);
    }

    if (photoUrl == null) {
      final marker = _marker(point, icon, color);
      Widget child = marker.child;
      var width = marker.width;
      var height = marker.height;
      if (label != null && label.isNotEmpty) {
        width = 72;
        height = 66;
        child = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _MapLabelPill(text: label),
            const SizedBox(height: 2),
            child,
          ],
        );
      }
      return Marker(
        point: point,
        width: width,
        height: height,
        child: spreadWidget(
          onTap == null
              ? child
              : GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onTap,
                  child: child,
                ),
        ),
      );
    }
    return Marker(
      point: point,
      width: 64,
      height: label == null || label.isEmpty ? 62 : 80,
      // flutter_map puts the whole widget above the point for topCenter, which
      // is what makes the pin's tip land on the Rider's real coordinates.
      alignment: Alignment.topCenter,
      child: spreadWidget(
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: _ProfilePhotoPin(
            photoUrl: photoUrl,
            icon: icon,
            color: color,
            label: label,
          ),
        ),
      ),
    );
  }

  Marker _draggableCommuterPickupMarker(LatLng point) {
    final marker = _commuterPickupMarker(point);
    return Marker(
      point: point,
      width: 42,
      height: 44,
      alignment: Alignment.topCenter,
      child: RawGestureDetector(
        key: const ValueKey('commuter-draggable-pickup-marker'),
        behavior: HitTestBehavior.opaque,
        gestures: <Type, GestureRecognizerFactory>{
          PanGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<PanGestureRecognizer>(
                PanGestureRecognizer.new,
                (recognizer) {
                  recognizer
                    ..gestureSettings = const DeviceGestureSettings(
                      touchSlop: 6,
                    )
                    ..onStart = (details) {
                      if (_pointersOnMap <= 1) {
                        _moveCommuterPickupFromScreen(details.globalPosition);
                      }
                    }
                    ..onUpdate = (details) {
                      if (_pointersOnMap <= 1) {
                        _moveCommuterPickupFromScreen(details.globalPosition);
                      }
                    }
                    ..onEnd = (_) {
                      _finishCommuterPickupMove();
                    }
                    ..onCancel = () {
                      _cancelCommuterPickupMove();
                    };
                },
              ),
          TapGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                TapGestureRecognizer.new,
                (recognizer) => recognizer.onTap = () {},
              ),
        },
        child: marker.child,
      ),
    );
  }

  void _cancelCommuterPickupMove() {
    _finishCommuterPickupMove();
  }

  void _moveCommuterPickupFromScreen(Offset globalPosition) {
    final renderBox = _mapKey.currentContext?.findRenderObject();
    if (!_mapReady || renderBox is! RenderBox) return;
    final point = _mapController.camera.screenOffsetToLatLng(
      renderBox.globalToLocal(globalPosition),
    );
    _moveCommuterPickup(point);
  }

  Marker _draggableDestinationMarker({
    Widget? artwork,
    double? width,
    double? height,
    Alignment alignment = Alignment.topCenter,
  }) {
    final point = _destination!;
    final homeDestination = _sameSavedPlaceCoordinate(
      point,
      _commuterHomeLocation,
    );
    return _destinationMarker(
      point,
      width:
          width ??
          (homeDestination && _role == 'CLB'
              ? 46
              : (_role == 'CLB'
                    ? commuterDropoffHitSize
                    : _kDestinationMarkerWidth)),
      height:
          height ??
          (homeDestination && _role == 'CLB'
              ? 54
              : (_role == 'CLB'
                    ? commuterDropoffHitSize
                    : _kDestinationMarkerHeight)),
      alignment: (_role == 'CLB' && !homeDestination)
          ? Alignment.center
          : alignment,
      // A plain GestureDetector pan loses the arena to the map's scale
      // recognizer, so this recognizer gets a tighter touch slop to win first.
      child: RawGestureDetector(
        key: const ValueKey('commuter-main-dropoff-marker'),
        behavior: HitTestBehavior.opaque,
        gestures: <Type, GestureRecognizerFactory>{
          PanGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<PanGestureRecognizer>(
                PanGestureRecognizer.new,
                (recognizer) {
                  recognizer
                    ..gestureSettings = const DeviceGestureSettings(
                      touchSlop: 6,
                    )
                    ..onStart = (details) {
                      if (mounted && _pointersOnMap <= 1) {
                        setState(() => _draggingDestination = true);
                        _startDestinationDrag(details.globalPosition);
                        _moveDestinationTo(details.globalPosition);
                      }
                    }
                    ..onUpdate = (details) {
                      // One finger of a two-finger zoom starts on the flag as
                      // often as not, and the pan recognizer keeps following it
                      // while the map scales. A drag is only a drag while the
                      // map holds a single pointer.
                      if (_pointersOnMap > 1) {
                        _endDestinationDrag();
                        return;
                      }
                      _destinationDragPosition = details.globalPosition;
                      _moveDestinationTo(details.globalPosition);
                    }
                    ..onEnd = (_) {
                      if (!mounted) return;
                      _endDestinationDrag();
                      unawaited(_persistDashboardState());
                      unawaited(_syncDestinationLabelFromFlag());
                      if (_role == 'CLB' && _destination != null) {
                        unawaited(_loadCommuterPreviewRoute(_destination!));
                      }
                      if (_role == 'CLB' &&
                          _sameSavedPlaceCoordinate(
                            _destination,
                            _commuterHomeLocation,
                          )) {
                        unawaited(
                          _writeCommuterSavedPlaces(_commuterSavedPlaces),
                        );
                      }
                    }
                    ..onCancel = _endDestinationDrag;
                },
              ),
          TapGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                TapGestureRecognizer.new,
                (recognizer) => recognizer.onTap = () {},
              ),
        },
        child: SizedBox(
          width: homeDestination && _role == 'CLB'
              ? 46
              : (_role == 'CLB'
                    ? commuterDropoffHitSize
                    : _kDestinationMarkerWidth),
          height: homeDestination && _role == 'CLB'
              ? 54
              : (_role == 'CLB'
                    ? commuterDropoffHitSize
                    : _kDestinationMarkerHeight),
          child: Center(
            child:
                artwork ??
                (homeDestination
                    ? const _AnimatedHomeMapMarker()
                    : (_choosingRider
                          ? const CommuterDropoffMarker(
                              key: ValueKey(
                                'commuter-rider-selection-dropoff-art',
                              ),
                            )
                          : _destinationArt())),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// SHARED MOBILE CHROME
// Used by both the Rider and Commuter dashboards so the two experiences match.
// -----------------------------------------------------------------------------

/// The tile wash: OSM's Google-like pale look by day, and the same tiles read
/// as night by the invert chain after dark. flutter_map 8.x only offers a
/// per-tile builder, so this wraps each square rather than the tile container —
/// a handful of visible tiles, and the filter is the cheapest way to recolour
/// them without another network request.
Widget _googleLikeMapTiles(
  BuildContext context,
  Widget tileWidget,
  TileImage tile,
) => Theme.of(context).brightness == Brightness.dark
    ? _darkGoogleLikeMapTiles(context, tileWidget, tile)
    : _lightGoogleLikeMapTiles(context, tileWidget, tile);

Widget _lightGoogleLikeMapTiles(
  BuildContext context,
  Widget tileWidget,
  TileImage tile,
) => ColorFiltered(
  colorFilter: const ColorFilter.matrix(_kMapFilterLight),
  child: tileWidget,
);

Widget _cartoLightMapTiles(
  BuildContext context,
  Widget tileWidget,
  TileImage tile,
) => ColorFiltered(
  colorFilter: const ColorFilter.matrix(_kCartoLightLabelFilter),
  child: tileWidget,
);

Widget _cartoDarkMapTiles(
  BuildContext context,
  Widget tileWidget,
  TileImage tile,
) => ColorFiltered(
  colorFilter: const ColorFilter.matrix(_kCartoDarkLabelFilter),
  child: tileWidget,
);

Widget _cartoWhiteLabelTiles(
  BuildContext context,
  Widget tileWidget,
  TileImage tile,
) => ColorFiltered(
  colorFilter: const ColorFilter.matrix([
    0,
    0,
    0,
    0,
    255,
    0,
    0,
    0,
    0,
    255,
    0,
    0,
    0,
    0,
    255,
    0,
    0,
    0,
    1,
    0,
  ]),
  child: tileWidget,
);

Widget _darkGoogleLikeMapTiles(
  BuildContext context,
  Widget tileWidget,
  TileImage tile,
) => ColorFiltered(
  colorFilter: const ColorFilter.matrix(_kMapFilterDark),
  child: tileWidget,
);

/// The map credit, faded to a bare © once the map has been still for a moment.
///
/// The tile usage policy wants attribution on screen, and the corner an info
/// icon would sit in is covered by the booking sheet, so the words stay
/// reachable: they return for a few seconds on any tap instead of disappearing
/// for good.
class _MapAttribution extends StatefulWidget {
  const _MapAttribution({required this.credit});

  final String credit;

  @override
  State<_MapAttribution> createState() => _MapAttributionState();
}

class _MapAttributionState extends State<_MapAttribution> {
  static const _kCollapseAfter = Duration(seconds: 4);
  static const _kExpandFor = Duration(seconds: 6);

  Timer? _timer;
  bool _expanded = true;

  @override
  void initState() {
    super.initState();
    _collapseAfter(_kCollapseAfter);
  }

  void _collapseAfter(Duration wait) {
    _timer?.cancel();
    _timer = Timer(wait, () {
      if (mounted) setState(() => _expanded = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pill = BoxDecoration(
      color: _mapPillOf(context),
      borderRadius: const BorderRadius.all(Radius.circular(8)),
      boxShadow: [
        BoxShadow(
          color: _loOf(context).withValues(alpha: 0.18),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ],
    );
    final creditStyle = TextStyle(
      color: _mapInkOf(context),
      fontSize: 9.5,
      height: 1.15,
      fontWeight: FontWeight.w600,
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        setState(() => _expanded = true);
        _collapseAfter(_kExpandFor);
      },
      child: AnimatedSize(
        duration: _kNeumorphMotion,
        curve: Curves.easeOut,
        alignment: Alignment.bottomRight,
        child: _expanded
            ? DecoratedBox(
                decoration: pill,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  child: Text(widget.credit, style: creditStyle),
                ),
              )
            : Container(
                width: 17,
                height: 17,
                alignment: Alignment.center,
                decoration: pill,
                child: Text(
                  '©',
                  style: TextStyle(
                    color: _mapInkOf(context).withValues(alpha: 0.55),
                    fontSize: 10,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
      ),
    );
  }
}

/// The band the map fades under at the top of the stage, so the avatar button
/// and the status pill stay legible. It fades from the tile tone rather than
/// neutral black, which is what keeps the wash from greying out the tiles
/// beneath it in either mode.
Widget _mobileMapTopScrim(BuildContext context, double safeAreaTop) =>
    Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Container(
          height: safeAreaTop + 118,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0, 0.55, 1],
              colors: [
                _mapOf(context).withValues(alpha: 0.62),
                _mapOf(context).withValues(alpha: 0.22),
                _mapOf(context).withValues(alpha: 0.0),
              ],
            ),
          ),
        ),
      ),
    );

// Map pointer for a rider: cars/taxis and motorcycles register different types.
IconData _vehicleIcon(String? vehicleType) =>
    vehicleType == 'Car/Taxi' ? Icons.directions_car : Icons.two_wheeler;

IconData _riderVehicleIcon(Map<String, dynamic> rider) {
  final vehicle = rider['vehicle'];
  return _vehicleIcon(vehicle is Map ? vehicle['type'] as String? : null);
}

// Map pointer that shows the account photo inside a pin.
class _ProfilePhotoPin extends StatelessWidget {
  const _ProfilePhotoPin({
    required this.photoUrl,
    required this.icon,
    required this.color,
    this.label,
  });

  final String photoUrl;
  final IconData icon;
  final Color color;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final labelText = label;
    final hasLabel = labelText != null && labelText.isNotEmpty;
    final photoTop = hasLabel ? 18.0 : 0.0;
    return SizedBox(
      width: 64,
      height: hasLabel ? 80 : 62,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          if (hasLabel)
            Positioned(top: 0, child: _MapLabelPill(text: labelText)),
          Positioned(
            bottom: 0,
            child: Transform.rotate(
              angle: pi / 4,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(3),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 3,
            child: Transform.rotate(
              angle: pi / 4,
              child: Container(width: 14, height: 14, color: color),
            ),
          ),
          Positioned(
            top: photoTop,
            child: Container(
              width: 48,
              height: 48,
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.network(
                  photoUrl,
                  fit: BoxFit.cover,
                  // The pin shows 42 logical pixels of photo. Decoding the whole
                  // upload for every Rider on the map is what made a refresh
                  // stutter; one dimension keeps the aspect ratio, so cover
                  // crops exactly the same pixels as before.
                  cacheWidth: (42 * MediaQuery.devicePixelRatioOf(context))
                      .round(),
                  errorBuilder: (context, error, stackTrace) => ColoredBox(
                    color: color.withValues(alpha: 0.18),
                    child: Icon(icon, size: 22, color: color),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The marker stays small on purpose — it is the area where the draggable pin
/// steals a pan gesture from the map.
const double _kDestinationMarkerWidth = 39;
const double _kDestinationMarkerHeight = 45;
const double _kBookingDropoffMarkerWidth = 46;
const double _kBookingDropoffMarkerHeight = 54;
const double commuterDropoffVisualSize = 28;
const double commuterDropoffHitSize = 44;

/// A compact enamel destination pin with a high-contrast flag glyph.
class _DestinationPin extends StatelessWidget {
  const _DestinationPin();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Drop-off location',
      image: true,
      child: CustomPaint(
        size: const Size(_kDestinationMarkerWidth, _kDestinationMarkerHeight),
        painter: const _CartoonDropoffMarkerPainter(
          fill: _kStateAlert,
          outline: Colors.white,
        ),
      ),
    );
  }
}

// Avatar + upload action used by the Rider and Commuter profile pages.
class _ProfilePhotoHeader extends StatefulWidget {
  const _ProfilePhotoHeader({
    required this.api,
    required this.initialPhotoPath,
    required this.fallbackIcon,
    required this.onPhotoChanged,
  });

  final IbsRideApi api;
  final String? initialPhotoPath;
  final IconData fallbackIcon;
  final ValueChanged<String?> onPhotoChanged;

  @override
  State<_ProfilePhotoHeader> createState() => _ProfilePhotoHeaderState();
}

class _ProfilePhotoHeaderState extends State<_ProfilePhotoHeader> {
  String? _photoPath;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    _photoPath = widget.initialPhotoPath;
  }

  String? get _photoUrl {
    final path = _photoPath;
    if (path == null || path.isEmpty) return null;
    return '${widget.api.baseUrl}/$path';
  }

  Future<void> _pickPhoto() async {
    if (_uploading) return;
    final messenger = ScaffoldMessenger.of(context);
    final bytes = await _pickImageBytes(context);
    if (bytes == null) return;
    if (!mounted) return;
    setState(() => _uploading = true);
    try {
      final user = await widget.api.uploadProfilePhoto(base64Encode(bytes));
      final path = user['photo_path'] as String?;
      if (!mounted) return;
      setState(() => _photoPath = path);
      widget.onPhotoChanged(path);
      messenger.showSnackBar(
        const SnackBar(content: Text('Profile photo updated.')),
      );
    } on ApiException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    } on TimeoutException {
      messenger.showSnackBar(
        const SnackBar(content: Text('The photo upload timed out. Try again.')),
      );
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final photoUrl = _photoUrl;
    final avatar = Container(
      width: 92,
      height: 92,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.colorScheme.primaryContainer,
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.35),
          width: 3,
        ),
      ),
      child: ClipOval(
        child: photoUrl == null
            ? Icon(
                widget.fallbackIcon,
                size: 44,
                color: theme.colorScheme.primary,
              )
            : Image.network(
                photoUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Icon(
                  widget.fallbackIcon,
                  size: 44,
                  color: theme.colorScheme.primary,
                ),
              ),
      ),
    );
    return Column(
      children: [
        GestureDetector(
          onTap: _uploading ? null : _pickPhoto,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              avatar,
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: theme.cardColor, width: 2),
                  ),
                  child: Icon(
                    Icons.photo_camera_outlined,
                    size: 16,
                    color: theme.colorScheme.onPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _uploading ? null : _pickPhoto,
          icon: _uploading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.add_a_photo_outlined, size: 18),
          label: Text(
            _uploading
                ? 'Uploading…'
                : photoUrl == null
                ? 'Upload photo'
                : 'Change photo',
          ),
        ),
      ],
    );
  }
}

/// Ticks a boolean on its own so a repeating accent animation repaints this
/// subtree only, never the map or the sheet above it.
class _PulseBuilder extends StatefulWidget {
  const _PulseBuilder({required this.active, required this.builder});

  final bool active;
  final Widget Function(bool high) builder;

  @override
  State<_PulseBuilder> createState() => _PulseBuilderState();
}

class _PulseBuilderState extends State<_PulseBuilder> {
  Timer? _timer;
  bool _high = false;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant _PulseBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) _syncTimer();
  }

  void _syncTimer() {
    if (widget.active) {
      _timer ??= Timer.periodic(const Duration(milliseconds: 650), (_) {
        if (mounted) setState(() => _high = !_high);
      });
    } else {
      _timer?.cancel();
      _timer = null;
      if (_high && mounted) setState(() => _high = false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_high);
}

/// Cross-fades a sheet between its collapsed strip and its full body so the
/// panel toggle reads as one motion rather than a rebuild.
class _SheetBodySwitch extends StatelessWidget {
  const _SheetBodySwitch({
    required this.expanded,
    required this.collapsed,
    required this.body,
  });

  final bool expanded;
  final Widget collapsed;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeIn,
      // Keyed by the transition index rather than the child key, which is what
      // AnimatedSwitcher's default builder does. Two entries can legitimately
      // carry the same child key — expand, collapse and expand again inside one
      // transition — and the default builder then puts two children with the
      // same key in its Stack and throws, taking the whole sheet with it.
      transitionBuilder: (child, animation) =>
          FadeTransition(opacity: animation, child: child),
      child: expanded
          ? KeyedSubtree(key: const ValueKey('sheet-body'), child: body)
          : KeyedSubtree(key: const ValueKey('sheet-strip'), child: collapsed),
    );
  }
}

/// One raised or recessed panel, used by every piece of dashboard chrome so
/// the pills, cards and keys all read as the same moulded surface.
///
/// It is stateful because a key should answer the finger: holding one down
/// pushes it into the surface for the length of the press, and hovering lifts
/// the light side a little. `pressed` stays the semantic state — selected,
/// active, reached — and the two are ORed, so a control can be both selected
/// and momentarily pushed without either cancelling the other.
class _NeuSurface extends StatefulWidget {
  const _NeuSurface({
    required this.child,
    this.radius = 18,
    this.depth = 7,
    this.padding,
    this.pressed = false,
    this.onTap,
    this.base,
    this.glow,
  });

  final Widget child;
  final double radius;
  final double depth;
  final EdgeInsetsGeometry? padding;
  final bool pressed;
  final VoidCallback? onTap;
  final Color? base;

  /// Replaces the highlight shadow, for the accent primary action.
  final Color? glow;

  @override
  State<_NeuSurface> createState() => _NeuSurfaceState();
}

class _NeuSurfaceState extends State<_NeuSurface> {
  bool _held = false;
  bool _hovered = false;

  void _setHeld(bool value) {
    if (_held == value) return;
    setState(() => _held = value);
  }

  void _setHovered(bool value) {
    if (_hovered == value) return;
    setState(() => _hovered = value);
  }

  @override
  Widget build(BuildContext context) {
    final pressed = widget.pressed || _held;
    final surface = widget.base ?? _surfaceOf(context);
    final rounded = BorderRadius.circular(widget.radius);
    final content = widget.padding == null
        ? widget.child
        : Padding(padding: widget.padding!, child: widget.child);
    final tappable = widget.onTap != null;
    // A key lights toward the hand that is about to press it, and an
    // accent-filled one carries a deeper shade so the fill reads as a body,
    // not a flat sticker.
    final litAmount = _hovered && !_held ? 0.13 : 0.07;
    final shadeAmount = widget.glow != null ? 0.26 : 0.20;
    final shell = MouseRegion(
      onEnter: tappable ? (_) => _setHovered(true) : null,
      onExit: tappable ? (_) => _setHovered(false) : null,
      cursor: tappable ? SystemMouseCursors.click : MouseCursor.defer,
      child: Transform.scale(
        scale: _held ? 0.982 : 1,
        child: AnimatedContainer(
          duration: _kNeumorphMotion,
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            borderRadius: rounded,
            gradient: LinearGradient(
              begin: pressed ? Alignment.bottomRight : Alignment.topLeft,
              end: pressed ? Alignment.topLeft : Alignment.bottomRight,
              colors: [
                Color.lerp(surface, Colors.white, litAmount)!,
                Color.lerp(surface, Colors.black, shadeAmount)!,
              ],
            ),
            boxShadow: pressed
                ? const []
                : [
                    BoxShadow(
                      color: _loOf(context),
                      offset: Offset(
                        widget.depth,
                        widget.depth * (_hovered ? 1.3 : 1),
                      ),
                      blurRadius: widget.depth * (2.4 + (_hovered ? 0.8 : 0)),
                    ),
                    if (widget.glow != null)
                      BoxShadow(
                        color: widget.glow!,
                        offset: Offset(widget.depth * 0.4, widget.depth * 0.8),
                        blurRadius: widget.depth * 2.2,
                      )
                    else
                      BoxShadow(
                        color: _hiOf(context),
                        offset: const Offset(-6, -6),
                        blurRadius: 14,
                      ),
                  ],
            border: pressed
                ? Border.all(color: _loOf(context).withValues(alpha: 0.55))
                : null,
          ),
          child: Material(
            type: MaterialType.canvas,
            color: Colors.transparent,
            borderRadius: rounded,
            clipBehavior: Clip.antiAlias,
            child: !tappable
                ? content
                : InkWell(
                    onTap: widget.onTap,
                    onTapDown: (_) => _setHeld(true),
                    onTapUp: (_) => _setHeld(false),
                    onTapCancel: () => _setHeld(false),
                    borderRadius: rounded,
                    child: content,
                  ),
          ),
        ),
      ),
    );
    // A key is a gradient plus two blurred shadows. Cached as its own layer, a
    // repaint anywhere else on the map reuses that raster instead of blurring
    // every shadow on the screen again.
    return RepaintBoundary(child: shell);
  }
}

// ---------------------------------------------------------------------------
// Apple-style surfaces
//
// The role screens — Home, both map sheets, the profiles, ride history — are
// drawn flat: one fill, a hairline edge, no extruded light. [_NeuSurface] stays
// exactly where it is for the map's own chrome and the end-of-ride popups, so a
// screen never shows two competing depths at once.
// ---------------------------------------------------------------------------

/// The hairline around a card and between the rows of a grouped list. It is the
/// page's own ink at a tenth strength, so it reads in both themes without a
/// second constant.
Color _hairlineOf(BuildContext c) => _Pal.of(c).ink.withValues(alpha: 0.10);

/// A low-alpha wash of a tone: what a selected row, a quiet control or a state
/// pill wears instead of a shadow.
Color _tintOf(BuildContext c, [Color? tone]) =>
    (tone ?? _accentOf(c)).withValues(alpha: 0.12);

/// Pick a strong existing ink role for a custom filled action. This keeps
/// commuter-green actions readable without borrowing the theme's normal accent
/// foreground, whose contrast differs for the custom green.
Color _contrastInkFor(Color fill) {
  double linear(double channel) {
    final s = channel.clamp(0.0, 1.0);
    return s <= 0.04045
        ? s / 12.92
        : ((s + 0.055) / 1.055) * ((s + 0.055) / 1.055) * ((s + 0.055) / 1.055);
  }

  final luminance =
      0.2126 * linear(fill.r) +
      0.7152 * linear(fill.g) +
      0.0722 * linear(fill.b);
  final blackContrast = (luminance + 0.05) / 0.05;
  final whiteContrast = 1.05 / (luminance + 0.05);
  return blackContrast >= whiteContrast
      ? const Color(0xFF161D26)
      : const Color(0xFFE8EEF6);
}

/// A card that sits on the page rather than being pressed into it. A tap dims
/// the fill the way an iOS row does; there is no splash and no lift.
class _IoCard extends StatefulWidget {
  const _IoCard({
    required this.child,
    this.radius = 18,
    this.padding,
    this.fill,
    this.edge,
    this.onTap,
    this.onLongPress,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;

  /// Defaults to the raised tone; pass [_surfaceOf] to sink it into the page.
  final Color? fill;

  /// Defaults to [_hairlineOf]; pass a translucent white to edge a filled card.
  final Color? edge;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  State<_IoCard> createState() => _IoCardState();
}

class _IoCardState extends State<_IoCard> {
  bool _held = false;
  bool _hovered = false;

  void _setHeld(bool value) {
    if (_held == value) return;
    setState(() => _held = value);
  }

  void _setHovered(bool value) {
    if (_hovered == value) return;
    setState(() => _hovered = value);
  }

  @override
  Widget build(BuildContext context) {
    final rounded = BorderRadius.circular(widget.radius);
    final base = widget.fill ?? _raisedOf(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final content = widget.padding == null
        ? widget.child
        : Padding(padding: widget.padding!, child: widget.child);
    final tappable = widget.onTap != null;
    final elevatedSurface = widget.fill == null || widget.fill == _raisedOf(context);
    return AnimatedContainer(
      duration: _kNeumorphMotion,
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: Color.lerp(
          Color.lerp(base, _inkOf(context), _hovered && !_held ? 0.035 : 0.0)!,
          _inkOf(context),
          _held ? 0.075 : 0.0,
        ),
        borderRadius: rounded,
        border: Border.all(color: widget.edge ?? _hairlineOf(context)),
        boxShadow: elevatedSurface && !isDark
            ? [
                BoxShadow(
                  color: _loOf(context).withValues(alpha: _held ? 0.03 : 0.06),
                  blurRadius: _held ? 4 : 12,
                  offset: Offset(0, _held ? 1 : 4),
                ),
              ]
            : null,
      ),
      child: Material(
        type: MaterialType.canvas,
        color: Colors.transparent,
        borderRadius: rounded,
        clipBehavior: Clip.antiAlias,
        child: !tappable
            ? content
            : InkWell(
                splashFactory: NoSplash.splashFactory,
                highlightColor: Colors.transparent,
                hoverColor: Colors.transparent,
                onTap: widget.onTap,
                onLongPress: widget.onLongPress,
                onTapDown: (_) => _setHeld(true),
                onTapUp: (_) => _setHeld(false),
                onTapCancel: () => _setHeld(false),
                onHover: _setHovered,
                borderRadius: rounded,
                child: content,
              ),
      ),
    );
  }
}

/// The hairline between two rows of a grouped list, inset to the text that
/// follows it — the one detail that separates an iOS list from a plain one.
class _IoSeparator extends StatelessWidget {
  const _IoSeparator({this.indent = 0});

  final double indent;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(left: indent),
    child: Container(height: 1, color: _hairlineOf(context)),
  );
}

/// A leading glyph inside a tinted rounded square, the way iOS marks a row.
/// [solid] fills it instead, for the one action a screen is for.
class _IoKey extends StatelessWidget {
  const _IoKey({
    required this.icon,
    this.tone,
    this.size = 34,
    this.solid = false,
  });

  final IconData icon;
  final Color? tone;
  final double size;
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final color = tone ?? _accentOf(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: solid ? color : _tintOf(context, color),
        borderRadius: BorderRadius.circular(size * 0.3),
        border: solid
            ? null
            : Border.all(color: color.withValues(alpha: 0.16), width: 0.8),
      ),
      child: Center(
        child: Icon(
          icon,
          size: size * 0.55,
          color: solid ? _onAccentOf(context) : color,
        ),
      ),
    );
  }
}

/// A flat state pill: the tone as text and dot over its own wash.
class _IoPill extends StatelessWidget {
  const _IoPill({required this.label, required this.tone});

  final String label;
  final Color tone;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
    decoration: BoxDecoration(
      color: _tintOf(context, tone),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: tone.withValues(alpha: 0.22), width: 0.8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: tone,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: tone.withValues(alpha: 0.45),
                blurRadius: 4,
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: tone,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ],
    ),
  );
}

/// The disclosure arrow on the right of anything that opens another screen.
Widget _ioChevron(BuildContext context, {Color? tone}) =>
    Icon(Icons.chevron_right, size: 18, color: tone ?? _mutedOf(context));

/// The only trace of a panel that is put away: a pill on the bottom edge that
/// opens on a tap or on a swipe up, so the map keeps the whole screen until the
/// person asks for the sheet.
class _MobileSheetGrabber extends StatefulWidget {
  const _MobileSheetGrabber({required this.onOpen});

  final VoidCallback onOpen;

  @override
  State<_MobileSheetGrabber> createState() => _MobileSheetGrabberState();
}

class _MobileSheetGrabberState extends State<_MobileSheetGrabber> {
  /// How far a finger has to travel upward before the panel is considered
  /// asked for — short enough to be a flick, long enough that a tap that
  /// slips is not mistaken for one.
  static const double _kPullToOpen = 24;

  double _pulled = 0;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Show panel',
    child: GestureDetector(
      key: const ValueKey('sheet-grabber'),
      behavior: HitTestBehavior.opaque,
      onTap: widget.onOpen,
      onVerticalDragUpdate: (details) {
        _pulled -= details.primaryDelta ?? 0;
        if (_pulled < _kPullToOpen) return;
        _pulled = 0;
        widget.onOpen();
      },
      onVerticalDragEnd: (_) => _pulled = 0,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(44, 6, 44, 4),
        child: Container(
          decoration: BoxDecoration(
            color: _raisedOf(context).withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _hairlineOf(context)),
            boxShadow: [
              BoxShadow(
                color: _loOf(context).withValues(alpha: 0.2),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(18, 2, 18, 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.keyboard_arrow_up_rounded,
                size: 17,
                color: _accentOf(context),
              ),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: _mutedOf(context).withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _MobileSheetHeading extends StatelessWidget {
  const _MobileSheetHeading({
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineSmall?.copyWith(
                  // The moulded sheet is always dark, so these cannot follow a
                  // light-mode theme colour.
                  color: _inkOf(context),
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: _mutedOf(context),
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 10), trailing!],
      ],
    );
  }
}

class _MobileCountChip extends StatelessWidget {
  const _MobileCountChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return _NeuSurface(
      radius: 16,
      depth: 5,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: _accentOf(context)),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: _inkOf(context),
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileRoundButton extends StatelessWidget {
  const _MobileRoundButton({
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.badgeCount,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    final badge = badgeCount ?? 0;
    final enabled = onPressed != null;
    return Tooltip(
      message: tooltip ?? '',
      child: _NeuSurface(
        radius: 27,
        depth: 6,
        onTap: onPressed,
        padding: const EdgeInsets.all(13),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              icon,
              size: 24,
              color: enabled
                  ? _inkOf(context)
                  : _mutedOf(context).withValues(alpha: 0.6),
            ),
            if (badge > 0)
              Positioned(
                right: -4,
                top: -4,
                child: Badge.count(
                  count: badge,
                  backgroundColor: _accentOf(context),
                  textColor: _onAccentOf(context),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The unread-alerts key. The map stages and the overview header all show it,
/// so the number a person is looking at is the same wherever they are, and it
/// opens the same inbox every time.
class _NotificationBell extends StatelessWidget {
  const _NotificationBell({required this.unreadCount, required this.onTap});

  final int unreadCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: unreadCount == 0 ? 'Alerts' : 'Alerts ($unreadCount unread)',
      child: _IoCard(
        radius: 24,
        onTap: onTap,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Icon(
                unreadCount == 0
                    ? Icons.notifications_none
                    : Icons.notifications,
                size: 22,
                color: _inkOf(context),
              ),
              if (unreadCount > 0)
                Positioned(
                  // Inside the outline, not hanging off it: this card is a
                  // circle and it clips to that circle, so a badge placed past
                  // the corner lost its own rim and the number ended up
                  // standing in the middle of the bell.
                  right: 7,
                  top: 7,
                  child: _CountFlag(count: unreadCount, tone: _kStateAlert),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The count that rides on the rim of an icon: a pill at least as wide as it is
/// tall, so one digit reads as a dot and three read as a number, capped at 99+.
/// Material's own Badge is measured against the widget it labels and then
/// clipped by that widget's rounded outline, which is what buried these numbers
/// inside the bell they were meant to sit beside.
class _CountFlag extends StatelessWidget {
  const _CountFlag({required this.count, required this.tone});

  final int count;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tone,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: _raisedOf(context), width: 1.5),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          height: 1.15,
        ),
      ),
    );
  }
}

class _MobileTopPill extends StatelessWidget {
  const _MobileTopPill({required this.icon, required this.text, this.accent});

  final IconData icon;
  final String text;

  /// Null means "the app accent"; the callers that report state pass their own.
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    return _NeuSurface(
      radius: 26,
      depth: 8,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: accent ?? _accentOf(context)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _inkOf(context),
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileProgressBar extends StatelessWidget {
  const _MobileProgressBar({
    required this.steps,
    this.horizontal = false,
    this.compact = false,
    this.footer,
  });

  final List<(String, bool)> steps;
  final bool horizontal;
  final bool compact;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    if (horizontal) {
      if (steps.isEmpty) return const SizedBox.shrink();
      final firstIncomplete = steps.indexWhere((step) => !step.$2);
      final currentIndex = firstIncomplete < 0
          ? steps.length - 1
          : firstIncomplete;
      final allComplete = steps.every((step) => step.$2);
      return Container(
        padding: compact
            ? const EdgeInsets.fromLTRB(8, 6, 8, 6)
            : const EdgeInsets.fromLTRB(12, 10, 12, 9),
        decoration: BoxDecoration(
          color: _raisedOf(context),
          borderRadius: BorderRadius.circular(compact ? 11 : 14),
          border: Border.all(color: _hairlineOf(context)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'RIDE PROGRESS',
                    style: TextStyle(
                      color: _mutedOf(context),
                      fontSize: compact ? 7 : 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                Text(
                  allComplete
                      ? 'All steps complete'
                      : 'Current: ${steps[currentIndex].$1}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                  style: TextStyle(
                    color: _accentOf(context),
                    fontSize: compact ? 8 : 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            SizedBox(height: compact ? 5 : 10),
            SizedBox(
              height: compact ? 19 : 24,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final sideInset = constraints.maxWidth / (steps.length * 2);
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        left: sideInset,
                        right: sideInset,
                        child: Row(
                          children: [
                            for (
                              var index = 0;
                              index < steps.length - 1;
                              index++
                            )
                              Expanded(
                                child: Container(
                                  height: 2,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                  ),
                                  color: steps[index].$2
                                      ? _accentOf(context)
                                      : _hairlineOf(context),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          for (var index = 0; index < steps.length; index++)
                            Expanded(
                              child: Center(
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  width: compact ? 17 : 22,
                                  height: compact ? 17 : 22,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: steps[index].$2
                                        ? _accentOf(context)
                                        : _surfaceOf(context),
                                    border: Border.all(
                                      color:
                                          steps[index].$2 ||
                                              index == currentIndex
                                          ? _accentOf(context)
                                          : _mutedOf(context)
                                                .withValues(alpha: 0.45),
                                      width:
                                          index == currentIndex &&
                                              !steps[index].$2
                                          ? 2
                                          : 1,
                                    ),
                                  ),
                                  child: Center(
                                    child: steps[index].$2
                                        ? Icon(
                                            Icons.check_rounded,
                                            size: compact ? 11 : 14,
                                            color: _onAccentOf(context),
                                          )
                                        : Text(
                                            '${index + 1}',
                                            style: TextStyle(
                                              color: index == currentIndex
                                                  ? _accentOf(context)
                                                  : _mutedOf(context),
                                              fontSize: compact ? 8 : 10,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
            if (!compact) ...[
              const SizedBox(height: 5),
              Row(
                children: [
                  for (var index = 0; index < steps.length; index++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Text(
                          steps[index].$1,
                          maxLines: 1,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: steps[index].$2 || index == currentIndex
                                ? _inkOf(context)
                                : _mutedOf(context),
                            fontSize: 10,
                            fontWeight: index == currentIndex
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
            if (footer case final footer?) ...[
              SizedBox(height: compact ? 2 : 6),
              footer,
            ],
          ],
        ),
      );
    }

    // Steps run top-to-bottom so the tracker reads as a sidebar on the left
    // edge of the map instead of a strip across it. The dashboards own the
    // placement; this only sizes itself to its content.
    return _NeuSurface(
      radius: 20,
      depth: 6,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var index = 0; index < steps.length; index++) ...[
            if (index > 0)
              Container(
                // 7 keeps this 2px rail under the centre of the dot above it.
                width: 2,
                height: 8,
                margin: const EdgeInsets.only(left: 7),
                color: steps[index].$2 || steps[index - 1].$2
                    ? _accentOf(context)
                    : _raisedOf(context),
              ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  // A reached step is a raised blue key; an unreached one sits
                  // in the surface like a key that has not been pressed yet.
                  child: _NeuSurface(
                    radius: 8,
                    depth: 2,
                    pressed: !steps[index].$2,
                    base: steps[index].$2 ? _accentOf(context) : null,
                    child: Center(
                      child: Icon(
                        steps[index].$2 ? Icons.check : Icons.circle,
                        size: steps[index].$2 ? 9 : 4,
                        color: steps[index].$2
                            ? _onAccentOf(context)
                            : _mutedOf(context),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  steps[index].$1,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: steps[index].$2
                        ? _inkOf(context)
                        : _mutedOf(context),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _MobilePrimaryAction extends StatelessWidget {
  const _MobilePrimaryAction({
    Key? key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.busy = false,
    this.tone,
    this.compact = false,
    this.actionHeight,
  }) : actionKey = key;

  final Key? actionKey;
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool busy;
  final Color? tone;
  final bool compact;
  final double? actionHeight;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !busy;
    final actionTone = tone ?? _accentOf(context);
    final actionForeground = tone == null
        ? _onAccentOf(context)
        : _contrastInkFor(actionTone);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: actionTone.withValues(alpha: 0.28),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ]
            : null,
      ),
      child: _IoCard(
        radius: 15,
        fill: enabled ? actionTone : _tintOf(context, _mutedOf(context)),
        edge: enabled ? Colors.transparent : _hairlineOf(context),
        onTap: enabled ? onPressed : null,
        child: SizedBox(
          key: actionKey,
          height: actionHeight ?? (compact ? 36 : 52),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (busy)
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: actionForeground,
                  ),
                )
              else
                Icon(
                  icon,
                  size: compact ? 17 : 22,
                  color: enabled ? actionForeground : _mutedOf(context),
                ),
              SizedBox(width: compact ? 7 : 10),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: compact ? 13 : 15.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.1,
                    color: enabled ? actionForeground : _mutedOf(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The popup an admin's movement on this account's points raises. The inbox row
/// already spells out the amount, the reason and where the balance landed, so
/// the card shows that sentence rather than picking it apart again — and it
/// keeps the shape of the ride outcome card, so the app only interrupts one way.
class _PointsNoticeDialog extends StatelessWidget {
  const _PointsNoticeDialog({
    required this.notification,
    required this.balance,
    this.onStop,
  });

  final Map<String, dynamic> notification;
  final String balance;

  /// Called when the user taps Done so the caller can silence the notice cue.
  final VoidCallback? onStop;

  @override
  Widget build(BuildContext context) {
    final title =
        notification['title'] is String &&
            (notification['title'] as String).trim().isNotEmpty
        ? (notification['title'] as String).trim()
        : 'Points updated';
    final message = notification['message'] is String
        ? (notification['message'] as String).trim()
        : '';
    final owing = (double.tryParse(balance) ?? 0) < 0;
    final tone = owing ? _kStateAlert : _kStateVehicle;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Container(
        width: min(360, MediaQuery.sizeOf(context).width - 56),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        decoration: BoxDecoration(
          color: _raisedOf(context),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: _hairlineOf(context)),
          boxShadow: [
            BoxShadow(
              color: _loOf(context).withValues(alpha: 0.45),
              blurRadius: 32,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [tone.withValues(alpha: 0.86), tone],
                      stops: const [0.0, 0.72],
                    ),
                  ),
                  child: Icon(
                    owing ? Icons.trending_down : Icons.co_present_rounded,
                    size: 24,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: _inkOf(context),
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            if (message.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                message,
                style: TextStyle(
                  color: _mutedOf(context),
                  fontSize: 13.5,
                  height: 1.45,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: _surfaceOf(context),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _hairlineOf(context)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Your balance',
                      style: TextStyle(
                        color: _mutedOf(context),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '$balance pts',
                    style: TextStyle(
                      color: owing ? _kStateAlert : _accentOf(context),
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  onStop?.call();
                  Navigator.pop(context);
                },
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  backgroundColor: _accentOf(context),
                  foregroundColor: _onAccentOf(context),
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The end-of-trip confirmation, in the shape asked for: a card with the badge
/// sitting inside it under a burst of confetti, a status pill, the facts of the
/// trip, and one Done key. Both roles get the same card for both outcomes —
/// green check and SUCCESSFUL for a ride that ran, alert red and a cross with
/// CANCELLED for one that did not, and no confetti over a trip that never went
/// anywhere. Only the row that names the other party and the line that says who
/// closed the ride change.
///
/// Fare and payment are deliberately absent — `rides` records no price, so a
/// figure here would be invented rather than reported.
class _ScheduledRideReminderDialog extends StatefulWidget {
  const _ScheduledRideReminderDialog({
    required this.pickupTime,
    required this.name,
    required this.pickupLabel,
    required this.destinationLabel,
    required this.onDone,
    required this.muted,
    required this.onMuteChanged,
  });

  final DateTime pickupTime;
  final String name;
  final String pickupLabel;
  final String destinationLabel;
  final VoidCallback onDone;
  final bool muted;
  final ValueChanged<bool> onMuteChanged;

  @override
  State<_ScheduledRideReminderDialog> createState() =>
      _ScheduledRideReminderDialogState();
}

class _ScheduledRideReminderDialogState
    extends State<_ScheduledRideReminderDialog> {
  late Duration _remaining;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remaining = widget.pickupTime.difference(DateTime.now().toUtc());
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final next = widget.pickupTime.difference(DateTime.now().toUtc());
      if (!mounted) return;
      setState(() => _remaining = next.isNegative ? Duration.zero : next);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalSeconds = _remaining.inSeconds;
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Container(
        width: min(390, MediaQuery.sizeOf(context).width - 48),
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
        decoration: BoxDecoration(
          color: _raisedOf(context),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: _hairlineOf(context)),
          boxShadow: [
            BoxShadow(
              color: _loOf(context).withValues(alpha: 0.45),
              blurRadius: 32,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 74,
              height: 74,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _kStateWaiting,
                boxShadow: [
                  BoxShadow(
                    color: _kStateWaiting.withValues(alpha: 0.28),
                    blurRadius: 18,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Text(
                '$minutes:${seconds.toString().padLeft(2, '0')}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Scheduled ride starts soon',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _inkOf(context),
                fontSize: 21,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'You have 2 minutes with ${widget.name}',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _mutedOf(context),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _surfaceOf(context),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _hairlineOf(context)),
              ),
              child: Column(
                children: [
                  _ScheduledRideRouteRow(
                    icon: Icons.trip_origin,
                    label: 'Pickup',
                    value: widget.pickupLabel,
                  ),
                  const SizedBox(height: 10),
                  _ScheduledRideRouteRow(
                    icon: Icons.flag_rounded,
                    label: 'Destination',
                    value: widget.destinationLabel,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              key: const ValueKey('scheduled-ride-reminder-mute'),
              onPressed: () => widget.onMuteChanged(!widget.muted),
              icon: Icon(
                widget.muted
                    ? Icons.volume_off_rounded
                    : Icons.volume_up_rounded,
                size: 19,
              ),
              label: Text(widget.muted ? 'Reminder muted' : 'Mute reminder'),
            ),
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                key: const ValueKey('scheduled-ride-reminder-done'),
                onPressed: () {
                  widget.onDone();
                  Navigator.of(context).pop();
                },
                style: FilledButton.styleFrom(
                  backgroundColor: _accentOf(context),
                  foregroundColor: _onAccentOf(context),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Got it',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScheduledRideConfirmationDialog extends StatelessWidget {
  const _ScheduledRideConfirmationDialog({
    required this.riderName,
    required this.pickupLabel,
    required this.destinationLabel,
    required this.pickupTime,
    this.confirmedForRider = false,
  });

  final String riderName;
  final String pickupLabel;
  final String destinationLabel;
  final DateTime pickupTime;
  final bool confirmedForRider;

  @override
  Widget build(BuildContext context) {
    final localTime = pickupTime.toLocal();
    final date = MaterialLocalizations.of(context).formatFullDate(localTime);
    final time = TimeOfDay.fromDateTime(localTime).format(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Container(
        width: min(390, MediaQuery.sizeOf(context).width - 48),
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
        decoration: BoxDecoration(
          color: _raisedOf(context),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: _hairlineOf(context)),
          boxShadow: [
            BoxShadow(
              color: _loOf(context).withValues(alpha: 0.45),
              blurRadius: 32,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _kStateVehicle,
                boxShadow: [
                  BoxShadow(
                    color: _kStateVehicle.withValues(alpha: 0.28),
                    blurRadius: 18,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 42,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              confirmedForRider ? 'Ride accepted' : 'Ride scheduled',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _inkOf(context),
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              confirmedForRider
                  ? '$riderName booked this scheduled ride'
                  : '$riderName will pick you up',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _mutedOf(context),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _surfaceOf(context),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _hairlineOf(context)),
              ),
              child: Column(
                children: [
                  _ScheduledRideInfoRow(
                    icon: Icons.calendar_month_rounded,
                    label: date,
                  ),
                  const SizedBox(height: 10),
                  _ScheduledRideInfoRow(
                    icon: Icons.schedule_rounded,
                    label: time,
                  ),
                  const SizedBox(height: 12),
                  Divider(height: 1, color: _hairlineOf(context)),
                  const SizedBox(height: 12),
                  _ScheduledRideRouteRow(
                    icon: Icons.trip_origin,
                    label: 'Pickup',
                    value: pickupLabel,
                  ),
                  const SizedBox(height: 10),
                  _ScheduledRideRouteRow(
                    icon: Icons.flag_rounded,
                    label: 'Destination',
                    value: destinationLabel,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                key: const ValueKey('scheduled-ride-confirmation-done'),
                onPressed: () => Navigator.of(context).pop(),
                style: FilledButton.styleFrom(
                  backgroundColor: _accentOf(context),
                  foregroundColor: _onAccentOf(context),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Done',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScheduledRideInfoRow extends StatelessWidget {
  const _ScheduledRideInfoRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 19, color: _accentOf(context)),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          label,
          style: TextStyle(
            color: _inkOf(context),
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}

class _ScheduledRideRouteRow extends StatelessWidget {
  const _ScheduledRideRouteRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 18, color: _accentOf(context)),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: _mutedOf(context),
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _inkOf(context),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _RideOutcomeDialog extends StatefulWidget {
  const _RideOutcomeDialog({
    required this.ride,
    required this.role,
    required this.cancelled,
    this.cancelledByMe,
    this.onStop,
  });

  final Map<String, dynamic> ride;
  final String role;

  /// Which way the trip ended. A completion gets the confetti and the green
  /// check; a cancelled ride gets the same card in the alert red with a cross
  /// and no confetti — throwing party paper over a trip that never ran is the
  /// wrong signal, and the shape staying identical is the right one.
  final bool cancelled;

  /// Whether this account is the one that cancelled. The popup has to say
  /// something, and only the history row says who. Null means the record does
  /// not say, which is what a trip closed before that was kept looks like — and
  /// guessing the other party did it would be blaming the wrong person.
  final bool? cancelledByMe;

  /// Called when Done is tapped so the caller can silence the notice cue.
  final VoidCallback? onStop;

  @override
  State<_RideOutcomeDialog> createState() => _RideOutcomeDialogState();
}

class _RideOutcomeDialogState extends State<_RideOutcomeDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _fullName(Object? first, Object? last) =>
      '${first is String ? first : ''} ${last is String ? last : ''}'.trim();

  String _firstName(Object? name) => name is String ? name.trim() : '';

  @override
  Widget build(BuildContext context) {
    final ride = widget.ride;
    final cancelled = widget.cancelled;
    final forCommuter = widget.role == 'CLB';
    // Green for a trip that ran, the same alert red the Cancel button and the
    // rest of the app already use for a ride that did not.
    final tone = cancelled ? _kStateAlert : _kStateVehicle;
    final counterparty = forCommuter
        ? _fullName(ride['rider_first_name'], ride['rider_last_name'])
        : _fullName(ride['commuter_first_name'], ride['commuter_last_name']);
    final canceller = forCommuter
        ? _firstName(ride['rider_first_name'])
        : _firstName(ride['commuter_first_name']);
    final pickup = ride['pickup_label'] is String
        ? (ride['pickup_label'] as String).trim()
        : '';
    final destination = ride['destination_label'] is String
        ? (ride['destination_label'] as String).trim()
        : '';
    final headline = cancelled ? 'Ride Cancelled' : 'Ride Completed!';
    final String subtitle;
    if (!cancelled) {
      subtitle = forCommuter
          ? "You've arrived safely."
          : 'Passenger dropped off safely.';
    } else if (widget.cancelledByMe == true) {
      subtitle = 'You cancelled this ride.';
    } else if (widget.cancelledByMe == false && canceller.isNotEmpty) {
      subtitle = '$canceller cancelled the ride.';
    } else {
      // Either the record does not say who closed the trip, or the name it
      // would blame is missing, so it says what happened and leaves the who
      // out rather than pointing at the wrong person.
      subtitle = 'The ride was cancelled.';
    }

    // Every animated piece is read inside the builder. Handing the card to
    // AnimatedBuilder as `child` caches that subtree, so the confetti and the
    // badge kept the value of the very first frame — which is why the confetti
    // never appeared and the check looked half-sized.
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final open = Curves.easeOutCubic.transform((t * 2.4).clamp(0.0, 1.0));
        return Opacity(
          opacity: open,
          child: Transform.scale(
            scale: 0.94 + 0.06 * open,
            child: Dialog(
              backgroundColor: Colors.transparent,
              elevation: 0,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 32,
              ),
              child: Container(
                width: min(360, MediaQuery.sizeOf(context).width - 56),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
                decoration: BoxDecoration(
                  color: _raisedOf(context),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: _loOf(context).withValues(alpha: 0.5),
                      blurRadius: 32,
                      offset: const Offset(0, 16),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 112,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (!cancelled)
                            Positioned.fill(
                              child: IgnorePointer(
                                child: CustomPaint(
                                  painter: _RideConfettiPainter(
                                    progress: t,
                                    colors: <Color>[
                                      tone,
                                      _accentOf(context),
                                      const Color(0xFFFFC857),
                                      const Color(0xFF7BC96F),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          _badge(context, t, tone),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      headline,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _inkOf(context),
                        fontSize: 22,
                        letterSpacing: -0.3,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _mutedOf(context),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _statusPill(context, tone, cancelled),
                    const SizedBox(height: 14),
                    Container(height: 1, color: _surfaceOf(context)),
                    const SizedBox(height: 4),
                    // Short windows and landscape phones used to clip the card.
                    // The badge, the headline and the Done key stay put; only the
                    // facts of the trip give way to a scroll.
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (counterparty.isNotEmpty)
                              _row(
                                context,
                                icon: Icons.person_outline,
                                label: forCommuter ? 'Rider' : 'Passenger',
                                value: counterparty,
                              ),
                            if (pickup.isNotEmpty)
                              _row(
                                context,
                                icon: Icons.trip_origin,
                                label: 'Pickup',
                                value: pickup,
                              ),
                            if (destination.isNotEmpty)
                              _row(
                                context,
                                icon: Icons.place_outlined,
                                label: 'Destination',
                                value: destination,
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _doneButton(context),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _badge(BuildContext context, double t, Color tone) {
    final pop = Curves.easeOutBack.transform((t * 1.9).clamp(0.0, 1.0));
    return Transform.scale(
      scale: 0.68 + 0.32 * pop,
      child: Container(
        width: 100,
        height: 100,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: tone.withValues(alpha: 0.14),
        ),
        child: Container(
          width: 78,
          height: 78,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [tone.withValues(alpha: 0.86), tone],
              stops: const [0.0, 0.72],
            ),
            boxShadow: [
              BoxShadow(
                color: tone.withValues(alpha: 0.45),
                blurRadius: 24,
                offset: const Offset(0, 9),
              ),
            ],
          ),
          child: Icon(
            widget.cancelled ? Icons.close : Icons.check,
            size: 44,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _statusPill(BuildContext context, Color tone, bool cancelled) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: tone,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: tone.withValues(alpha: 0.32),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            cancelled ? Icons.cancel : Icons.check_circle,
            size: 14,
            color: Colors.white,
          ),
          const SizedBox(width: 6),
          Text(
            cancelled ? 'CANCELLED' : 'SUCCESSFUL',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.7,
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _accentOf(context).withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 17, color: _accentOf(context)),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 92,
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                label,
                style: TextStyle(
                  color: _inkOf(context),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                value,
                maxLines: 2,
                textAlign: TextAlign.right,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _inkOf(context),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _doneButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: () {
          widget.onStop?.call();
          Navigator.pop(context);
        },
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          backgroundColor: _accentOf(context),
          foregroundColor: _onAccentOf(context),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        child: const Text('Done'),
      ),
    );
  }
}

/// Confetti that pops in, settles, and stays. A fade-out left the top of the
/// card blank a second later, which is where the decoration is supposed to be,
/// and a looping animation would keep the whole dashboard repainting while the
/// card sits closed.
class _RideConfettiPainter extends CustomPainter {
  const _RideConfettiPainter({required this.progress, required this.colors});

  final double progress;
  final List<Color> colors;

  /// Normalised positions across the square the card reserves for the badge.
  /// Nothing sits in the middle band: that is where the check lands.
  static const List<Offset> _seeds = <Offset>[
    Offset(0.04, 0.18),
    Offset(0.11, 0.46),
    Offset(0.19, 0.26),
    Offset(0.27, 0.66),
    Offset(0.08, 0.76),
    Offset(0.22, 0.90),
    Offset(0.15, 0.05),
    Offset(0.85, 0.07),
    Offset(0.93, 0.34),
    Offset(0.80, 0.44),
    Offset(0.88, 0.66),
    Offset(0.76, 0.80),
    Offset(0.95, 0.88),
    Offset(0.42, 0.02),
    Offset(0.58, 0.03),
    Offset(0.50, 0.96),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.clamp(0.0, 1.0);
    final appear = Curves.easeOutBack.transform((t * 2.4).clamp(0.0, 1.0));
    final drift = Curves.easeOutCubic.transform(
      ((t - 0.2) / 0.8).clamp(0.0, 1.0),
    );
    for (var i = 0; i < _seeds.length; i++) {
      final seed = _seeds[i];
      canvas.save();
      canvas.translate(
        seed.dx * size.width,
        (seed.dy + 0.08 * drift) * size.height,
      );
      canvas.rotate(seed.dy * 4 + drift * (i.isEven ? 1.1 : -1.1));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: 9, height: 4.5),
          const Radius.circular(1.5),
        ),
        Paint()
          ..color = colors[i % colors.length].withValues(
            alpha: (appear * 0.92).clamp(0.0, 1.0),
          ),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_RideConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.colors != colors;
}

class _MobileInfoCard extends StatelessWidget {
  const _MobileInfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.accent = false,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool accent;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return _NeuSurface(
      radius: 22,
      depth: accent ? 8 : 6,
      onTap: onTap,
      glow: accent ? _accentOf(context).withValues(alpha: 0.35) : null,
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            height: 40,
            child: _NeuSurface(
              radius: 20,
              depth: 3,
              base: accent ? _accentOf(context) : null,
              child: Center(
                child: Icon(
                  icon,
                  color: accent ? _onAccentOf(context) : _accentOf(context),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: _inkOf(context),
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: _mutedOf(context)),
                ),
              ],
            ),
          ),
          if (trailing != null)
            trailing!
          else if (onTap != null)
            Padding(
              padding: EdgeInsets.only(right: 6),
              child: Icon(Icons.chevron_right, color: _inkOf(context)),
            ),
        ],
      ),
    );
  }
}

class _MobileErrorBanner extends StatelessWidget {
  const _MobileErrorBanner(this.message, {this.onDismiss});

  final String message;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    return _NeuSurface(
      radius: 14,
      depth: 6,
      glow: _kStateAlert.withValues(alpha: 0.30),
      padding: const EdgeInsets.fromLTRB(10, 6, 4, 6),
      // Hugs the message instead of filling the row, so a one-line error is a
      // small centred chip. Where the caller gives a tight width (the locating
      // screen) the banner still stretches across it.
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, color: _kStateAlert, size: 16),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              message,
              style: TextStyle(color: _inkOf(context), fontSize: 11),
            ),
          ),
          if (onDismiss != null)
            IconButton(
              tooltip: 'Dismiss',
              onPressed: onDismiss,
              visualDensity: VisualDensity.compact,
              iconSize: 15,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              padding: EdgeInsets.zero,
              icon: Icon(Icons.close, color: _inkOf(context), size: 15),
            ),
        ],
      ),
    );
  }
}

class _MobileNavBar extends StatelessWidget {
  const _MobileNavBar({
    required this.role,
    required this.favoritesVisible,
    required this.selectedIndex,
    required this.unreadMessageCount,
    required this.onSelect,
  });

  final String role;
  final bool favoritesVisible;
  final int selectedIndex;
  final int unreadMessageCount;
  final ValueChanged<int> onSelect;

  /// The tab id is carried along instead of implied by position because the
  /// destinations are shared with the side panel.
  @override
  Widget build(BuildContext context) {
    final isCommuter = role == 'CLB';
    final items =
        <({int id, IconData icon, IconData activeIcon, String label})>[
          (
            id: _kNavMessages,
            icon: Icons.forum_outlined,
            activeIcon: Icons.forum_rounded,
            label: 'Message',
          ),
          (
            id: _kNavLoad,
            icon: Icons.account_balance_wallet_outlined,
            activeIcon: Icons.account_balance_wallet,
            label: isCommuter ? 'Load Balance' : 'Load',
          ),
          (
            id: _kNavOverview,
            icon: Icons.home_outlined,
            activeIcon: Icons.home,
            label: 'Home',
          ),
          if (!isCommuter)
            (
              id: _kNavHistory,
              icon: Icons.history_rounded,
              activeIcon: Icons.history_rounded,
              label: 'Recent Trips',
            ),
          if (isCommuter)
            (
              id: _kNavFavorites,
              icon: Icons.bookmark_outline,
              activeIcon: Icons.bookmark,
              label: 'Favorites',
            ),
          (
            id: _kNavProfile,
            icon: Icons.person_outline,
            activeIcon: Icons.person,
            label: 'Profile',
          ),
        ];
    final effectiveSelectedIndex = favoritesVisible
        ? _kNavFavorites
        : !isCommuter && selectedIndex == _kNavHome
        ? _kNavOverview
        : selectedIndex;

    return Material(
      color: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _raisedOf(context),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white.withValues(alpha: 0.08)
                  : _hairlineOf(context),
            ),
            boxShadow: [
              BoxShadow(
                color: _loOf(context).withValues(alpha: 0.22),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    for (final item in items)
                      Expanded(
                        flex: item.id == effectiveSelectedIndex ? 2 : 1,
                        child: _MobileNavItem(
                          icon: item.icon,
                          activeIcon: item.activeIcon,
                          label: item.label,
                          selected: item.id == effectiveSelectedIndex,
                          badgeCount: item.id == _kNavMessages
                              ? unreadMessageCount
                              : 0,
                          onTap: () => onSelect(item.id),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MobileNavItem extends StatelessWidget {
  const _MobileNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    this.badgeCount = 0,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final int badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accessibleLabel = badgeCount == 0
        ? label
        : '$label, $badgeCount unread message${badgeCount == 1 ? '' : 's'}';
    final accent = _accentOf(context);
    return Semantics(
      button: true,
      selected: selected,
      label: accessibleLabel,
      child: Tooltip(
        message: label,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              height: 42,
              padding: EdgeInsets.symmetric(horizontal: selected ? 14 : 0),
              decoration: BoxDecoration(
                color: selected ? accent : Colors.transparent,
                borderRadius: BorderRadius.circular(22),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: accent.withValues(alpha: 0.30),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  selected
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              activeIcon,
                              size: 19,
                              color: _onAccentOf(context),
                            ),
                            const SizedBox(width: 7),
                            Flexible(
                              child: Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _onAccentOf(context),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.1,
                                ),
                              ),
                            ),
                          ],
                        )
                      : SizedBox(
                          width: 42,
                          child: Icon(icon, size: 21, color: _mutedOf(context)),
                        ),
                  if (badgeCount > 0)
                    Positioned(
                      top: selected ? -5 : 2,
                      right: selected ? -7 : 3,
                      child: _CountFlag(count: badgeCount, tone: _kStateAlert),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One destination inside the left-edge panel: clean card styling carrying
/// the count that used to ride on the bottom bar.
class _DrawerKey extends StatelessWidget {
  const _DrawerKey({
    required this.icon,
    required this.label,
    required this.caption,
    required this.selected,
    required this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final String label;
  final String caption;
  final bool selected;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final accent = _accentOf(context);
    return _IoCard(
      radius: 18,
      fill: selected ? _tintOf(context, accent) : _raisedOf(context),
      edge: selected ? accent.withValues(alpha: 0.45) : _hairlineOf(context),
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Row(
        children: [
          _IoKey(
            icon: icon,
            size: 38,
            solid: selected,
            tone: selected ? accent : _mutedOf(context),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? accent : _inkOf(context),
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _mutedOf(context),
                    fontSize: 11.5,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          if (badge > 0) ...[
            const SizedBox(width: 8),
            Container(
              constraints: const BoxConstraints(minWidth: 22),
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                badge > 9 ? '9+' : '$badge',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _onAccentOf(context),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
            ),
          ] else ...[
            const SizedBox(width: 4),
            _ioChevron(context, tone: selected ? accent : null),
          ],
        ],
      ),
    );
  }
}

class _NotificationsPage extends StatefulWidget {
  const _NotificationsPage({
    required this.messages,
    required this.onMarkAllRead,
  });

  final List<Map<String, dynamic>> messages;
  final Future<void> Function() onMarkAllRead;

  @override
  State<_NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<_NotificationsPage> {
  late final List<Map<String, dynamic>> _messages = List.of(widget.messages);

  @override
  void initState() {
    super.initState();
    unawaited(_markRead());
  }

  Future<void> _markRead() async {
    await widget.onMarkAllRead();
    if (!mounted) return;
    setState(() {
      for (final message in _messages) {
        message['read_at'] = message['read_at'] ?? 'read';
      }
    });
  }

  Color _notificationTone(BuildContext context, String? type) => switch (type) {
    'ride.accepted' => _kStateVehicle,
    'ride.cancelled' || 'ride.rejected' => _kStateAlert,
    'ride.requested' => _accentOf(context),
    _ => _accentOf(context),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: _messages.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: _tintOf(context, _accentOf(context)),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _accentOf(context).withValues(alpha: 0.18),
                        ),
                      ),
                      child: Icon(
                        Icons.notifications_none_rounded,
                        size: 30,
                        color: _accentOf(context),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Nothing new yet.',
                      style: TextStyle(
                        color: _inkOf(context),
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Ride updates and account alerts will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _mutedOf(context),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
              itemCount: _messages.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final message = _messages[index];
                final unread = message['read_at'] == null;
                final type = message['type'] as String?;
                final tone = _notificationTone(context, type);
                return _IoCard(
                  radius: 18,
                  edge: unread
                      ? tone.withValues(alpha: 0.45)
                      : _hairlineOf(context),
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _IoKey(
                        icon: _notificationIcon(type),
                        tone: tone,
                        size: 40,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    message['title'] as String? ??
                                        'Notification',
                                    style: TextStyle(
                                      color: _inkOf(context),
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                if (unread) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: tone,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              message['message'] as String? ?? '',
                              style: TextStyle(
                                color: _mutedOf(context),
                                fontSize: 13,
                                height: 1.38,
                              ),
                            ),
                            if (message['created_at'] is String) ...[
                              const SizedBox(height: 6),
                              Text(
                                message['created_at'] as String,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: _mutedOf(context)
                                      .withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

IconData _notificationIcon(String? type) => switch (type) {
  'ride.accepted' => Icons.local_taxi,
  'ride.cancelled' => Icons.cancel,
  'ride.rejected' => Icons.cancel_outlined,
  'ride.requested' => Icons.notifications_active_outlined,
  _ => Icons.notifications_outlined,
};

class _MobileAccountSheet extends StatelessWidget {
  const _MobileAccountSheet({
    required this.name,
    required this.roleLabel,
    required this.darkMode,
    required this.onToggleTheme,
    required this.onRefresh,
    required this.onNotifications,
    required this.onSignOut,
    this.extras = const [],
  });

  final String name;
  final String roleLabel;
  final bool darkMode;
  final VoidCallback? onToggleTheme;
  final VoidCallback onRefresh;
  final VoidCallback onNotifications;
  final VoidCallback onSignOut;
  final List<Widget> extras;

  @override
  Widget build(BuildContext context) {
    final initial = name.isEmpty ? '?' : name.characters.first.toUpperCase();
    final signOutColor = Theme.of(context).colorScheme.error;
    void closeAnd(VoidCallback action) {
      Navigator.of(context).pop();
      action();
    }

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 2, 16, 16),
        // A plain bottom sheet is only nine-sixteenths of the screen tall, and
        // the plaque plus these keys is taller than that, so the menu scrolls
        // instead of spilling past its own edge.
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The account reads as a plaque pressed into the sheet: it is the
              // one thing in here you look at rather than press.
              _NeuSurface(
                radius: 18,
                depth: 5,
                pressed: true,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 44,
                      height: 44,
                      child: _NeuSurface(
                        radius: 22,
                        depth: 4,
                        base: _accentOf(context),
                        child: Center(
                          child: Text(
                            initial,
                            style: TextStyle(
                              color: _onAccentOf(context),
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name.isEmpty ? 'Welcome' : 'Hello, $name',
                            style: TextStyle(
                              color: _inkOf(context),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            roleLabel,
                            style: TextStyle(
                              color: _mutedOf(context),
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (extras.isNotEmpty) ...[...extras, const SizedBox(height: 10)],
              _MobileMenuKey(
                icon: Icons.refresh,
                title: 'Refresh',
                onTap: () => closeAnd(onRefresh),
              ),
              const SizedBox(height: 10),
              _MobileMenuKey(
                icon: Icons.notifications_outlined,
                title: 'Notifications',
                onTap: () => closeAnd(onNotifications),
              ),
              const SizedBox(height: 10),
              _MobileMenuKey(
                icon: darkMode
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                leading: _ThemeModeLottie(darkMode: darkMode),
                title: darkMode
                    ? 'Switch to light mode'
                    : 'Switch to dark mode',
                onTap: onToggleTheme == null
                    ? null
                    : () => closeAnd(onToggleTheme!),
              ),
              const SizedBox(height: 10),
              _MobileMenuKey(
                icon: Icons.logout,
                title: 'Sign out',
                color: signOutColor,
                onTap: () => closeAnd(onSignOut),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One action in a dashboard sheet, moulded as its own key. A row of these
/// reads as a control panel; a ListTile list reads as a menu from another app.
class _MobileMenuKey extends StatelessWidget {
  const _MobileMenuKey({
    required this.icon,
    required this.title,
    required this.onTap,
    this.leading,
    this.subtitle,
    this.color,
  });

  final IconData icon;
  final String title;
  final Widget? leading;
  final String? subtitle;

  /// Null means "the sheet's own ink"; destructive actions pass a colour.
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? _inkOf(context);
    final row = Row(
      children: [
        SizedBox(
          width: 32,
          height: 32,
          child: _NeuSurface(
            radius: 11,
            depth: 3,
            pressed: true,
            child: Center(child: leading ?? Icon(icon, size: 17, color: tint)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: tint,
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                ),
              ),
              if (subtitle case final hint?) ...[
                const SizedBox(height: 2),
                Text(
                  hint,
                  style: TextStyle(color: _mutedOf(context), fontSize: 12),
                ),
              ],
            ],
          ),
        ),
      ],
    );
    return _NeuSurface(
      radius: 16,
      depth: 5,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      child: Opacity(
        // A key with nothing behind it is still legible, just clearly not live.
        opacity: onTap == null ? 0.45 : 1,
        child: row,
      ),
    );
  }
}

/// Where a Rider or Commuter lets the ride conversation sit on the map beside
/// them instead of waiting in the Messages tab. Both profile pages show the
/// same card, so the wording and the storage key stay in one place.
/// Follows local time by default; a manual switch lasts until the next
/// day/night boundary.
class _ThemePreference extends StatelessWidget {
  const _ThemePreference({
    required this.darkMode,
    required this.onChanged,
    this.locale = 'en',
  });

  final bool darkMode;
  final String locale;

  /// Null means this screen cannot change the running theme; the switch shows
  /// the current mode but stays inert.
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) => _IoCard(
    radius: 18,
    padding: EdgeInsets.zero,
    child: SwitchListTile(
      value: darkMode,
      onChanged: onChanged == null ? null : (_) => onChanged!(),
      secondary: _ThemeModeLottie(darkMode: darkMode),
      title: Text(
        darkMode ? _tr(locale, 'dark_mode') : _tr(locale, 'light_mode'),
      ),
      subtitle: Text(
        onChanged == null
            ? 'Appearance cannot be changed on this device.'
            : _tr(locale, 'dark_mode_subtitle'),
        style: TextStyle(color: _mutedOf(context)),
      ),
    ),
  );
}

class _ThemeModeLottie extends StatefulWidget {
  const _ThemeModeLottie({required this.darkMode});

  final bool darkMode;

  @override
  State<_ThemeModeLottie> createState() => _ThemeModeLottieState();
}

class _ThemeModeLottieState extends State<_ThemeModeLottie>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void didUpdateWidget(_ThemeModeLottie oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.darkMode != widget.darkMode && _loaded) {
      _controller.animateTo(
        widget.darkMode ? 0 : 1,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 40,
    height: 40,
    child: Lottie.asset(
      'assets/theme-mode.lottie',
      key: const ValueKey('theme-mode-animation'),
      controller: _controller,
      fit: BoxFit.contain,
      onLoaded: (composition) {
        if (!_loaded) {
          _controller.duration = composition.duration;
          _controller.value = widget.darkMode ? 0 : 1;
          _loaded = true;
        }
      },
    ),
  );
}

class _MapChatPreference extends StatelessWidget {
  const _MapChatPreference({
    required this.enabled,
    required this.onChanged,
    this.locale = 'en',
  });

  final bool enabled;
  final String locale;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => _IoCard(
    radius: 18,
    padding: EdgeInsets.zero,
    child: SwitchListTile(
      value: onChanged == null ? false : enabled,
      onChanged: onChanged,
      secondary: Icon(
        enabled ? Icons.chat_bubble : Icons.chat_bubble_outline,
        color: _accentOf(context),
      ),
      title: Text(_tr(locale, 'chat_on_map')),
      subtitle: Text(
        onChanged == null
            ? 'Preferences cannot be saved on this device.'
            : _tr(locale, 'chat_on_map_subtitle'),
        style: TextStyle(color: _mutedOf(context)),
      ),
    ),
  );
}

/// The tone a Rider hears while a ride request waits for an answer. The
/// built-in list is whatever audio files are sitting in the server's ringtones
/// folder, so dropping one in there offers it to every Rider with no rebuild;
/// the upload row is this Rider's own clip. Choosing saves on the spot, the same
/// way the profile photo does.
class _RingtonePickerSheet extends StatefulWidget {
  const _RingtonePickerSheet({
    required this.api,
    required this.player,
    required this.initialPath,
    required this.onSelected,
  });

  final IbsRideApi api;
  final RideRingtonePlayer player;
  final String? initialPath;
  final ValueChanged<String?> onSelected;

  @override
  State<_RingtonePickerSheet> createState() => _RingtonePickerSheetState();
}

class _RingtonePickerSheetState extends State<_RingtonePickerSheet> {
  List<RideRingtoneChoice> _builtins = const [];
  String? _selected;
  String? _uploadPath;
  bool _loading = true;
  bool _saving = false;
  String? _error;
  String? _success;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialPath;
    unawaited(_load());
  }

  String _url(String path) => ringtoneUrl(widget.api.baseUrl, path);

  Future<void> _load() async {
    try {
      final options = await widget.api.ringtoneOptions();
      if (!mounted) return;
      setState(() {
        _builtins = options.builtins;
        _uploadPath = options.uploadPath;
        _selected = options.selected;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _loading = false;
        });
      }
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _error = 'Could not load the tones. Try again.';
          _loading = false;
        });
      }
    }
  }

  Future<void> _select(String? path) async {
    if (_saving || path == _selected) return;
    setState(() {
      _selected = path;
      _error = null;
      _success = null;
    });
  }

  Future<void> _saveSelection() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
      _success = null;
    });
    try {
      final saved = await widget.api.setRiderRingtone(_selected);
      if (!mounted) return;
      setState(() {
        _selected = saved;
        _success = 'Ringtone saved successfully.';
      });
      widget.onSelected(saved);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on TimeoutException {
      if (mounted) {
        setState(() => _error = 'The ringtone could not be saved. Try again.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _upload() async {
    if (_saving) return;
    final PlatformFile? picked;
    final Uint8List bytes;
    try {
      picked = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: _kRingtoneExtensions,
      );
      // No file means the Rider backed out, which is not a failure to report.
      if (picked == null) return;
      bytes = await picked.readAsBytes();
    } on PlatformException {
      if (mounted) {
        setState(() => _error = 'Could not choose that audio file. Try again.');
      }
      return;
    }
    if (bytes.lengthInBytes > _kRingtoneMaxBytes) {
      if (mounted) {
        setState(
          () => _error = 'Choose an audio file that is 2 MB or smaller.',
        );
      }
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await widget.api.uploadRiderRingtone(bytes);
      if (!mounted) return;
      setState(() {
        _selected = saved;
        _uploadPath = saved;
      });
      widget.onSelected(saved);
      // Hear it straight away, so a wrong clip is obvious while they are still
      // looking at the picker.
      if (saved != null) unawaited(widget.player.preview(_url(saved)));
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on TimeoutException {
      if (mounted) setState(() => _error = 'The upload timed out. Try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _size(int bytes) {
    if (bytes <= 0) return '';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Widget _tile({
    required String title,
    required IconData icon,
    String? subtitle,
    String? path,
  }) {
    final isSelected = _selected == path;
    return ListTile(
      enabled: !_saving,
      leading: path == null
          ? Icon(icon, color: _mutedOf(context))
          : IconButton(
              icon: const Icon(Icons.play_arrow),
              tooltip: 'Preview $title',
              onPressed: () => unawaited(widget.player.preview(_url(path))),
            ),
      title: Text(
        title,
        style: TextStyle(fontWeight: isSelected ? FontWeight.w700 : null),
      ),
      subtitle: subtitle == null || subtitle.isEmpty
          ? null
          : Text(subtitle, style: TextStyle(color: _mutedOf(context))),
      trailing: Icon(
        isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
        color: isSelected ? _accentOf(context) : _mutedOf(context),
      ),
      onTap: () => unawaited(_select(path)),
    );
  }

  Widget _sectionLabel(String text) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 2),
    child: Text(
      text,
      style: TextStyle(
        fontWeight: FontWeight.w700,
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 2),
              child: Text(
                'Ride request ringtone',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
              child: Text(
                'Rings while a Passenger\'s request is waiting for you to answer.',
                style: TextStyle(color: theme.hintColor),
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                child: Text(
                  _error!,
                  style: TextStyle(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            if (_success != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                child: Text(
                  _success!,
                  style: TextStyle(
                    color: _kStateVehicle,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(28),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    _tile(
                      title: 'Silent',
                      subtitle:
                          'No tone - the request still appears on screen.',
                      icon: Icons.notifications_off_outlined,
                      path: null,
                    ),
                    _sectionLabel('Built-in tones'),
                    if (_builtins.isEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
                        child: Text(
                          'No tones are on the server yet. Audio files placed '
                          'in the ringtones folder appear here automatically.',
                          style: TextStyle(color: theme.hintColor),
                        ),
                      )
                    else
                      for (final tone in _builtins)
                        _tile(
                          title: tone.label.isEmpty
                              ? tone.path.split('/').last
                              : tone.label,
                          subtitle: _size(tone.bytes),
                          icon: Icons.music_note,
                          path: tone.path,
                        ),
                    if (_uploadPath != null) ...[
                      _sectionLabel('Your own tone'),
                      _tile(
                        title: 'Uploaded clip',
                        subtitle: _selected == _uploadPath
                            ? 'Selected.'
                            : 'The last file you uploaded.',
                        icon: Icons.audiotrack,
                        path: _uploadPath,
                      ),
                    ],
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _saving ? null : _upload,
                          icon: const Icon(Icons.upload_file),
                          label: Text(
                            _uploadPath == null
                                ? 'Upload an audio file'
                                : 'Replace your audio file',
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _saving ? null : _saveSelection,
                          child: _saving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Save'),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                      child: Text(
                        'MP3, M4A, WAV, OGG or WebM, 2 MB or smaller.',
                        style: TextStyle(color: theme.hintColor, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

typedef _ActiveRidePreviewMapBuilder = Widget Function(
  _DashboardMapController controller,
  GlobalKey key,
  VoidCallback onMapReady,
);

class _ActiveRideMapPreview extends StatefulWidget {
  const _ActiveRideMapPreview({
    required this.width,
    required this.top,
    required this.status,
    required this.center,
    required this.onTap,
    required this.onClose,
    required this.mapBuilder,
    super.key,
  });

  final double width;
  final double top;
  final String status;
  final LatLng? center;
  final VoidCallback onTap;
  final VoidCallback onClose;
  final _ActiveRidePreviewMapBuilder mapBuilder;

  @override
  State<_ActiveRideMapPreview> createState() => _ActiveRideMapPreviewState();
}

class _ActiveRideMapPreviewState extends State<_ActiveRideMapPreview> {
  final _DashboardMapController _mapController = _DashboardMapController();
  final GlobalKey _mapKey = GlobalKey();
  bool _mapReady = false;
  bool _dismissed = false;
  LatLng? _lastCenter;
  Offset? _position;
  Offset? _dragStartPosition;
  Offset _dragStartOffset = Offset.zero;

  @override
  void didUpdateWidget(covariant _ActiveRideMapPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.center != widget.center) _syncCamera();
  }

  void _onMapReady() {
    _mapReady = true;
    _syncCamera();
  }

  void _syncCamera() {
    final center = widget.center;
    if (!_mapReady || center == null || center == _lastCenter) return;
    _lastCenter = center;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _mapReady) _mapController.move(center, 13);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_dismissed) return const SizedBox.shrink();
    final size = MediaQuery.sizeOf(context);
    final safeTop = MediaQuery.paddingOf(context).top;
    final position =
        _position ?? Offset(size.width - widget.width - 12, widget.top);
    final maxTop = max(safeTop, size.height - 152 - 96);
    final boundedPosition = Offset(
      position.dx.clamp(8.0, max(8.0, size.width - widget.width - 8)),
      position.dy.clamp(safeTop, maxTop),
    );
    if (_position != boundedPosition) _position = boundedPosition;

    return Positioned(
      left: boundedPosition.dx,
      top: boundedPosition.dy,
      width: widget.width,
      height: 152,
      child: Semantics(
        button: true,
        label: '${widget.status}. Drag to move, tap to open active ride map.',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onPanStart: (details) {
            _dragStartPosition = details.globalPosition;
            _dragStartOffset = boundedPosition;
          },
          onPanUpdate: (details) {
            final start = _dragStartPosition;
            if (start == null) return;
            final next = _dragStartOffset + details.globalPosition - start;
            setState(() {
              _position = Offset(
                next.dx.clamp(8.0, max(8.0, size.width - widget.width - 8)),
                next.dy.clamp(safeTop, maxTop),
              );
            });
          },
          onPanEnd: (_) => _dragStartPosition = null,
          onPanCancel: () => _dragStartPosition = null,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              fit: StackFit.expand,
              children: [
                IgnorePointer(
                  child: widget.mapBuilder(
                    _mapController,
                    _mapKey,
                    _onMapReady,
                  ),
                ),
                Positioned(
                  top: 7,
                  left: 7,
                  right: 31,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _surfaceOf(context).withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.16),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      widget.status,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _inkOf(context),
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 3,
                  right: 3,
                  child: Material(
                    color: _surfaceOf(context).withValues(alpha: 0.94),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () {
                        setState(() => _dismissed = true);
                        widget.onClose();
                      },
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(Icons.close_rounded, size: 15),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ConversationInboxPage extends StatefulWidget {
  const ConversationInboxPage({
    required this.api,
    required this.currentUserId,
    required this.active,
    required this.onUnreadChanged,
    this.activeRidePreviewBuilder,
    super.key,
  });

  final IbsRideApi api;
  final int currentUserId;
  final bool active;
  final ValueChanged<int> onUnreadChanged;
  final Widget? Function()? activeRidePreviewBuilder;

  @override
  State<ConversationInboxPage> createState() => _ConversationInboxPageState();
}

class _ConversationInboxPageState extends State<ConversationInboxPage> {
  List<Map<String, dynamic>> _conversations = [];
  Timer? _refreshTimer;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _syncPolling(firstLoad: true);
  }

  @override
  void didUpdateWidget(covariant ConversationInboxPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active)
      _syncPolling(firstLoad: widget.active);
  }

  void _syncPolling({bool firstLoad = false}) {
    if (!widget.active) {
      _refreshTimer?.cancel();
      _refreshTimer = null;
      return;
    }
    if (firstLoad || _refreshTimer == null) {
      unawaited(_loadConversations(silent: !firstLoad));
    }
    _refreshTimer ??= Timer.periodic(
      const Duration(seconds: 10),
      (_) => unawaited(_loadConversations(silent: true)),
    );
  }

  Future<void> _loadConversations({bool silent = false}) async {
    try {
      final conversations = await widget.api.conversations();
      if (!mounted) return;
      setState(() {
        _conversations = conversations;
        _loading = false;
        _error = null;
      });
      widget.onUnreadChanged(
        conversations.fold(
          0,
          (total, thread) => total + _intValue(thread['unread']),
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (!silent) _error = error.message;
      });
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        _loading = false;
        if (!silent) _error = 'Conversations could not be refreshed right now.';
      });
    }
  }

  Future<void> _openConversation(Map<String, dynamic> conversation) async {
    final conversationId = _intValue(conversation['id']);
    if (conversationId <= 0) return;
    final name = conversation['partner_first_name'] is String
        ? (conversation['partner_first_name'] as String).trim()
        : '';
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => RideMessagesPage(
          api: widget.api,
          rideId: null,
          conversationId: conversationId,
          currentUserId: widget.currentUserId,
          title: name.isEmpty ? 'Conversation' : 'Chat with $name',
          emptyMessage: 'This conversation is not available.',
          active: true,
          activeRidePreviewBuilder: widget.activeRidePreviewBuilder,
        ),
      ),
    );
    if (mounted) await _loadConversations();
  }

  String? _photoUrl(Object? path) {
    if (path is! String || path.isEmpty) return null;
    return '${widget.api.baseUrl}/$path';
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Conversations')),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null
        ? Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ErrorMessage(_error!),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => unawaited(_loadConversations()),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try again'),
                  ),
                ],
              ),
            ),
          )
        : _conversations.isEmpty
        ? Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: _tintOf(context, _accentOf(context)),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _accentOf(context).withValues(alpha: 0.18),
                      ),
                    ),
                    child: Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 32,
                      color: _accentOf(context),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No conversations yet',
                    style: TextStyle(
                      color: _inkOf(context),
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Open a nearby Rider or Passenger profile to start negotiating.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _mutedOf(context),
                      fontSize: 13.5,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          )
        : RefreshIndicator(
            onRefresh: _loadConversations,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              itemCount: _conversations.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final conversation = _conversations[index];
                final name = conversation['partner_first_name'] is String
                    ? (conversation['partner_first_name'] as String).trim()
                    : 'User';
                final displayName = name.isEmpty ? 'User' : name;
                final unread = _intValue(conversation['unread']);
                final preview =
                    conversation['last_message'] is String &&
                        (conversation['last_message'] as String)
                            .trim()
                            .isNotEmpty
                    ? (conversation['last_message'] as String).trim()
                    : conversation['last_photo_path'] != null
                    ? 'Photo'
                    : 'Start a negotiation';
                final photo = _photoUrl(conversation['partner_photo_path']);
                return _IoCard(
                  radius: 18,
                  edge: unread > 0
                      ? _accentOf(context).withValues(alpha: 0.42)
                      : _hairlineOf(context),
                  onTap: () => unawaited(_openConversation(conversation)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    key: ValueKey('conversation-${conversation['id']}'),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: unread > 0
                                ? _accentOf(context)
                                : _hairlineOf(context),
                            width: unread > 0 ? 1.8 : 1,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 22,
                          backgroundColor: _tintOf(context, _accentOf(context)),
                          backgroundImage:
                              photo == null ? null : NetworkImage(photo),
                          child: photo == null
                              ? Icon(
                                  Icons.person_outline_rounded,
                                  color: _accentOf(context),
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: _inkOf(context),
                                fontSize: 15,
                                fontWeight: unread > 0
                                    ? FontWeight.w800
                                    : FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              preview,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: unread > 0
                                    ? _inkOf(context)
                                    : _mutedOf(context),
                                fontSize: 13,
                                fontWeight: unread > 0
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (unread > 0)
                        Container(
                          constraints: const BoxConstraints(minWidth: 24),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _accentOf(context),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            unread > 99 ? '99+' : '$unread',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _onAccentOf(context),
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        )
                      else
                        _ioChevron(context),
                    ],
                  ),
                );
              },
            ),
          ),
  );
}

class RideMessagesPage extends StatefulWidget {
  const RideMessagesPage({
    required this.api,
    required this.rideId,
    this.conversationId,
    required this.currentUserId,
    required this.title,
    required this.emptyMessage,
    required this.active,
    this.onMessagesSeen,
    this.embedded = false,
    this.onCollapse,
    this.activeRidePreviewBuilder,
    super.key,
  });

  final IbsRideApi api;
  final int? rideId;
  final int? conversationId;
  final int currentUserId;
  final String title;
  final String emptyMessage;
  final bool active;
  final VoidCallback? onMessagesSeen;

  /// Docked over the map instead of given a tab: no Scaffold, no AppBar, and a
  /// header that folds the thread back into the chat head.
  final bool embedded;
  final VoidCallback? onCollapse;
  final Widget? Function()? activeRidePreviewBuilder;

  @override
  State<RideMessagesPage> createState() => _RideMessagesPageState();
}

class _RideMessagesPageState extends State<RideMessagesPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<Map<String, dynamic>> _messages = [];
  Timer? _refreshTimer;
  Timer? _previewRefreshTimer;
  bool _loading = true;
  bool _sending = false;
  bool _rideClosed = false;
  String? _pendingPhoto;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loading =
        (widget.rideId != null || widget.conversationId != null) &&
        widget.active;
    _syncPolling(firstLoad: true);
    if (widget.activeRidePreviewBuilder != null) {
      _previewRefreshTimer = Timer.periodic(const Duration(seconds: 5), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void didUpdateWidget(covariant RideMessagesPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rideId != widget.rideId ||
        oldWidget.conversationId != widget.conversationId) {
      _stopPolling();
      _messageController.clear();
      setState(() {
        _messages = [];
        _error = null;
        _rideClosed = false;
        _pendingPhoto = null;
        _loading =
            (widget.rideId != null || widget.conversationId != null) &&
            widget.active;
      });
    }
    _syncPolling();
  }

  void _syncPolling({bool firstLoad = false}) {
    final shouldWatch =
        (widget.rideId != null || widget.conversationId != null) &&
        widget.active &&
        !_rideClosed;
    if (!shouldWatch) {
      _stopPolling();
      return;
    }
    if (_refreshTimer == null || firstLoad) {
      unawaited(_loadMessages(silent: !firstLoad));
    }
    _startPolling();
  }

  void _startPolling() {
    _refreshTimer ??= Timer.periodic(
      const Duration(seconds: 5),
      (_) => unawaited(_loadMessages(silent: true)),
    );
  }

  void _stopPolling() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
  }

  Future<void> _loadMessages({bool silent = false}) async {
    final rideId = widget.rideId;
    final conversationId = widget.conversationId;
    if ((rideId == null && conversationId == null) || !mounted) return;
    try {
      final messages = conversationId != null
          ? await widget.api.conversationMessages(conversationId)
          : await widget.api.rideMessages(rideId!);
      if (!mounted) return;
      setState(() {
        _messages = messages;
        _loading = false;
        _error = null;
      });
      // Fetching the thread is what marks it read on the server, so the tab
      // badge has nothing left to count.
      widget.onMessagesSeen?.call();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        }
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 403) {
        // The ride ended underneath this tab. The server is right to refuse and
        // retrying a closed thread is noise, so say so in the rider's own terms
        // instead of an error banner.
        _stopPolling();
        setState(() {
          _loading = false;
          _error = null;
          _rideClosed = true;
        });
        return;
      }
      setState(() {
        _loading = false;
        if (!silent) _error = error.message;
      });
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _loading = false;
          if (!silent) _error = 'Messages could not be refreshed right now.';
        });
      }
    }
  }

  Future<void> _pickPhoto() async {
    if (_pendingPhoto != null || _sending) return;
    final bytes = await _pickImageBytes(context);
    if (bytes == null || !mounted) return;
    setState(() {
      _pendingPhoto = base64Encode(bytes);
      _error = null;
    });
  }

  Future<void> _sendMessage() async {
    final rideId = widget.rideId;
    final conversationId = widget.conversationId;
    final body = _messageController.text.trim();
    final photo = _pendingPhoto;
    // A photo on its own is a message — "this is the gate" needs no caption.
    if ((rideId == null && conversationId == null) ||
        _sending ||
        (body.isEmpty && photo == null)) {
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      if (conversationId != null) {
        await widget.api.sendConversationMessage(
          conversationId,
          body,
          photoBase64: photo,
        );
      } else {
        await widget.api.sendRideMessage(rideId!, body, photoBase64: photo);
      }
      _messageController.clear();
      // Only dropped once the server has it, so a failed send keeps the pick.
      setState(() => _pendingPhoto = null);
      await _loadMessages();
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on TimeoutException {
      if (mounted) setState(() => _error = 'Message sending timed out.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  String? _messagePhotoUrl(String? photoPath) =>
      photoPath == null || photoPath.isEmpty
      ? null
      : '${widget.api.baseUrl}/$photoPath';

  void _openPhoto(String url) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
          ),
          body: Center(
            child: InteractiveViewer(
              child: Image.network(
                url,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.broken_image_outlined,
                  color: Colors.white54,
                  size: 48,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _stopPolling();
    _previewRefreshTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.embedded) return _embeddedThread(context);
    final activeRidePreview = widget.activeRidePreviewBuilder?.call();
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Stack(
        fit: StackFit.expand,
        children: [_threadBody(context), ?activeRidePreview],
      ),
    );
  }

  /// The same thread in a rounded panel: the map stays behind it, so a Rider or
  /// Commuter who opted in can read and reply without ever leaving the map.
  Widget _embeddedThread(BuildContext context) => _NeuSurface(
    radius: 22,
    depth: 10,
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 0),
          child: Row(
            children: [
              Icon(
                Icons.chat_bubble_outline,
                size: 18,
                color: _accentOf(context),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      'Conversation',
                      style: TextStyle(fontSize: 11, color: _mutedOf(context)),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Minimise chat',
                onPressed: widget.onCollapse,
                icon: const Icon(Icons.keyboard_arrow_down, size: 22),
              ),
            ],
          ),
        ),
        Expanded(child: _threadBody(context)),
      ],
    ),
  );

  Widget _threadBody(BuildContext context) {
    final closed =
        (widget.rideId == null && widget.conversationId == null) || _rideClosed;
    return closed
        ? Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(widget.emptyMessage, textAlign: TextAlign.center),
            ),
          )
        : Column(
            children: [
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: _ErrorMessage(_error!),
                ),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _messages.isEmpty
                    ? const Center(child: Text('Start the negotiation.'))
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final message = _messages[index];
                          final mine =
                              _intValue(message['sender_user_id']) ==
                              widget.currentUserId;
                          final previous = index == 0
                              ? null
                              : _messages[index - 1];
                          final next = index + 1 == _messages.length
                              ? null
                              : _messages[index + 1];
                          final endsRun = !_sameChatRun(message, next);
                          final sentAt = _parseUtcTimestamp(
                            message['created_at'],
                          )?.toLocal();
                          final nextAt = next == null
                              ? null
                              : _parseUtcTimestamp(next['created_at'])
                                    ?.toLocal();
                          // The clock only speaks when the thread pauses, so
                          // an exchange of quick replies stays uncluttered.
                          final showTime =
                              endsRun &&
                              (nextAt == null ||
                                  (sentAt != null &&
                                      nextAt.difference(sentAt) >=
                                          const Duration(minutes: 10)));
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (_chatDayLabel(previous, sentAt)
                                  case final day?) ...[
                                _ChatDayDivider(label: day),
                                const SizedBox(height: 6),
                              ],
                              _ChatBubble(
                                mine: mine,
                                tailed: endsRun,
                                text: message['body'] as String? ?? '',
                                photoUrl: _messagePhotoUrl(
                                  message['photo_path'] as String?,
                                ),
                                onPhotoTap: _openPhoto,
                                spacing: next == null || endsRun ? 10 : 3,
                              ),
                              if (showTime && sentAt != null)
                                Align(
                                  alignment: mine
                                      ? Alignment.centerRight
                                      : Alignment.centerLeft,
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                      right: 4,
                                      bottom: 10,
                                      left: 4,
                                    ),
                                    child: Text(
                                      _chatTimeLabel(sentAt),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: _mutedOf(context),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: _raisedOf(context),
                  border: Border(
                    top: BorderSide(color: _hairlineOf(context)),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_pendingPhoto case final pending?)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 10, 12, 2),
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(8, 8, 4, 8),
                            decoration: BoxDecoration(
                              color: _surfaceOf(context),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: _hairlineOf(context)),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.memory(
                                    base64Decode(pending),
                                    height: 50,
                                    width: 50,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Photo ready to send',
                                    style: TextStyle(
                                      color: _inkOf(context),
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Remove photo',
                                  onPressed: () =>
                                      setState(() => _pendingPhoto = null),
                                  icon: const Icon(Icons.close, size: 18),
                                ),
                              ],
                            ),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 8, 12, 10),
                        child: Row(
                          children: [
                            IconButton(
                              tooltip: 'Attach photo',
                              onPressed: _pendingPhoto != null || _sending
                                  ? null
                                  : _pickPhoto,
                              icon: Icon(
                                Icons.add_photo_alternate_outlined,
                                color: _mutedOf(context),
                              ),
                            ),
                            Expanded(
                              child: TextField(
                                controller: _messageController,
                                maxLength: 1000,
                                minLines: 1,
                                maxLines: 4,
                                decoration: InputDecoration(
                                  hintText: 'Message your ride partner',
                                  counterText: '',
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(22),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(22),
                                    borderSide: BorderSide(
                                      color: _hairlineOf(context),
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(22),
                                    borderSide: BorderSide(
                                      color: _accentOf(context),
                                      width: 1.6,
                                    ),
                                  ),
                                ),
                                onSubmitted: (_) => _sendMessage(),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton.filled(
                              tooltip: 'Send message',
                              onPressed: _sending ? null : _sendMessage,
                              style: IconButton.styleFrom(
                                minimumSize: const Size(44, 44),
                                shape: const CircleBorder(),
                              ),
                              icon: _sending
                                  ? SizedBox(
                                      height: 18,
                                      width: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: _onAccentOf(context),
                                      ),
                                    )
                                  : const Icon(Icons.send_rounded, size: 20),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
  }
}

/// The thread groups a person's consecutive messages into one run, the way
/// Messenger does, so these decide what counts as the same breath of talking.
const _kMonthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// Two messages are one run when the same sender spoke again within a few
/// minutes on the same day. A missing neighbour belongs to no run, which is
/// what makes the first bubble of a thread start one and the last end it.
bool _sameChatRun(Map<String, dynamic>? before, Map<String, dynamic>? after) {
  if (before == null || after == null) return false;
  if (_intValue(before['sender_user_id']) !=
      _intValue(after['sender_user_id'])) {
    return false;
  }
  final from = _parseUtcTimestamp(before['created_at'])?.toLocal();
  final to = _parseUtcTimestamp(after['created_at'])?.toLocal();
  if (from == null || to == null) return true;
  if (from.year != to.year || from.month != to.month || from.day != to.day) {
    return false;
  }
  return to.difference(from) < const Duration(minutes: 7);
}

/// The line that heads each new day of the thread, or null when the day was
/// already announced by the message above.
String? _chatDayLabel(Map<String, dynamic>? previous, DateTime? sentAt) {
  if (sentAt == null) return null;
  final before = previous == null
      ? null
      : _parseUtcTimestamp(previous['created_at'])?.toLocal();
  if (before != null &&
      before.year == sentAt.year &&
      before.month == sentAt.month &&
      before.day == sentAt.day) {
    return null;
  }
  final today = DateTime.now();
  final elapsed = DateTime(
    today.year,
    today.month,
    today.day,
  ).difference(DateTime(sentAt.year, sentAt.month, sentAt.day)).inDays;
  if (elapsed == 0) return 'Today';
  if (elapsed == 1) return 'Yesterday';
  return '${_kMonthNames[sentAt.month - 1]} ${sentAt.day}, ${sentAt.year}';
}

String _chatTimeLabel(DateTime sentAt) {
  final hour = sentAt.hour % 12 == 0 ? 12 : sentAt.hour % 12;
  return '$hour:${sentAt.minute.toString().padLeft(2, '0')} '
      '${sentAt.hour < 12 ? 'AM' : 'PM'}';
}

/// Separates one day of the thread from the next.
class _ChatDayDivider extends StatelessWidget {
  const _ChatDayDivider({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: _raisedOf(context),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: _hairlineOf(context)),
        ),
        child: Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 10,
            letterSpacing: 0.7,
            fontWeight: FontWeight.w800,
            color: _mutedOf(context),
          ),
        ),
      ),
    ),
  );
}

/// One bubble. The sender's side takes the accent gradient, the partner's side
/// a raised panel, and only the last bubble of a run carries the tail.
class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.mine,
    required this.tailed,
    required this.text,
    required this.photoUrl,
    required this.onPhotoTap,
    required this.spacing,
  });

  final bool mine;
  final bool tailed;
  final String text;
  final String? photoUrl;
  final ValueChanged<String> onPhotoTap;
  final double spacing;

  static const _kRound = Radius.circular(18);
  static const _kTail = Radius.circular(5);

  @override
  Widget build(BuildContext context) {
    final accent = _accentOf(context);
    final hasPhoto = photoUrl != null;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        margin: EdgeInsets.only(bottom: spacing),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: mine
              ? LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  // Deepening rather than lightening keeps both ends of the
                  // ramp above 5:1 against the bubble text; a lighter stop
                  // drops the near end under 4.5.
                  colors: [accent, Color.lerp(accent, Colors.black, 0.14)!],
                )
              : null,
          color: mine ? null : _raisedOf(context),
          border: mine ? null : Border.all(color: _hairlineOf(context)),
          borderRadius: BorderRadius.only(
            topLeft: _kRound,
            topRight: _kRound,
            bottomLeft: mine || !tailed ? _kRound : _kTail,
            bottomRight: !mine || !tailed ? _kRound : _kTail,
          ),
          boxShadow: [
            BoxShadow(
              color: _loOf(context).withValues(alpha: mine ? 0.22 : 0.14),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (photoUrl case final url?) ...[
              Padding(
                padding: EdgeInsets.all(hasPhoto && text.isEmpty ? 0 : 4),
                child: _MessagePhoto(url: url, onTap: () => onPhotoTap(url)),
              ),
              if (text.isNotEmpty) const SizedBox(height: 2),
            ],
            if (text.isNotEmpty)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  13,
                  hasPhoto ? 2 : 8,
                  13,
                  hasPhoto ? 9 : 10,
                ),
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.35,
                    color: mine ? _onAccentOf(context) : _inkOf(context),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The thumbnail inside a message bubble. Tapping it opens the full photo, so
/// the bubble itself can stay small enough for both sides to read.
class _MessagePhoto extends StatelessWidget {
  const _MessagePhoto({required this.url, required this.onTap});

  final String url;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          url,
          width: 180,
          height: 180,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const SizedBox(
            width: 180,
            height: 60,
            child: Center(
              child: Text(
                'Photo could not be loaded',
                style: TextStyle(fontSize: 11),
              ),
            ),
          ),
          loadingBuilder: (context, child, progress) => progress == null
              ? child
              : const SizedBox(
                  width: 180,
                  height: 180,
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
        ),
      ),
    );
  }
}

String _coordinateText(LatLng? point) => point == null
    ? 'Not selected'
    : '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}';

String _coordinateTextFromValues(Object? latitude, Object? longitude) =>
    '${_doubleValue(latitude).toStringAsFixed(5)}, '
    '${_doubleValue(longitude).toStringAsFixed(5)}';

int _intValue(Object? value) =>
    value is int ? value : int.tryParse('$value') ?? 0;

double _doubleValue(Object? value) =>
    value is num ? value.toDouble() : double.tryParse('$value') ?? 0;

String? _accountTenureLabel(Object? createdAt) {
  final joined = _parseUtcTimestamp(createdAt);
  if (joined == null) return null;

  final now = DateTime.now().toUtc();
  if (joined.isAfter(now)) return null;
  var totalMonths = (now.year - joined.year) * 12 + now.month - joined.month;
  DateTime anniversary(int months) {
    final targetMonth = DateTime.utc(joined.year, joined.month + months);
    final lastDay = DateTime.utc(
      targetMonth.year,
      targetMonth.month + 1,
      0,
    ).day;
    return DateTime.utc(
      targetMonth.year,
      targetMonth.month,
      min(joined.day, lastDay),
      joined.hour,
      joined.minute,
      joined.second,
    );
  }

  if (anniversary(totalMonths).isAfter(now)) totalMonths--;
  final years = totalMonths ~/ 12;
  final months = totalMonths % 12;
  final days = now.difference(anniversary(totalMonths)).inDays;
  final parts = <String>[
    if (years > 0) '$years ${years == 1 ? 'year' : 'years'}',
    if (months > 0) '$months ${months == 1 ? 'month' : 'months'}',
    if (years == 0 && months == 0 && days > 0)
      '$days ${days == 1 ? 'day' : 'days'}',
  ];
  return parts.isEmpty
      ? 'Member for less than a day'
      : 'Member for ${parts.join(', ')}';
}

/// MySQL sends 'YYYY-MM-DD HH:MM:SS' with no zone marker, and the API fills
/// those columns from UTC_TIMESTAMP(). Parsed naively, Dart reads it as local
/// time, which throws every age comparison off by the whole offset.
DateTime? _parseUtcTimestamp(Object? value) {
  if (value is! String) return null;
  var normalized = value.trim();
  if (normalized.isEmpty) return null;
  normalized = normalized.replaceFirst(' ', 'T');
  final hasExplicitZone = RegExp(
    r'(Z|[+-]\d{2}:?\d{2})$',
    caseSensitive: false,
  ).hasMatch(normalized);
  return DateTime.tryParse(hasExplicitZone ? normalized : '${normalized}Z');
}

abstract final class _RideProgressPalette {
  static const green = Color(0xFF28E779);
  static const routeSurface = Color(0xFF126B38);
}

LatLng? _coordinatePoint(Object? latitude, Object? longitude) {
  final lat = latitude is num
      ? latitude.toDouble()
      : double.tryParse('$latitude');
  final lng = longitude is num
      ? longitude.toDouble()
      : double.tryParse('$longitude');
  if (lat == null ||
      lng == null ||
      !lat.isFinite ||
      !lng.isFinite ||
      lat < -90 ||
      lat > 90 ||
      lng < -180 ||
      lng > 180) {
    return null;
  }
  return LatLng(lat, lng);
}

class _InvalidPositionException implements Exception {
  const _InvalidPositionException(this.message);

  final String message;
}

Map<String, dynamic>? _mapValue(Object? value) =>
    value is Map ? value.cast<String, dynamic>() : null;

/// A JSON array of objects, or null when the field is not one — so the caller
/// can keep what it already has instead of showing an empty list.
List<Map<String, dynamic>>? _listOfMaps(Object? value) =>
    value is List ? value.whereType<Map<String, dynamic>>().toList() : null;

/// Whether two polled answers carry the same rows. A poll that repeats the last
/// answer has nothing to redraw, and rebuilding the dashboard for it re-lays the
/// map and every card on the screen for nothing.
bool _sameRows(List<Map<String, dynamic>> a, List<Map<String, dynamic>> b) =>
    a.length == b.length && jsonEncode(a) == jsonEncode(b);

Future<Uint8List?> _pickImageBytes(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  final XFile? picked;
  final Uint8List bytes;
  try {
    picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (picked == null) return null;
    bytes = await picked.readAsBytes();
  } on PlatformException {
    messenger.showSnackBar(
      const SnackBar(content: Text('Could not open the photo library.')),
    );
    return null;
  }
  if (bytes.lengthInBytes > 2 * 1024 * 1024) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Choose an image that is 2 MB or smaller.')),
    );
    return null;
  }
  return bytes;
}

String _formatDistance(Object? meters) {
  final value = meters is num ? meters.toDouble() : double.tryParse('$meters');
  // Only a missing distance is blank; 0 m is a real answer the pin should show.
  if (value == null) return '';
  if (value < 1000) return '${value.toInt()} m';
  final km = value / 1000;
  return '${km >= 10 ? km.round() : km.toStringAsFixed(1)} km';
}

/// City speed assumed before a vehicle has reported any movement. Two-wheelers
/// thread through Cebu traffic; a car sits lower in it.
double _nominalRideMetersPerSecond(String? vehicleType) =>
    vehicleType == 'Car/Taxi' ? 5.0 : 6.1;

/// Travel time for a leg of [metres] at the nominal city speed for that
/// vehicle, used where no live position stream exists yet (the booking modal).
String _etaTextForLeg(double metres, String? vehicleType) =>
    _etaText(metres / _nominalRideMetersPerSecond(vehicleType) / 60);

String _etaText(double minutes) {
  final whole = minutes.round();
  if (whole < 1) return '1 min';
  if (whole < 60) return '$whole min';
  final hours = whole ~/ 60;
  final rest = whole % 60;
  return rest == 0 ? '$hours h' : '$hours h $rest min';
}

// -----------------------------------------------------------------------------
// THIRD-PERSON NAVIGATION: the maths behind the rider's turn-by-turn view
// -----------------------------------------------------------------------------

/// The map bearing that puts a heading of [heading] degrees at the top of the
/// screen. flutter_map turns the whole map clockwise by its rotation, so the
/// top then shows the compass direction `360 - rotation` — invert that and the
/// way the vehicle is going is what the person is looking up at.
double _headingUpRotation(double heading) {
  final normalised = heading % 360;
  return (360 - (normalised < 0 ? normalised + 360 : normalised)) % 360;
}

/// How far along [points] the vehicle at [position] has got, in metres.
///
/// The reading is taken from the route rather than from the turns themselves:
/// a phone's fix sits a few metres off the street it drove, and the nearest
/// point on the polyline is the only answer that stays put while the vehicle
/// crosses an intersection.
double? _routeTravelledMeters(List<LatLng> points, LatLng position) {
  if (points.length < 2) return null;
  // A flat plane touching the sphere at the vehicle: at city scale it is well
  // inside half a percent of the real surface, and it lets the nearest point
  // on a segment fall out of ordinary projection instead of a search.
  final east = 111320.0 * cos(position.latitude * pi / 180);
  Offset offset(LatLng point) => Offset(
    (point.longitude - position.longitude) * east,
    (point.latitude - position.latitude) * 111320.0,
  );

  var accumulated = 0.0;
  var travelled = 0.0;
  var shortest = double.infinity;
  var previous = offset(points.first);
  for (final next in points.skip(1)) {
    final current = offset(next);
    final dx = current.dx - previous.dx;
    final dy = current.dy - previous.dy;
    final squared = dx * dx + dy * dy;
    final length = sqrt(squared);
    if (squared > 0) {
      final along = ((-previous.dx * dx - previous.dy * dy) / squared).clamp(
        0.0,
        1.0,
      );
      final closestX = previous.dx + along * dx;
      final closestY = previous.dy + along * dy;
      final gap = sqrt(closestX * closestX + closestY * closestY);
      if (gap < shortest) {
        shortest = gap;
        travelled = accumulated + along * length;
      }
    }
    accumulated += length;
    previous = current;
  }
  return travelled;
}

/// The arrow a turn is drawn with. OSRM names the action and its direction;
/// the direction is what an arrow reads as.
IconData _turnIcon(String modifier) => switch (modifier) {
  'uturn' || 'u-turn' => Icons.u_turn_left,
  'sharp left' => Icons.turn_sharp_left,
  'left' => Icons.turn_left,
  'slight left' => Icons.turn_slight_left,
  'slight right' => Icons.turn_slight_right,
  'right' => Icons.turn_right,
  'sharp right' => Icons.turn_sharp_right,
  _ => Icons.arrow_upward,
};

/// The arrow for a whole step, where the action matters more than the turn:
/// arriving is a flag, whatever the router called the manoeuvre.
IconData _turnIconFor(NavigationStep step) => switch (step.maneuver) {
  'arrive' => Icons.flag_outlined,
  'roundabout' || 'rotary' || 'exit roundabout' => Icons.rotate_right,
  _ => _turnIcon(step.modifier),
};

/// The street a turn puts the vehicle on, and the cross street it is heading
/// toward — "Bryce Ave toward Sutter St". A router names only the streets, so
/// the qualifier comes from whichever turn follows this one.
String _maneuverText(NavigationStep turn, NavigationStep? ahead) {
  final road = turn.roadName.trim();
  final toward = ahead?.roadName.trim() ?? '';
  if (road.isEmpty) {
    return switch (turn.maneuver) {
      'arrive' => 'Arrive at the drop-off',
      'depart' => 'Set off',
      _ => 'Continue',
    };
  }
  if (toward.isEmpty || toward == road) return road;
  return '$road toward $toward';
}

/// A clock reading the way a trip card shows one: "10:01 am".
String _clockText(DateTime at) {
  final hour = at.hour % 12;
  return '${hour == 0 ? 12 : hour}:${at.minute.toString().padLeft(2, '0')} '
      '${at.hour < 12 ? 'am' : 'pm'}';
}

/// Straight-line distance is not a route; this factor turns one into the other
/// closely enough for an estimate a rider can sanity-check.
const double _kRoadFactor = 1.4;

/// Great-circle distance between two points, or null when either is unknown.
double? _distanceMetres(LatLng? from, LatLng? to) {
  if (from == null || to == null) return null;
  return Geolocator.distanceBetween(
    from.latitude,
    from.longitude,
    to.latitude,
    to.longitude,
  );
}

/// For a Rider kept listed only by the grace window, how stale their reported
/// position is. Without it a Rider who stopped moving reads the same as one who
/// is actively driving toward you.
String? _riderPositionAgeLabel(Map<String, dynamic>? rider) {
  if (rider == null || rider['position_fresh'] == true) return null;
  final age = _intValue(rider['position_age_seconds']);
  if (age <= 0) return null;
  return 'Position from ${_formatAgo(Duration(seconds: age))}';
}

/// Coarse "how long ago" wording; a location age is never precise enough to be
/// worth minutes and seconds.
String _formatAgo(Duration age) {
  if (age.inSeconds < 120) return '1 min ago';
  final minutes = (age.inSeconds / 60).round();
  if (minutes < 60) return '$minutes min ago';
  return '${(minutes / 60).toStringAsFixed(1)} h ago';
}

/// Screen-space nudges, one per entry of [points], so pins that share a
/// position stop painting one exactly over another. A Rider parked on the
/// Commuter's own coordinates is otherwise indistinguishable from an empty
/// map, so [anchor] keeps its spot and its cluster fans out around it.
List<Offset> _pinSpread(List<LatLng> points, {LatLng? anchor}) {
  // Two pins this close share a spot. The ring radii clear a 62px pin: under
  // the anchor they have to miss it entirely, next to a peer they only have to
  // stop covering its photo.
  const clusterMeters = 30.0;
  const anchoredRadius = 44.0;
  const peerRadius = 26.0;
  final offsets = List<Offset>.filled(points.length, Offset.zero);
  if (points.isEmpty) return offsets;
  final all = <LatLng>[?anchor, ...points];
  final firstOffset = anchor == null ? 0 : 1;

  final cluster = List<int>.filled(all.length, -1);
  var clusters = 0;
  for (var i = 0; i < all.length; i++) {
    if (cluster[i] >= 0) continue;
    cluster[i] = clusters;
    for (var j = i + 1; j < all.length; j++) {
      if (cluster[j] < 0 && _withinMeters(all[i], all[j], clusterMeters)) {
        cluster[j] = clusters;
      }
    }
    clusters++;
  }

  final members = List<int>.filled(clusters, 0);
  final anchored = List<bool>.filled(clusters, false);
  for (var i = 0; i < all.length; i++) {
    if (i < firstOffset) {
      anchored[cluster[i]] = true;
    } else {
      members[cluster[i]]++;
    }
  }

  final nextSlot = List<int>.filled(clusters, 0);
  for (var i = firstOffset; i < all.length; i++) {
    final group = cluster[i];
    if (members[group] == 1 && !anchored[group]) continue;
    final slot = nextSlot[group]++;
    final angle = -pi / 2 + 2 * pi * slot / members[group];
    final radius = anchored[group] ? anchoredRadius : peerRadius;
    offsets[i - firstOffset] = Offset(cos(angle) * radius, sin(angle) * radius);
  }
  return offsets;
}

bool _withinMeters(LatLng from, LatLng to, double meters) =>
    const Distance().distance(from, to) <= meters;

/// Owns its controllers so they are released with the dialog's element.
/// Disposing them as soon as `showDialog` returns rebuilds the still-mounted
/// [TextFormField]s against dead notifiers during the exit animation.
class _AddVehicleDialog extends StatefulWidget {
  const _AddVehicleDialog({
    required this.onPickPhoto,
    required this.loadVehicleTypes,
  });

  final Future<Uint8List?> Function() onPickPhoto;
  final Future<List<String>> Function() loadVehicleTypes;

  @override
  State<_AddVehicleDialog> createState() => _AddVehicleDialogState();
}

class _AddVehicleDialogState extends State<_AddVehicleDialog> {
  final _formKey = GlobalKey<FormState>();
  final _make = TextEditingController();
  final _model = TextEditingController();
  final _color = TextEditingController();
  final _plate = TextEditingController();
  String _vehicleType = 'Motorcycle';
  String _photo = '';
  late Future<List<String>> _vehicleTypes;
  List<String> _availableVehicleTypes = [];

  @override
  void initState() {
    super.initState();
    _vehicleTypes = _loadVehicleTypes();
  }

  Future<List<String>> _loadVehicleTypes() {
    return widget.loadVehicleTypes().then((types) {
      if (mounted) setState(() => _availableVehicleTypes = types);
      return types;
    });
  }

  @override
  void dispose() {
    _make.dispose();
    _model.dispose();
    _color.dispose();
    _plate.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_availableVehicleTypes.contains(_vehicleType)) return;
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, [
      _make.text.trim(),
      _model.text.trim(),
      _color.text.trim(),
      _plate.text.trim(),
      _vehicleType,
      _photo,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add vehicle'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FutureBuilder<List<String>>(
                  future: _vehicleTypes,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Could not load vehicle types: ${snapshot.error}',
                          ),
                          TextButton(
                            onPressed: () => setState(
                              () => _vehicleTypes = _loadVehicleTypes(),
                            ),
                            child: const Text('Retry'),
                          ),
                        ],
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(),
                      );
                    }
                    final types = snapshot.data!;
                    if (types.isEmpty) {
                      return const Text('No vehicle types are available.');
                    }
                    final selected = types.contains(_vehicleType)
                        ? _vehicleType
                        : types.first;
                    return DropdownButtonFormField<String>(
                      initialValue: selected,
                      decoration: const InputDecoration(
                        labelText: 'Vehicle type',
                      ),
                      items: types
                          .map(
                            (type) => DropdownMenuItem(
                              value: type,
                              child: Text(type),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => _vehicleType = value);
                      },
                    );
                  },
                ),
                const SizedBox(height: 8),
                for (final entry in <(String, TextEditingController)>[
                  ('Make', _make),
                  ('Model', _model),
                  ('Color', _color),
                  ('Plate number', _plate),
                ]) ...[
                  TextFormField(
                    controller: entry.$2,
                    decoration: InputDecoration(labelText: entry.$1),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Required'
                        : null,
                  ),
                  const SizedBox(height: 8),
                ],
                OutlinedButton.icon(
                  onPressed: () async {
                    final bytes = await widget.onPickPhoto();
                    if (bytes == null || !mounted) return;
                    setState(() => _photo = base64Encode(bytes));
                  },
                  icon: const Icon(Icons.add_a_photo_outlined),
                  label: Text(
                    _photo.isEmpty
                        ? 'Add vehicle photo'
                        : 'Vehicle photo attached',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _availableVehicleTypes.isEmpty ? null : _submit,
          child: const Text('Submit for approval'),
        ),
      ],
    );
  }
}

const String _kSwipeAnimationUrl =
    'https://lottie.host/b7c7446c-44d0-458b-b8e2-8923bd0eeb13/d4VXG2WAT6.lottie';

class _SwipeLottieThumb extends StatefulWidget {
  const _SwipeLottieThumb({
    required this.color,
    required this.fallbackIcon,
    required this.animate,
  });

  final Color color;
  final IconData fallbackIcon;
  final bool animate;

  @override
  State<_SwipeLottieThumb> createState() => _SwipeLottieThumbState();
}

class _SwipeLottieThumbState extends State<_SwipeLottieThumb> {
  bool _loaded = false;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        if (!_loaded) Icon(widget.fallbackIcon, color: widget.color, size: 25),
        Opacity(
          opacity: _loaded ? 1 : 0,
          child: Lottie.network(
            _kSwipeAnimationUrl,
            key: const ValueKey('swipe-lottie-animation'),
            width: 42,
            height: 42,
            fit: BoxFit.contain,
            repeat: widget.animate,
            animate: widget.animate,
            onLoaded: (_) {
              if (mounted && !_loaded) setState(() => _loaded = true);
            },
            errorBuilder: (context, error, stackTrace) =>
                const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }
}

/// Full-screen profile opened when a Commuter taps a Rider pin.
class RiderProfilePage extends StatelessWidget {
  const RiderProfilePage({
    required this.details,
    required this.photoUrl,
    required this.distanceLabel,
    this.positionLabel,
    this.pickupEtaLabel,
    this.tripDistanceLabel,
    this.dropoffEtaLabel,
    this.dropoffLabel,
    this.passengerCount,
    this.passengerMismatchMessage,
    this.onAdjustRideType,
    required this.canChoose,
    this.schedulePickup = false,
    this.chooseDisabledLabel = 'Choose drop-off first',
    required this.onCancel,
    required this.onChoose,
    required this.onMessage,
    super.key,
  });

  final Map<String, dynamic> details;
  final String? Function(Object? path) photoUrl;
  final String distanceLabel;
  final String? positionLabel;

  /// Time for the Rider to reach the pickup. No route exists before a request
  /// does, so this is quoted at the city speed for their vehicle type instead of
  /// tracked movement.
  final String? pickupEtaLabel;

  /// Length of the drop-off leg, next to the time it implies.
  final String? tripDistanceLabel;
  final String? dropoffEtaLabel;
  final String? dropoffLabel;
  final int? passengerCount;
  final String? passengerMismatchMessage;
  final VoidCallback? onAdjustRideType;
  final bool canChoose;
  final bool schedulePickup;
  final String chooseDisabledLabel;
  final VoidCallback onCancel;
  final VoidCallback onChoose;
  final VoidCallback onMessage;

  @override
  Widget build(BuildContext context) {
    final vehicle = _mapValue(details['vehicle']);
    final name = details['name'] as String? ?? 'Rider';
    final riderPhoto = photoUrl(details['photo_path']);
    final vehiclePhoto = photoUrl(vehicle?['photo_path']);
    final plate = _firstNonEmptyString([
      vehicle?['plate_number'],
      vehicle?['license_plate'],
    ]);
    final vehicleName = vehicle == null
        ? 'Vehicle not registered'
        : '${vehicle['make'] ?? ''} ${vehicle['model'] ?? ''}'.trim();
    final vehicleType = vehicle?['type'] is String
        ? vehicle!['type'] as String
        : null;
    final isMotorcycle = vehicleType?.toLowerCase() == 'motorcycle';
    final roleLabel = vehicleType == null
        ? 'Rider'
        : isMotorcycle
        ? 'Rider'
        : 'Driver';
    final vehicleColor = vehicle?['color'] is String
        ? (vehicle!['color'] as String).trim()
        : '';
    final ratingCount = _intValue(details['rating_count']);
    final average = _doubleValue(details['rating_average']);
    final rawReviews = details['reviews'];
    final reviews = rawReviews is List
        ? rawReviews
              .whereType<Map>()
              .map(_mapValue)
              .whereType<Map<String, dynamic>>()
              .toList()
        : const <Map<String, dynamic>>[];

    return Scaffold(
      backgroundColor: _surfaceOf(context),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 12, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$roleLabel Details',
                              style: TextStyle(
                                color: _inkOf(context),
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        key: const ValueKey('rider-profile-close'),
                        onPressed: onCancel,
                        tooltip: 'Close profile',
                        style: IconButton.styleFrom(
                          backgroundColor: _raisedOf(context),
                          foregroundColor: _inkOf(context),
                          minimumSize: const Size(48, 48),
                        ),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _riderAvatar(
                              context,
                              photo: riderPhoto,
                              name: name,
                              verified: details['verified'] == true,
                            ),
                            const SizedBox(width: 13),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: _inkOf(context),
                                            fontSize: 21,
                                            fontWeight: FontWeight.w900,
                                            height: 1.15,
                                          ),
                                        ),
                                      ),
                                      if (details['verified'] == true) ...[
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.verified_rounded,
                                          key: ValueKey(
                                            'rider-profile-verified-check',
                                          ),
                                          size: 19,
                                          color: Color(0xFF1877F2),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Wrap(
                                    spacing: 7,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      _ratingPill(
                                        context,
                                        average: average,
                                        count: ratingCount,
                                      ),
                                      if (distanceLabel.isNotEmpty)
                                        Text(
                                          '$distanceLabel away',
                                          style: TextStyle(
                                            color: _accentOf(context),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      if (positionLabel case final age?)
                                        Text(
                                          '· $age',
                                          style: TextStyle(
                                            color: _mutedOf(context),
                                            fontSize: 12,
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        _vehicleCard(
                          context,
                          photo: vehiclePhoto,
                          name: vehicleName,
                          type: vehicleType,
                          color: vehicleColor,
                          plate: plate,
                          passengerCount: passengerCount,
                        ),
                        if (passengerMismatchMessage
                            case final mismatchMessage?) ...[
                          const SizedBox(height: 14),
                          Container(
                            key: const ValueKey(
                              'rider-profile-passenger-mismatch',
                            ),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: _kStateAlert.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _kStateAlert.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.groups_outlined,
                                  color: _kStateAlert,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        mismatchMessage,
                                        style: TextStyle(
                                          color: _inkOf(context),
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          height: 1.3,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'This vehicle is registered for 1 passenger (Single Ride only).',
                                        style: TextStyle(
                                          color: _mutedOf(context),
                                          fontSize: 12,
                                          height: 1.35,
                                        ),
                                      ),
                                      if (onAdjustRideType != null) ...[
                                        const SizedBox(height: 8),
                                        TextButton.icon(
                                          onPressed: onAdjustRideType,
                                          style: TextButton.styleFrom(
                                            foregroundColor: _kStateAlert,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 6,
                                            ),
                                            minimumSize: Size.zero,
                                            tapTargetSize: MaterialTapTargetSize
                                                .shrinkWrap,
                                          ),
                                          icon: const Icon(
                                            Icons.tune_rounded,
                                            size: 16,
                                          ),
                                          label: const Text(
                                            'Adjust ride type',
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),
                        _tripSummary(context),
                        const SizedBox(height: 18),
                        _IoCard(
                          radius: 20,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              _RiderDetailStat(
                                label: 'Trips',
                                value: '${_intValue(details['total_rides'])}',
                              ),
                              Container(
                                height: 34,
                                width: 1,
                                color: _hairlineOf(context),
                              ),
                              _RiderDetailStat(
                                label: 'Rating',
                                value: ratingCount == 0
                                    ? '—'
                                    : average.toStringAsFixed(1),
                              ),
                              Container(
                                height: 34,
                                width: 1,
                                color: _hairlineOf(context),
                              ),
                              _RiderDetailStat(
                                label: 'Ratings',
                                value: '$ratingCount',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        _profileSectionTitle(context, 'About the $roleLabel'),
                        const SizedBox(height: 9),
                        _plainInfoPanel(
                          context,
                          icon: details['available'] == false
                              ? Icons.directions_run_rounded
                              : Icons.verified_user_outlined,
                          text: details['on_trip'] == true
                              ? 'This $roleLabel is on an assigned trip. You can negotiate, but they cannot accept another ride right now.'
                              : details['available'] == false
                              ? 'This $roleLabel is online but unavailable for new ride requests. You can still negotiate.'
                              : details['verified'] == true
                              ? 'This $roleLabel is verified and currently available for your request.'
                              : 'This $roleLabel is currently available for your request.',
                        ),
                        const SizedBox(height: 14),
                        _safetyBanner(context),
                        const SizedBox(height: 24),
                        _reviewsSection(context, reviews),
                      ],
                    ),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
                    decoration: BoxDecoration(
                      color: _surfaceOf(context),
                      border: Border(
                        top: BorderSide(
                          color: _hairlineOf(context).withValues(alpha: 0.8),
                        ),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _loOf(context).withValues(alpha: 0.12),
                          blurRadius: 16,
                          offset: const Offset(0, -5),
                        ),
                      ],
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 684),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              key: const ValueKey('rider-profile-message'),
                              onPressed: onMessage,
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(54),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              icon: const Icon(Icons.chat_bubble_outline),
                              label: const Text('Negotiate'),
                            ),
                          ),
                          if (canChoose) ...[
                            const SizedBox(width: 10),
                            Expanded(
                              child: FilledButton.icon(
                                key: const ValueKey('rider-profile-choose'),
                                onPressed: onChoose,
                                style: FilledButton.styleFrom(
                                  backgroundColor: _accentOf(context),
                                  foregroundColor: _onAccentOf(context),
                                  minimumSize: const Size.fromHeight(54),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                icon: const Icon(Icons.two_wheeler),
                                label: Text(
                                  schedulePickup
                                      ? 'Schedule with $name'
                                      : 'Choose $name',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                          if (!canChoose) ...[
                            const SizedBox(width: 10),
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: null,
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size.fromHeight(54),
                                ),
                                icon: Icon(
                                  details['available'] == false
                                      ? Icons.lock_outline_rounded
                                      : Icons.search,
                                ),
                                label: Text(chooseDisabledLabel),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _reviewsSection(
    BuildContext context,
    List<Map<String, dynamic>> reviews,
  ) {
    final titleStyle = TextStyle(
      color: _inkOf(context),
      fontSize: 17,
      fontWeight: FontWeight.w900,
    );
    return Column(
      key: const ValueKey('rider-profile-reviews'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Recent reviews',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: titleStyle,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                reviews.isEmpty
                    ? 'No comments yet'
                    : '${reviews.length} recent',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: TextStyle(
                  color: _mutedOf(context),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (reviews.isEmpty)
          _IoCard(
            radius: 18,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _IoKey(
                  icon: Icons.chat_bubble_outline_rounded,
                  tone: _accentOf(context),
                  size: 40,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'No written reviews yet',
                        style: TextStyle(
                          color: _inkOf(context),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Be among the first passengers to share feedback.',
                        style: TextStyle(
                          color: _mutedOf(context),
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else
          _RiderReviewsCarousel(reviews: reviews, photoUrl: photoUrl),
      ],
    );
  }

  Widget _vehicleCard(
    BuildContext context, {
    required String? photo,
    required String name,
    required String? type,
    required String color,
    required String? plate,
    int? passengerCount,
  }) {
    final imagePlaceholder = DecoratedBox(
      decoration: BoxDecoration(
        color: _recessOf(context),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        type == 'Car/Taxi'
            ? Icons.directions_car_filled_rounded
            : Icons.two_wheeler_rounded,
        size: 38,
        color: _accentOf(context),
      ),
    );
    return Container(
      key: const ValueKey('rider-profile-vehicle'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _raisedOf(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _hairlineOf(context)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 92,
            height: 92,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: photo == null
                  ? Center(child: imagePlaceholder)
                  : Image.network(
                      photo,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) =>
                          progress == null
                          ? child
                          : Center(child: imagePlaceholder),
                      errorBuilder: (context, error, stack) =>
                          Center(child: imagePlaceholder),
                    ),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'YOUR RIDE',
                  style: TextStyle(
                    color: _mutedOf(context),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  name.isEmpty ? 'Vehicle details unavailable' : name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _inkOf(context),
                    fontSize: 15,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (type?.isNotEmpty == true) ...[
                  const SizedBox(height: 4),
                  Text(
                    type!,
                    style: TextStyle(
                      color: _mutedOf(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 7),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    if (color.isNotEmpty) _vehicleTag(context, 'Color: $color'),
                    _vehicleTag(
                      context,
                      plate == null ? 'Plate not shared' : 'Plate: $plate',
                    ),
                    if (passengerCount != null && passengerCount > 0)
                      _vehicleTag(
                        context,
                        passengerCount == 1
                            ? 'Capacity: 1 passenger'
                            : 'Capacity: $passengerCount passengers',
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _vehicleTag(BuildContext context, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: _recessOf(context),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: _inkOf(context),
        fontSize: 10,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _profileSectionTitle(BuildContext context, String title) => Text(
    title,
    style: TextStyle(
      color: _inkOf(context),
      fontSize: 17,
      fontWeight: FontWeight.w900,
      letterSpacing: -0.2,
    ),
  );

  Widget _plainInfoPanel(
    BuildContext context, {
    required IconData icon,
    required String text,
  }) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: _raisedOf(context),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: _hairlineOf(context)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: _accentOf(context)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: _inkOf(context), fontSize: 13, height: 1.4),
          ),
        ),
      ],
    ),
  );

  Widget _safetyBanner(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      key: const ValueKey('rider-profile-safety'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark
            ? _kStateVehicle.withValues(alpha: 0.14)
            : const Color(0xFFEAF6EF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? _kStateVehicle.withValues(alpha: 0.32)
              : const Color(0xFFC5E5D3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: _kStateVehicle.withValues(alpha: isDark ? 0.22 : 0.14),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              Icons.shield_outlined,
              size: 19,
              color: isDark
                  ? const Color(0xFF6EE7B7)
                  : const Color(0xFF1F6E43),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ride with confidence',
                  style: TextStyle(
                    color: isDark
                        ? const Color(0xFFA7F3D0)
                        : const Color(0xFF1A5636),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Check the driver and vehicle details before you start your trip.',
                  style: TextStyle(
                    color: isDark
                        ? const Color(0xFFCBD5E1)
                        : const Color(0xFF326247),
                    fontSize: 12,
                    height: 1.38,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// A photo, or the Rider's initials over a neutral disc, with the approval
  /// tick — the endpoint only answers for Riders an AEX has approved and who are
  /// online, so the tick is a fact rather than a claim.
  Widget _riderAvatar(
    BuildContext context, {
    required String? photo,
    required String name,
    required bool verified,
  }) {
    final initials = _initialsOf(name);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircleAvatar(
          radius: 31,
          backgroundColor: verified
              ? const Color(0xFF1877F2)
              : _hairlineOf(context),
          child: CircleAvatar(
            radius: verified ? 28 : 30,
            backgroundColor: _raisedOf(context),
            foregroundImage: photo == null ? null : NetworkImage(photo),
            onForegroundImageError: photo == null ? null : (_, _) {},
            child: photo == null && initials.isNotEmpty
                ? Text(
                    initials,
                    style: TextStyle(
                      color: _accentOf(context),
                      fontWeight: FontWeight.w900,
                    ),
                  )
                : Icon(Icons.person, color: _accentOf(context), size: 26),
          ),
        ),
        if (verified)
          Positioned(
            right: -2,
            bottom: -1,
            child: Container(
              key: const ValueKey('rider-profile-verified-badge'),
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: _surfaceOf(context),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.verified_rounded,
                size: 19,
                color: Color(0xFF1877F2),
              ),
            ),
          ),
      ],
    );
  }

  Widget _ratingPill(
    BuildContext context, {
    required double average,
    required int count,
  }) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: _recessOf(context),
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: _loOf(context).withValues(alpha: 0.4)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, size: 15, color: _kStateWaiting),
        const SizedBox(width: 4),
        Text(
          count == 0 ? 'New' : average.toStringAsFixed(1),
          style: TextStyle(
            color: _inkOf(context),
            fontSize: 12,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    ),
  );

  /// The legs of the trip about to be booked, pressed into the panel so they
  /// read as a read-out and not another key to press. Both are quoted at the
  /// city speed for this vehicle until the ride itself starts reporting
  /// movement, which is when the live ETAs on the ride card take over.
  Widget _tripSummary(BuildContext context) => _IoCard(
    radius: 20,
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
    child: Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _legColumn(
                context,
                caption: 'Pickup in',
                value: pickupEtaLabel ?? '—',
                note: distanceLabel.isEmpty
                    ? 'Locating Rider'
                    : '$distanceLabel from you',
                icon: Icons.near_me_rounded,
              ),
            ),
            Container(
              width: 1,
              height: 46,
              color: _hairlineOf(context),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _legColumn(
                context,
                caption: 'Drop-off in',
                value: canChoose ? (dropoffEtaLabel ?? '—') : 'Not set',
                note: tripDistanceLabel ?? 'After you choose one',
                icon: Icons.flag_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const _IoSeparator(),
        const SizedBox(height: 10),
        Row(
          children: [
            Icon(
              Icons.place_outlined,
              size: 17,
              color: canChoose ? _kStateAlert : _mutedOf(context),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                dropoffLabel ?? 'Search and choose your drop-off',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: canChoose ? _inkOf(context) : _mutedOf(context),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _legColumn(
    BuildContext context, {
    required String caption,
    required String value,
    required String note,
    required IconData icon,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Icon(icon, size: 13, color: _accentOf(context)),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _mutedOf(context),
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 3),
      Text(
        value,
        style: TextStyle(
          color: _inkOf(context),
          fontSize: 16,
          fontWeight: FontWeight.w900,
        ),
      ),
      Text(
        note,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: _mutedOf(context), fontSize: 11),
      ),
    ],
  );
}

/// Two letters for a Rider with no photo, so the avatar still marks a person
/// rather than a silhouette.
String _initialsOf(String name) {
  final words = name.trim().split(RegExp(r'\s+'))
    ..removeWhere((word) => word.isEmpty);
  if (words.isEmpty) return '';
  if (words.length == 1) return words.first[0].toUpperCase();
  return (words.first[0] + words.last[0]).toUpperCase();
}

String? _firstNonEmptyString(Iterable<Object?> values) {
  for (final value in values) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
  }
  return null;
}

class _RiderReviewsCarousel extends StatefulWidget {
  const _RiderReviewsCarousel({required this.reviews, required this.photoUrl});

  final List<Map<String, dynamic>> reviews;
  final String? Function(Object? path) photoUrl;

  @override
  State<_RiderReviewsCarousel> createState() => _RiderReviewsCarouselState();
}

class _RiderReviewsCarouselState extends State<_RiderReviewsCarousel> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.reviews.isEmpty) return const SizedBox.shrink();
    final review = widget.reviews[_index];
    final name =
        review['commuter_name'] is String &&
            (review['commuter_name'] as String).trim().isNotEmpty
        ? (review['commuter_name'] as String).trim()
        : 'Passenger';
    final comment = review['comment'] is String
        ? (review['comment'] as String).trim()
        : '';
    final rating = _intValue(review['rating']).clamp(0, 5);
    final photo = widget.photoUrl(review['commuter_photo_path']);
    final date = _riderReviewDateLabel(review['created_at']);
    return Column(
      key: const ValueKey('rider-review-carousel'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          child: KeyedSubtree(
            key: ValueKey('rider-review-card-$_index'),
            child: _IoCard(
              radius: 18,
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 19,
                        backgroundColor: _tintOf(context, _accentOf(context)),
                        foregroundImage: photo == null
                            ? null
                            : NetworkImage(photo),
                        onForegroundImageError: photo == null
                            ? null
                            : (_, _) {},
                        child: photo == null
                            ? Text(
                                _initialsOf(name),
                                style: TextStyle(
                                  color: _accentOf(context),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _inkOf(context),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (date.isNotEmpty)
                        Text(
                          date,
                          style: TextStyle(
                            color: _mutedOf(context),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      ...List.generate(
                        5,
                        (index) => Icon(
                          index < rating
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 16,
                          color: _kStateWaiting,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$rating.0',
                        style: TextStyle(
                          color: _inkOf(context),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  if (comment.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      comment,
                      style: TextStyle(
                        color: _inkOf(context),
                        fontSize: 13,
                        height: 1.45,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              key: const ValueKey('rider-review-previous'),
              tooltip: 'Previous review',
              onPressed: _index > 0 ? () => setState(() => _index -= 1) : null,
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 16),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: _raisedOf(context),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: _hairlineOf(context)),
              ),
              child: Text(
                '${_index + 1} / ${widget.reviews.length}',
                style: TextStyle(
                  color: _mutedOf(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              key: const ValueKey('rider-review-next'),
              tooltip: 'Next review',
              onPressed: _index < widget.reviews.length - 1
                  ? () => setState(() => _index += 1)
                  : null,
              icon: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            ),
          ],
        ),
      ],
    );
  }
}

String _riderReviewDateLabel(Object? value) {
  if (value is! String || value.isEmpty) return '';
  final parsed = DateTime.tryParse(value);
  if (parsed == null) return value;
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${parsed.day} ${months[parsed.month - 1]} ${parsed.year}';
}

class _RiderDetailStat extends StatelessWidget {
  const _RiderDetailStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _inkOf(context),
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: _mutedOf(context),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _MapLabelPill extends StatelessWidget {
  const _MapLabelPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: _mapPillOf(context),
      borderRadius: const BorderRadius.all(Radius.circular(8)),
      boxShadow: [
        BoxShadow(
          color: _loOf(context).withValues(alpha: 0.22),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: _mapInkOf(context),
        ),
      ),
    ),
  );
}

/// Says what the map knows about the current position when it is not simply
/// good: no reading yet, or one the device can only place roughly.
class _LocationHintBanner extends StatelessWidget {
  const _LocationHintBanner(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return _NeuSurface(
      radius: 12,
      depth: 5,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.travel_explore, size: 13, color: _accentOf(context)),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: _inkOf(context),
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorMessage extends StatelessWidget {
  const _ErrorMessage(this.message);
  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.error.withValues(alpha: 0.28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              Icons.error_outline_rounded,
              size: 18,
              color: scheme.error,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: scheme.onErrorContainer,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingOverlay extends StatelessWidget {
  const _LoadingOverlay({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ModalBarrier(
          key: ValueKey('loading-overlay-barrier'),
          color: Color(0x66000000),
          dismissible: false,
        ),
        Center(
          child: Semantics(
            container: true,
            liveRegion: true,
            label: message,
            child: RepaintBoundary(
              child: Lottie.asset(
                'assets/loading.lottie',
                key: const ValueKey('loading-overlay-animation'),
                width: 200,
                height: 200,
                fit: BoxFit.contain,
                repeat: true,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

DateTime _requestExpiryAt(Map<String, dynamic> request) =>
    _parseUtcTimestamp(request['expires_at']) ??
    DateTime.now().toUtc().add(const Duration(seconds: 30));

class RideRequestExpiryIndicator extends StatefulWidget {
  const RideRequestExpiryIndicator({
    required this.requestId,
    required this.expiresAt,
    this.onExpired,
    this.labelBuilder,
    this.compact = false,
    this.textOnly = false,
    super.key,
  });

  final int requestId;
  final DateTime expiresAt;
  final VoidCallback? onExpired;
  final String Function(int seconds)? labelBuilder;
  final bool compact;
  final bool textOnly;

  @override
  State<RideRequestExpiryIndicator> createState() =>
      _RideRequestExpiryIndicatorState();
}

class _RideRequestExpiryIndicatorState
    extends State<RideRequestExpiryIndicator> {
  Timer? _timer;
  Duration _remaining = Duration.zero;
  DateTime? _lastTickAt;
  bool _expiryNotified = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void didUpdateWidget(covariant RideRequestExpiryIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.expiresAt != oldWidget.expiresAt) {
      _timer?.cancel();
      _expiryNotified = false;
      _startTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    final now = DateTime.now().toUtc();
    _remaining = widget.expiresAt.difference(now);
    if (_remaining <= Duration.zero) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _notifyExpired());
      return;
    }
    _lastTickAt = now;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final now = DateTime.now().toUtc();
      final elapsed = now.difference(_lastTickAt!);
      _lastTickAt = now;
      final elapsedForTick = elapsed >= const Duration(milliseconds: 750)
          ? elapsed
          : const Duration(seconds: 1);
      setState(() {
        _remaining -= elapsedForTick;
        if (_remaining.isNegative) _remaining = Duration.zero;
      });
      if (_remaining == Duration.zero) {
        _timer?.cancel();
        _notifyExpired();
      }
    });
  }

  void _notifyExpired() {
    if (!mounted || _expiryNotified) return;
    _expiryNotified = true;
    widget.onExpired?.call();
  }

  @override
  Widget build(BuildContext context) {
    final milliseconds = _remaining.inMilliseconds.clamp(0, 30000);
    final seconds = (_remaining.inMilliseconds / 1000).ceil().clamp(0, 30);
    final accent = seconds <= 5 ? _kStateAlert : _accentOf(context);
    final size = widget.compact ? 36.0 : 44.0;
    final labelBuilder = widget.labelBuilder;
    if (widget.textOnly) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return Semantics(
        key: ValueKey('ride-request-countdown-${widget.requestId}'),
        label: seconds == 0
            ? 'Ride request expired'
            : 'Ride request expires in $seconds seconds',
        child: Text(
          '$seconds',
          key: ValueKey('ride-request-countdown-value-${widget.requestId}'),
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black,
            fontSize: 26,
            fontWeight: FontWeight.w900,
          ),
        ),
      );
    }
    final indicator = SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: milliseconds / 30000,
              strokeWidth: widget.compact ? 2.5 : 3,
              color: accent,
              backgroundColor: accent.withValues(alpha: 0.18),
            ),
          ),
          Text(
            '$seconds',
            key: ValueKey('ride-request-countdown-value-${widget.requestId}'),
            style: TextStyle(
              color: accent,
              fontSize: widget.compact ? 12 : 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
    return Semantics(
      key: ValueKey('ride-request-countdown-${widget.requestId}'),
      label: seconds == 0
          ? 'Ride request expired'
          : 'Ride request expires in $seconds seconds',
      child: labelBuilder == null
          ? indicator
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                indicator,
                const SizedBox(width: 8),
                Flexible(
                  fit: FlexFit.loose,
                  child: Text(
                    labelBuilder(seconds),
                    key: ValueKey(
                      'ride-request-countdown-label-${widget.requestId}',
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: seconds <= 5 ? accent : _inkOf(context),
                      fontSize: widget.compact ? 12 : 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

const String _kCommuterRequestWaitingAnimationUrl =
    'https://lottie.host/611d3964-f7b3-4c28-bc42-ade1a836b1b2/3jpuMWVBgD.lottie';

class _CommuterRequestWaitingPopup extends StatefulWidget {
  const _CommuterRequestWaitingPopup({
    required this.requestId,
    required this.expiresAt,
    required this.onExpired,
    required this.onCancel,
  });

  final int requestId;
  final DateTime expiresAt;
  final VoidCallback onExpired;
  final VoidCallback onCancel;

  @override
  State<_CommuterRequestWaitingPopup> createState() =>
      _CommuterRequestWaitingPopupState();
}

class _CommuterRequestWaitingPopupState
    extends State<_CommuterRequestWaitingPopup> {
  late bool _expired;

  @override
  void initState() {
    super.initState();
    _expired = !widget.expiresAt.isAfter(DateTime.now().toUtc());
    if (_expired) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onExpired();
      });
    }
  }

  @override
  void didUpdateWidget(covariant _CommuterRequestWaitingPopup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.requestId != oldWidget.requestId ||
        widget.expiresAt != oldWidget.expiresAt) {
      _expired = !widget.expiresAt.isAfter(DateTime.now().toUtc());
    }
  }

  void _dismiss() {
    if (!mounted || _expired) return;
    setState(() => _expired = true);
    widget.onExpired();
  }

  @override
  Widget build(BuildContext context) {
    if (_expired) return const SizedBox.shrink();
    final animationSize = min(320.0, MediaQuery.sizeOf(context).width - 40);
    return Semantics(
      key: ValueKey('commuter-waiting-popup-${widget.requestId}'),
      label: 'Waiting for a Rider',
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ModalBarrier(dismissible: false, color: Color(0xA3000000)),
          Center(
            child: SafeArea(
              minimum: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: animationSize,
                    height: animationSize,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Lottie.network(
                          _kCommuterRequestWaitingAnimationUrl,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => Center(
                            child: Text(
                              'Waiting for a Rider',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        RideRequestExpiryIndicator(
                          key: ValueKey(
                            'commuter-waiting-timer-${widget.requestId}',
                          ),
                          requestId: widget.requestId,
                          expiresAt: widget.expiresAt,
                          textOnly: true,
                          onExpired: _dismiss,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? const Color(0xFF1A222E)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white.withValues(alpha: 0.14)
                            : Colors.black.withValues(alpha: 0.08),
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x3D000000),
                          blurRadius: 20,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _accentOf(context),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            'Wait for the Rider to accept your Request',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color:
                                  Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? Colors.white
                                  : const Color(0xFF0F172A),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _kStateAlert.withValues(alpha: 0.34),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: IconButton.filled(
                      key: ValueKey(
                        'commuter-waiting-cancel-${widget.requestId}',
                      ),
                      tooltip: 'Cancel request',
                      onPressed: widget.onCancel,
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.96),
                        foregroundColor: _kStateAlert,
                        fixedSize: const Size(56, 56),
                        side: BorderSide(
                          color: _kStateAlert.withValues(alpha: 0.25),
                          width: 1.5,
                        ),
                      ),
                      icon: const Icon(Icons.close_rounded, size: 28),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
