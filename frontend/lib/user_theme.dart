part of 'main.dart';

// ---------------------------------------------------------------------------
// PER-USER THEME CUSTOMIZATION
// ---------------------------------------------------------------------------
// Users can pick any accent color for their own account. The choice is stored
// in FlutterSecureStorage as a hex string under the key
// `ibs-user-accent-{userId}`. The rest of the palette — surface, ink, map,
// etc. — still follows the global light/dark toggle; only the accent (and the
// colors that are derived from it: `onAccent`, `recess`, `hi`) change.
//
// The widget tree under a RoleHome wraps in a _UserTheme InheritedWidget that
// replaces the app-level _Pal extension with a per-user one. The color-
// accessor helpers (_accentOf, _surfaceOf …) already read from Theme.of so
// they pick up the override automatically.
// ---------------------------------------------------------------------------

/// Preset palette choices shown in the theme picker. Each entry has an accent
/// color; the rest of the light/dark palette is generated automatically.
const List<({String label, Color accent})> _kThemePresets = [
  (label: 'Blue (default)', accent: Color(0xFF1D63D8)),
  (label: 'Indigo', accent: Color(0xFF4338CA)),
  (label: 'Violet', accent: Color(0xFF7C3AED)),
  (label: 'Pink', accent: Color(0xFFDB2777)),
  (label: 'Rose', accent: Color(0xFFE11D48)),
  (label: 'Orange', accent: Color(0xFFEA580C)),
  (label: 'Amber', accent: Color(0xFFD97706)),
  (label: 'Green', accent: Color(0xFF16A34A)),
  (label: 'Teal', accent: Color(0xFF0D9488)),
  (label: 'Cyan', accent: Color(0xFF0891B2)),
  (label: 'Sky', accent: Color(0xFF0284C7)),
  (label: 'Slate', accent: Color(0xFF475569)),
];

/// The default brand accent from [_Pal.light].
const Color _kDefaultAccent = Color(0xFF1D63D8);

/// Derives a full [_Pal] by swapping only the accent-related fields. The
/// surface/ink/muted roles stay on their dark or light base.
_Pal _palWithAccent(Color accent, Brightness brightness) {
  final base = brightness == Brightness.dark ? _Pal.dark : _Pal.light;
  // onAccent: pick white if the accent is dark enough, black otherwise.
  final luminance = accent.computeLuminance();
  final onAccent = luminance < 0.35 ? const Color(0xFFFFFFFF) : const Color(0xFF0C1219);
  return base.copyWith(
    accent: accent,
    onAccent: onAccent,
  );
}

/// Builds a full [ThemeData] with [accent] swapped in. Light/dark base chosen
/// from [brightness].
ThemeData appThemeWithAccent(Color accent, Brightness brightness) {
  final pal = _palWithAccent(accent, brightness);
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: accent,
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
    error: dark ? const Color(0xFFFF8A80) : const Color(0xFFBE3428),
    onError: dark ? const Color(0xFF420E09) : const Color(0xFFFFFFFF),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: brightness == Brightness.dark
        ? pal.surface
        : const Color(0xFFF2F5F9),
    splashFactory: InkRipple.splashFactory,
    extensions: [pal],
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        borderSide: BorderSide(color: pal.muted.withValues(alpha: 0.45)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        borderSide: BorderSide(color: pal.muted.withValues(alpha: 0.32)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        borderSide: BorderSide(color: pal.accent, width: 1.8),
      ),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      labelStyle: TextStyle(letterSpacing: 0.3, color: pal.muted),
      hintStyle: TextStyle(color: pal.muted),
      iconColor: pal.muted,
      filled: true,
      fillColor: pal.surface.withValues(alpha: dark ? 0.6 : 0.5),
    ),
    cardTheme: CardThemeData(
      color: pal.raised,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: pal.muted.withValues(alpha: 0.3),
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
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(26)),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: pal.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: _kModalSheetShape,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: pal.ink,
      contentTextStyle: TextStyle(color: pal.surface, fontSize: 13.5),
      behavior: SnackBarBehavior.floating,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: pal.accent,
      linearTrackColor: pal.muted.withValues(alpha: 0.25),
      circularTrackColor: pal.muted.withValues(alpha: 0.25),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: pal.accent,
        foregroundColor: pal.onAccent,
        disabledBackgroundColor: pal.muted.withValues(alpha: 0.35),
        disabledForegroundColor: pal.surface,
        shape: _kBtnShape,
        padding:
            const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        minimumSize: const Size(0, 50),
        elevation: 0,
        shadowColor: pal.lo,
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 15,
          letterSpacing: 0.2,
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: pal.raised,
        foregroundColor: pal.ink,
        shape: _kBtnShape,
        padding:
            const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        minimumSize: const Size(0, 50),
        elevation: 3,
        shadowColor: pal.lo,
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 15,
          letterSpacing: 0.2,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: pal.ink,
        side: BorderSide(color: pal.muted.withValues(alpha: 0.55)),
        shape: _kBtnShape,
        padding:
            const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        minimumSize: const Size(0, 50),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 15,
          letterSpacing: 0.2,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: pal.accent,
        shape: _kBtnShape,
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 14,
          letterSpacing: 0.2,
        ),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
          foregroundColor: pal.ink, shape: _kBtnShape),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: pal.raised,
      foregroundColor: pal.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: pal.ink,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// THEME CUSTOMIZATION CARD (shown on profile pages)
// ---------------------------------------------------------------------------

class _ThemeCustomizationCard extends StatelessWidget {
  const _ThemeCustomizationCard({
    required this.locale,
    required this.accentColor,
    required this.darkMode,
    required this.onSave,
    required this.onReset,
  });

  final String locale;
  final Color accentColor;
  final bool darkMode;
  final ValueChanged<Color> onSave;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return _IoCard(
      radius: 18,
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: accentColor,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Icon(
              Icons.palette_outlined,
              color: accentColor.computeLuminance() < 0.35
                  ? Colors.white
                  : Colors.black87,
              size: 20,
            ),
          ),
        ),
        title: Text(
          _tr(locale, 'theme_customization'),
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: _inkOf(context),
          ),
        ),
        subtitle: Text(
          _tr(locale, 'theme_customization_subtitle'),
          style: TextStyle(color: _mutedOf(context)),
        ),
        trailing: Icon(Icons.chevron_right, color: _mutedOf(context)),
        onTap: () => unawaited(
          _showThemeCustomizer(context),
        ),
      ),
    );
  }

  Future<void> _showThemeCustomizer(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: _surfaceOf(context),
      shape: _kModalSheetShape,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.88,
      ),
      builder: (_) => _ThemeCustomizerSheet(
        locale: locale,
        initialAccent: accentColor,
        darkMode: darkMode,
        onSave: (color) {
          onSave(color);
          Navigator.of(context).pop();
        },
        onReset: () {
          onReset();
          Navigator.of(context).pop();
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// THEME CUSTOMIZER SHEET
// ---------------------------------------------------------------------------

class _ThemeCustomizerSheet extends StatefulWidget {
  const _ThemeCustomizerSheet({
    required this.locale,
    required this.initialAccent,
    required this.darkMode,
    required this.onSave,
    required this.onReset,
  });

  final String locale;
  final Color initialAccent;
  final bool darkMode;
  final ValueChanged<Color> onSave;
  final VoidCallback onReset;

  @override
  State<_ThemeCustomizerSheet> createState() => _ThemeCustomizerSheetState();
}

class _ThemeCustomizerSheetState extends State<_ThemeCustomizerSheet> {
  late Color _accent;
  late double _r;
  late double _g;
  late double _b;

  @override
  void initState() {
    super.initState();
    _accent = widget.initialAccent;
    _r = _accent.r.toDouble();
    _g = _accent.g.toDouble();
    _b = _accent.b.toDouble();
  }

  void _updateFromRgb() {
    setState(() {
      _accent = Color.fromARGB(255, _r.round(), _g.round(), _b.round());
    });
  }

  void _selectPreset(Color color) {
    setState(() {
      _accent = color;
      _r = color.r.toDouble();
      _g = color.g.toDouble();
      _b = color.b.toDouble();
    });
  }

  bool get _isDefault =>
      _accent.toARGB32() == _kDefaultAccent.toARGB32();

  /// An inline mini preview of how the accent color looks on the UI.
  Widget _buildPreview(BuildContext context) {
    final onAccent = _accent.computeLuminance() < 0.35
        ? Colors.white
        : Colors.black87;
    return _IoCard(
      radius: 16,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _tr(widget.locale, 'preview'),
            style: TextStyle(
              color: _mutedOf(context),
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              // Accent button sample
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: _accent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  _tr(widget.locale, 'request_ride'),
                  style: TextStyle(
                    color: onAccent,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Icon sample
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _accent.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    Icons.two_wheeler,
                    color: _accent,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Chip sample
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _accent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.local_taxi, color: onAccent, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '3',
                      style: TextStyle(
                        color: onAccent,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRgbSlider({
    required String label,
    required Color trackColor,
    required double value,
    required ValueChanged<double> onChanged,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 16,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: trackColor,
            ),
          ),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: trackColor,
              thumbColor: trackColor,
              overlayColor: trackColor.withValues(alpha: 0.2),
              inactiveTrackColor: trackColor.withValues(alpha: 0.2),
              trackHeight: 4,
              thumbShape:
                  const RoundSliderThumbShape(enabledThumbRadius: 10),
            ),
            child: Slider(
              min: 0,
              max: 255,
              value: value,
              onChanged: (v) {
                onChanged(v);
                _updateFromRgb();
              },
            ),
          ),
        ),
        SizedBox(
          width: 32,
          child: Text(
            value.round().toString(),
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 11,
              color: _mutedOf(context),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.locale;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _tr(l, 'customize_theme'),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: _inkOf(context),
            ),
          ),
          const SizedBox(height: 16),

          // Live preview
          _buildPreview(context),
          const SizedBox(height: 16),

          // Preset grid
          Text(
            _tr(l, 'preset_themes'),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _mutedOf(context),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final preset in _kThemePresets)
                GestureDetector(
                  onTap: () => _selectPreset(preset.accent),
                  child: Tooltip(
                    message: preset.label,
                    child: AnimatedContainer(
                      duration: _kNeumorphMotion,
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: preset.accent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _accent.toARGB32() == preset.accent.toARGB32()
                              ? _inkOf(context)
                              : Colors.transparent,
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: preset.accent.withValues(alpha: 0.4),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: _accent.toARGB32() == preset.accent.toARGB32()
                          ? Center(
                              child: Icon(
                                Icons.check,
                                size: 16,
                                color: preset.accent.computeLuminance() < 0.35
                                    ? Colors.white
                                    : Colors.black87,
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // RGB sliders
          Text(
            _tr(l, 'accent_color'),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _mutedOf(context),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          _buildRgbSlider(
            label: 'R',
            trackColor: const Color(0xFFCF3B34),
            value: _r,
            onChanged: (v) => setState(() => _r = v),
          ),
          _buildRgbSlider(
            label: 'G',
            trackColor: const Color(0xFF189A5B),
            value: _g,
            onChanged: (v) => setState(() => _g = v),
          ),
          _buildRgbSlider(
            label: 'B',
            trackColor: const Color(0xFF1D63D8),
            value: _b,
            onChanged: (v) => setState(() => _b = v),
          ),

          const SizedBox(height: 20),

          // Action buttons
          FilledButton.icon(
            onPressed: () => widget.onSave(_accent),
            icon: const Icon(Icons.check),
            label: Text(_tr(l, 'save_as_default')),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _isDefault ? null : widget.onReset,
            icon: const Icon(Icons.restart_alt),
            label: Text(_tr(l, 'reset_theme')),
          ),
        ],
      ),
    );
  }
}
