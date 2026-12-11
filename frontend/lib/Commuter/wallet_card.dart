part of '../main.dart';

// ---------------------------------------------------------------------------
// WALLET CARD CUSTOMIZATION & INTERACTIVE 3D DETAIL SCREEN
// ---------------------------------------------------------------------------

@immutable
class _WalletCardThemePreset {
  const _WalletCardThemePreset({
    required this.id,
    required this.name,
    required this.gradientColors,
    required this.backdropColors,
    required this.accentColor,
    required this.lightText,
    this.gradientStops,
    this.isClassic = false,
  });

  final String id;
  final String name;
  final List<Color> gradientColors;
  final List<double>? gradientStops;
  final List<Color> backdropColors;
  final Color accentColor;
  final bool lightText;
  final bool isClassic;
}

const List<_WalletCardThemePreset> _kWalletCardPresets = [
  _WalletCardThemePreset(
    id: 'classic',
    name: 'Classic',
    gradientColors: [Color(0xFFFFFFFF), Color(0xFFF4F8FC), Color(0xFFFFFFFF)],
    backdropColors: [Color(0xFF0D1726), Color(0xFF1A2F4B)],
    accentColor: Color(0xFF234F75),
    lightText: false,
    isClassic: true,
  ),
  _WalletCardThemePreset(
    id: 'aurora',
    name: 'Aurora',
    gradientColors: [
      Color(0xFF5B3EFF),
      Color(0xFF7B61FF),
      Color(0xFF9F7BFF),
      Color(0xFF5674FF),
    ],
    gradientStops: [0.0, 0.36, 0.72, 1.0],
    backdropColors: [Color(0xFF120C32), Color(0xFF241761)],
    accentColor: Color(0xFF6D52FF),
    lightText: true,
  ),
  _WalletCardThemePreset(
    id: 'midnight',
    name: 'Midnight',
    gradientColors: [
      Color(0xFF101524),
      Color(0xFF1B233D),
      Color(0xFF283459),
      Color(0xFF12182B),
    ],
    gradientStops: [0.0, 0.38, 0.72, 1.0],
    backdropColors: [Color(0xFF090C14), Color(0xFF172038)],
    accentColor: Color(0xFF4F6BF6),
    lightText: true,
  ),
  _WalletCardThemePreset(
    id: 'sunset',
    name: 'Sunset',
    gradientColors: [
      Color(0xFFD93B8E),
      Color(0xFFF25C66),
      Color(0xFFFF8C5A),
      Color(0xFFFFB56B),
    ],
    gradientStops: [0.0, 0.36, 0.72, 1.0],
    backdropColors: [Color(0xFF250D22), Color(0xFF42182C)],
    accentColor: Color(0xFFF25C66),
    lightText: true,
  ),
  _WalletCardThemePreset(
    id: 'ocean',
    name: 'Ocean',
    gradientColors: [
      Color(0xFF0A3D78),
      Color(0xFF0D7693),
      Color(0xFF15A6B5),
      Color(0xFF38BDF8),
    ],
    gradientStops: [0.0, 0.38, 0.74, 1.0],
    backdropColors: [Color(0xFF071A29), Color(0xFF0D354D)],
    accentColor: Color(0xFF0EA5E9),
    lightText: true,
  ),
  _WalletCardThemePreset(
    id: 'forest',
    name: 'Forest',
    gradientColors: [
      Color(0xFF0A3B28),
      Color(0xFF126E45),
      Color(0xFF1F9D63),
      Color(0xFF34D399),
    ],
    gradientStops: [0.0, 0.36, 0.72, 1.0],
    backdropColors: [Color(0xFF071C14), Color(0xFF0F3926)],
    accentColor: Color(0xFF16A34A),
    lightText: true,
  ),
  _WalletCardThemePreset(
    id: 'prism',
    name: 'Prism',
    gradientColors: [
      Color(0xFF4B6BFF),
      Color(0xFF4CC9F0),
      Color(0xFFF472B6),
      Color(0xFFFB923C),
      Color(0xFFFACC15),
    ],
    gradientStops: [0.0, 0.28, 0.56, 0.80, 1.0],
    backdropColors: [Color(0xFF140D32), Color(0xFF2B1A54)],
    accentColor: Color(0xFF7C3AED),
    lightText: true,
  ),
];

const List<Color> _kWalletCustomPalette = [
  Color(0xFF5B3EFF),
  Color(0xFF2563EB),
  Color(0xFF0891B2),
  Color(0xFF0D9488),
  Color(0xFF16A34A),
  Color(0xFFCA8A04),
  Color(0xFFEA580C),
  Color(0xFFE11D48),
  Color(0xFFDB2777),
  Color(0xFF9333EA),
  Color(0xFF1E293B),
  Color(0xFF0F172A),
];

@immutable
class _WalletCardConfig {
  const _WalletCardConfig({
    this.designId = 'classic',
    this.customStartColor = 0xFF4F46E5,
    this.customEndColor = 0xFFEC4899,
    this.customTitle = '',
    this.frozen = false,
    this.monthlyLimit = 3000.0,
    this.onlinePayments = true,
    this.contactless = true,
    this.topupTransfers = true,
    this.spendingAlerts = true,
  });

  final String designId;
  final int customStartColor;
  final int customEndColor;
  final String customTitle;
  final bool frozen;
  final double monthlyLimit;
  final bool onlinePayments;
  final bool contactless;
  final bool topupTransfers;
  final bool spendingAlerts;

  bool get isCustom => designId == 'custom';

  _WalletCardThemePreset get preset {
    if (isCustom) {
      final start = Color(customStartColor);
      final end = Color(customEndColor);
      final mid = Color.lerp(start, end, 0.5) ?? start;
      final bgDark = Color.lerp(const Color(0xFF090C18), start, 0.24)!;
      final bgMid = Color.lerp(const Color(0xFF13182E), end, 0.22)!;
      final avgLuminance =
          (start.computeLuminance() + end.computeLuminance()) * 0.5;
      return _WalletCardThemePreset(
        id: 'custom',
        name: 'Custom',
        gradientColors: [start, mid, end],
        backdropColors: [bgDark, bgMid],
        accentColor: start,
        lightText: avgLuminance < 0.62,
      );
    }
    for (final item in _kWalletCardPresets) {
      if (item.id == designId) return item;
    }
    return _kWalletCardPresets.first;
  }

  _WalletCardConfig copyWith({
    String? designId,
    int? customStartColor,
    int? customEndColor,
    String? customTitle,
    bool? frozen,
    double? monthlyLimit,
    bool? onlinePayments,
    bool? contactless,
    bool? topupTransfers,
    bool? spendingAlerts,
  }) {
    return _WalletCardConfig(
      designId: designId ?? this.designId,
      customStartColor: customStartColor ?? this.customStartColor,
      customEndColor: customEndColor ?? this.customEndColor,
      customTitle: customTitle ?? this.customTitle,
      frozen: frozen ?? this.frozen,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      onlinePayments: onlinePayments ?? this.onlinePayments,
      contactless: contactless ?? this.contactless,
      topupTransfers: topupTransfers ?? this.topupTransfers,
      spendingAlerts: spendingAlerts ?? this.spendingAlerts,
    );
  }

  Map<String, dynamic> toJson() => {
    'designId': designId,
    'customStartColor': customStartColor,
    'customEndColor': customEndColor,
    'customTitle': customTitle,
    'frozen': frozen,
    'monthlyLimit': monthlyLimit,
    'onlinePayments': onlinePayments,
    'contactless': contactless,
    'topupTransfers': topupTransfers,
    'spendingAlerts': spendingAlerts,
  };

  factory _WalletCardConfig.fromJson(Map<String, dynamic> json) {
    final limitRaw = json['monthlyLimit'];
    final limit = limitRaw is num
        ? limitRaw.toDouble().clamp(500.0, 100000.0)
        : 3000.0;
    return _WalletCardConfig(
      designId: json['designId'] is String
          ? json['designId'] as String
          : 'classic',
      customStartColor: json['customStartColor'] is int
          ? json['customStartColor'] as int
          : 0xFF4F46E5,
      customEndColor: json['customEndColor'] is int
          ? json['customEndColor'] as int
          : 0xFFEC4899,
      customTitle: json['customTitle'] is String
          ? json['customTitle'] as String
          : '',
      frozen: json['frozen'] == true,
      monthlyLimit: limit,
      onlinePayments: json['onlinePayments'] != false,
      contactless: json['contactless'] != false,
      topupTransfers: json['topupTransfers'] != false,
      spendingAlerts: json['spendingAlerts'] != false,
    );
  }
}

/// Formats a deterministic, readable 16-digit IBS-Rides Wallet card number
/// derived from the user's account ID so every account gets a stable card face.
({String full, String masked, String cvv, String pin, String expiry})
_walletCardCredentials(Map<String, dynamic> user) {
  final rawId = _intValue(user['id']);
  final seed = rawId > 0 ? rawId : 1042;
  final g2 = ((seed * 37 + 7120) % 9000 + 1000).toString();
  final g3 = ((seed * 83 + 1480) % 9000 + 1000).toString();
  final g4 = ((seed * 59 + 8920) % 9000 + 1000).toString();
  final cvv = ((seed * 29 + 352) % 900 + 100).toString();
  final pin = ((seed * 73 + 4190) % 9000 + 1000).toString();
  return (
    full: '4921 $g2 $g3 $g4',
    masked: '••••  ••••  ••••  $g4',
    cvv: cvv,
    pin: pin,
    expiry: '08/32',
  );
}

String _walletCardHolderName(Map<String, dynamic> user) {
  final parts = [user['first_name'], user['last_name']]
      .whereType<String>()
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  if (parts.isNotEmpty) return parts.join(' ').toUpperCase();
  final email = (user['email'] as String?)?.trim();
  if (email != null && email.isNotEmpty) {
    return email.split('@').first.toUpperCase();
  }
  return 'IBS MEMBER';
}

String _formatWalletMoney(double amount, {bool decimals = false}) {
  final fixed = decimals
      ? amount.toStringAsFixed(2)
      : amount.round().toString();
  final parts = fixed.split('.');
  final grouped = parts.first.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return parts.length == 1 ? '₱$grouped' : '₱$grouped.${parts.last}';
}

// ---------------------------------------------------------------------------
// SHARED FRONT & BACK WALLET CARD SURFACES
// ---------------------------------------------------------------------------

class _WalletCardSurface extends StatelessWidget {
  const _WalletCardSurface({
    required this.month,
    required this.formattedBalance,
    required this.balanceVisible,
    required this.accountLabel,
    required this.config,
    this.cardholderName,
    this.showBalanceVisibilityToggle = false,
    this.onToggleBalanceVisibility,
    this.onTopUp,
    this.freezeProgress = 0.0,
    this.sheenOffset = 0.0,
    this.showCompactFrozenBadge = false,
  });

  final String month;
  final String formattedBalance;
  final bool balanceVisible;
  final String accountLabel;
  final _WalletCardConfig config;
  final String? cardholderName;
  final bool showBalanceVisibilityToggle;
  final VoidCallback? onToggleBalanceVisibility;
  final VoidCallback? onTopUp;
  final double freezeProgress;
  final double sheenOffset;
  final bool showCompactFrozenBadge;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final preset = config.preset;
    final useClassicDark = preset.isClassic && dark;
    final lightForeground = preset.isClassic ? dark : preset.lightText;

    final List<Color> bgColors = preset.isClassic
        ? (useClassicDark
              ? const [Color(0xFF101A29), Color(0xFF080D16), Color(0xFF10192A)]
              : const [Color(0xFFFFFFFF), Color(0xFFF4F8FC), Color(0xFFFFFFFF)])
        : preset.gradientColors;

    final Color titleColor = preset.isClassic
        ? (dark ? const Color(0xFFF4F1E8) : const Color(0xFF234F75))
        : (lightForeground ? Colors.white : const Color(0xFF102033));
    final Color secondaryColor = preset.isClassic
        ? (dark ? const Color(0xFFA8B5C6) : const Color(0xFF60758A))
        : (lightForeground
              ? Colors.white.withValues(alpha: 0.78)
              : const Color(0xFF334155));
    final Color balanceColor = preset.isClassic
        ? (dark ? Colors.white : const Color(0xFF173B5B))
        : (lightForeground ? Colors.white : const Color(0xFF0F172A));
    final Color ampersandColor = preset.isClassic
        ? (dark ? titleColor : const Color(0xFF57965A))
        : (lightForeground
              ? Colors.white.withValues(alpha: 0.88)
              : const Color(0xFF1D4ED8));

    final cardTitle = config.customTitle.trim().isEmpty
        ? 'Load Balance'
        : config.customTitle.trim();

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: bgColors,
            stops: preset.isClassic ? null : preset.gradientStops,
          ),
          border: preset.isClassic && !dark
              ? Border.all(color: const Color(0xFFD6E0E9), width: 1)
              : Border.all(
                  color: Colors.white.withValues(alpha: 0.18),
                  width: 0.9,
                ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _WalletCardPatternPainter(
                  dark: lightForeground,
                  colorful: !preset.isClassic,
                ),
              ),
            ),
            if (!preset.isClassic)
              Positioned(
                top: -42,
                right: -28,
                child: IgnorePointer(
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.22),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(19, 13, 16, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      RichText(
                        text: TextSpan(
                          style: TextStyle(
                            color: titleColor,
                            fontSize: 23,
                            height: 1,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1,
                          ),
                          children: [
                            const TextSpan(text: 'A'),
                            TextSpan(
                              text: '&',
                              style: TextStyle(color: ampersandColor),
                            ),
                            const TextSpan(text: 'C'),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'ASSURANCES & COMMUNITIES',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: secondaryColor,
                            fontSize: 8,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.05,
                          ),
                        ),
                      ),
                      if (showCompactFrozenBadge && config.frozen) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          margin: const EdgeInsets.only(right: 6),
                          decoration: BoxDecoration(
                            color: lightForeground
                                ? Colors.white.withValues(alpha: 0.22)
                                : const Color(0xFFDBEAFE),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.ac_unit_rounded,
                                size: 10,
                                color: lightForeground
                                    ? Colors.white
                                    : const Color(0xFF1D4ED8),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                'FROZEN',
                                style: TextStyle(
                                  color: lightForeground
                                      ? Colors.white
                                      : const Color(0xFF1D4ED8),
                                  fontSize: 7.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      Text(
                        accountLabel,
                        key: ValueKey(
                          'commuter-wallet-${accountLabel.toLowerCase()}',
                        ),
                        style: TextStyle(
                          color: secondaryColor,
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (onTopUp != null)
                        IconButton(
                          key: const ValueKey('rider-load-topup'),
                          tooltip: 'Top up points',
                          visualDensity: VisualDensity.compact,
                          onPressed: onTopUp,
                          icon: Icon(
                            Icons.add_card_rounded,
                            color: titleColor,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    cardTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: titleColor,
                      fontSize: 14,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    '$month · Account Summary',
                    style: TextStyle(
                      color: secondaryColor,
                      fontSize: 11,
                      letterSpacing: 0.15,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cardholderName != null &&
                                      cardholderName!.isNotEmpty
                                  ? cardholderName!
                                  : 'Current load balance',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: secondaryColor,
                                fontSize: 11,
                                fontWeight: cardholderName != null
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                letterSpacing: cardholderName != null ? 0.5 : 0,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              balanceVisible ? formattedBalance : '••••••',
                              style: TextStyle(
                                color: balanceColor,
                                fontSize: 27,
                                height: 1.05,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (showBalanceVisibilityToggle &&
                          onToggleBalanceVisibility != null)
                        IconButton(
                          key: const ValueKey('wallet-balance-visibility'),
                          tooltip: balanceVisible
                              ? 'Hide balance'
                              : 'Show balance',
                          visualDensity: VisualDensity.compact,
                          onPressed: onToggleBalanceVisibility,
                          icon: Icon(
                            balanceVisible
                                ? Icons.visibility_rounded
                                : Icons.visibility_off_rounded,
                            color: secondaryColor,
                            size: 20,
                          ),
                        ),
                      const _WalletCardChip(),
                    ],
                  ),
                ],
              ),
            ),
            if (sheenOffset.abs() > 0.01)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(-1.2 + sheenOffset * 1.4, -1.0),
                        end: Alignment(0.2 + sheenOffset * 1.4, 1.0),
                        colors: [
                          Colors.white.withValues(alpha: 0.0),
                          Colors.white.withValues(
                            alpha: (0.24 * sheenOffset.abs()).clamp(0.0, 0.26),
                          ),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                        stops: const [0.25, 0.5, 0.75],
                      ),
                    ),
                  ),
                ),
              ),
            if (freezeProgress > 0.005)
              Positioned.fill(
                child: IgnorePointer(
                  child: Opacity(
                    opacity: freezeProgress.clamp(0.0, 1.0),
                    child: _WalletCardFrostOverlay(
                      progress: freezeProgress.clamp(0.0, 1.0),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _WalletCardBackSurface extends StatelessWidget {
  const _WalletCardBackSurface({
    required this.config,
    required this.credentials,
    required this.accountLabel,
    required this.cardholderName,
    required this.revealDetails,
    this.freezeProgress = 0.0,
    this.sheenOffset = 0.0,
  });

  final _WalletCardConfig config;
  final ({String full, String masked, String cvv, String pin, String expiry})
  credentials;
  final String accountLabel;
  final String cardholderName;
  final bool revealDetails;
  final double freezeProgress;
  final double sheenOffset;

  @override
  Widget build(BuildContext context) {
    final preset = config.preset;
    final List<Color> bgColors = preset.isClassic
        ? const [Color(0xFF152942), Color(0xFF0E1D31), Color(0xFF1C3554)]
        : preset.gradientColors
              .map((c) => Color.lerp(c, const Color(0xFF090D1A), 0.24)!)
              .toList(growable: false);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: bgColors,
            stops: preset.isClassic ? null : preset.gradientStops,
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.18),
            width: 0.9,
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _WalletCardPatternPainter(dark: true, colorful: true),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 18),
                Container(
                  height: 36,
                  color: const Color(0xFF090C14).withValues(alpha: 0.82),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 34,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              alignment: Alignment.centerLeft,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.26),
                                borderRadius: const BorderRadius.horizontal(
                                  left: Radius.circular(6),
                                ),
                              ),
                              child: Text(
                                'AUTHORISED SIGNATURE · $cardholderName',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.86),
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                          ),
                          Container(
                            width: 58,
                            height: 34,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.horizontal(
                                right: Radius.circular(6),
                              ),
                            ),
                            child: Text(
                              revealDetails ? credentials.cvv : '•••',
                              style: const TextStyle(
                                color: Color(0xFF0F172A),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: Text(
                          revealDetails
                              ? credentials.full
                              : credentials.masked,
                          key: ValueKey(revealDetails),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.6,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Text(
                            'VALID THRU  ${credentials.expiry}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.78),
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.9,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'A&C · $accountLabel',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (sheenOffset.abs() > 0.01)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment(-1.2 + sheenOffset * 1.4, -1.0),
                        end: Alignment(0.2 + sheenOffset * 1.4, 1.0),
                        colors: [
                          Colors.white.withValues(alpha: 0.0),
                          Colors.white.withValues(
                            alpha: (0.22 * sheenOffset.abs()).clamp(0.0, 0.24),
                          ),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                        stops: const [0.25, 0.5, 0.75],
                      ),
                    ),
                  ),
                ),
              ),
            if (freezeProgress > 0.005)
              Positioned.fill(
                child: IgnorePointer(
                  child: Opacity(
                    opacity: freezeProgress.clamp(0.0, 1.0),
                    child: _WalletCardFrostOverlay(
                      progress: freezeProgress.clamp(0.0, 1.0),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _WalletCardFrostOverlay extends StatelessWidget {
  const _WalletCardFrostOverlay({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        BackdropFilter(
          filter: ui.ImageFilter.blur(
            sigmaX: 3.5 * progress,
            sigmaY: 3.5 * progress,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFFE0F2FE).withValues(alpha: 0.34),
                  const Color(0xFFBAE6FD).withValues(alpha: 0.22),
                  const Color(0xFF93C5FD).withValues(alpha: 0.30),
                ],
              ),
            ),
          ),
        ),
        CustomPaint(painter: _WalletCardFrostPainter(progress: progress)),
        Center(
          child: Transform.scale(
            scale: 0.85 + 0.15 * progress,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A).withValues(alpha: 0.52),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.42),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF38BDF8).withValues(alpha: 0.25),
                    blurRadius: 14,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.ac_unit_rounded, size: 15, color: Colors.white),
                  SizedBox(width: 6),
                  Text(
                    'Frozen',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _WalletCardFrostPainter extends CustomPainter {
  const _WalletCardFrostPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.32 * progress)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round;

    // Subtle icy crystal branches from top-left and bottom-right corners.
    void drawCrystal(Offset origin, double radius, double startAngle) {
      for (var i = 0; i < 6; i++) {
        final angle = startAngle + i * (pi / 3);
        final end = Offset(
          origin.dx + cos(angle) * radius,
          origin.dy + sin(angle) * radius,
        );
        canvas.drawLine(origin, end, paint);
        final mid = Offset.lerp(origin, end, 0.58)!;
        final branchLen = radius * 0.28;
        canvas.drawLine(
          mid,
          Offset(
            mid.dx + cos(angle + 0.65) * branchLen,
            mid.dy + sin(angle + 0.65) * branchLen,
          ),
          paint,
        );
        canvas.drawLine(
          mid,
          Offset(
            mid.dx + cos(angle - 0.65) * branchLen,
            mid.dy + sin(angle - 0.65) * branchLen,
          ),
          paint,
        );
      }
    }

    drawCrystal(
      Offset(size.width * 0.14, size.height * 0.22),
      26 * progress,
      0.2,
    );
    drawCrystal(
      Offset(size.width * 0.86, size.height * 0.78),
      30 * progress,
      0.55,
    );
    drawCrystal(
      Offset(size.width * 0.80, size.height * 0.20),
      16 * progress,
      0.9,
    );

    // Subtle frosted rim highlight.
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(20),
    );
    canvas.drawRRect(
      rrect.deflate(1),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.35 * progress)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant _WalletCardFrostPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

// ---------------------------------------------------------------------------
// INTERACTIVE "MY CARD" DETAIL PAGE (Card.mp4 0:02 - 0:18)
// ---------------------------------------------------------------------------

class _WalletCardDetailPage extends StatefulWidget {
  const _WalletCardDetailPage({
    required this.heroTag,
    required this.month,
    required this.formattedBalance,
    required this.accountLabel,
    required this.user,
    required this.monthlySpent,
    required this.initialConfig,
    required this.onConfigChanged,
    this.onTopUp,
  });

  final Object heroTag;
  final String month;
  final String formattedBalance;
  final String accountLabel;
  final Map<String, dynamic> user;
  final double monthlySpent;
  final _WalletCardConfig initialConfig;
  final ValueChanged<_WalletCardConfig> onConfigChanged;
  final Future<void> Function()? onTopUp;

  @override
  State<_WalletCardDetailPage> createState() => _WalletCardDetailPageState();
}

class _WalletCardDetailPageState extends State<_WalletCardDetailPage>
    with TickerProviderStateMixin {
  late _WalletCardConfig _config;
  late _WalletCardConfig _displayedConfig;
  late ({String full, String masked, String cvv, String pin, String expiry})
  _credentials;
  late String _cardholderName;

  // 3D rotation state (radians). Even multiples of pi show front, odd show back.
  late AnimationController _spinController;
  Animation<double>? _spinAnimation;
  double _rotationY = 0.0;
  double _tiltX = 0.0;
  bool _isDragging = false;
  double _dragDistance = 0.0;

  // Horizontal slide-out / slide-in card design switch animation (Card.mp4 0:04-0:08).
  late AnimationController _switchController;
  double _switchDirection = 1.0;

  // Freeze frost crystallization animation.
  late AnimationController _freezeController;

  // Sheet entrance animation.
  late AnimationController _entranceController;

  // Details & Hold-for-PIN states.
  bool _detailsVisible = false;
  bool _holdingPin = false;
  bool _copiedNumber = false;
  Timer? _copiedResetTimer;

  bool get _showingBack {
    final normalized = ((_rotationY % (2 * pi)) + 2 * pi) % (2 * pi);
    return normalized > pi * 0.5 && normalized < pi * 1.5;
  }

  int _designIndex(String designId) {
    if (designId == 'custom') return _kWalletCardPresets.length;
    final idx = _kWalletCardPresets.indexWhere((p) => p.id == designId);
    return idx >= 0 ? idx : 0;
  }

  @override
  void initState() {
    super.initState();
    _config = widget.initialConfig;
    _displayedConfig = widget.initialConfig;
    _credentials = _walletCardCredentials(widget.user);
    _cardholderName = _walletCardHolderName(widget.user);

    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
    )..addListener(() {
      final anim = _spinAnimation;
      if (anim != null && mounted) {
        setState(() => _rotationY = anim.value);
      }
    });

    _switchController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    )..addListener(() {
      if (_switchController.value >= 0.44 && _displayedConfig != _config) {
        _displayedConfig = _config;
      }
    })
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed &&
            _displayedConfig != _config &&
            mounted) {
          setState(() => _displayedConfig = _config);
        }
      });

    _freezeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 440),
      value: _config.frozen ? 1.0 : 0.0,
    );

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    )..forward();
  }

  @override
  void dispose() {
    _copiedResetTimer?.cancel();
    _spinController.dispose();
    _switchController.dispose();
    _freezeController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  void _updateConfig(
    _WalletCardConfig next, {
    bool animateDesignSwitch = false,
  }) {
    setState(() {
      _config = next;
      if (!animateDesignSwitch && !_switchController.isAnimating) {
        _displayedConfig = next;
      } else if (!animateDesignSwitch) {
        _displayedConfig = _displayedConfig.copyWith(
          frozen: next.frozen,
          monthlyLimit: next.monthlyLimit,
          onlinePayments: next.onlinePayments,
          contactless: next.contactless,
          topupTransfers: next.topupTransfers,
          spendingAlerts: next.spendingAlerts,
        );
      }
    });
    widget.onConfigChanged(next);
  }

  void _triggerCardSwitch(_WalletCardConfig next) {
    final prevIndex = _designIndex(_config.designId);
    final nextIndex = _designIndex(next.designId);
    _switchDirection = nextIndex >= prevIndex ? 1.0 : -1.0;
    if (_switchController.isAnimating && _switchController.value >= 0.44) {
      _displayedConfig = _config;
    }
    _updateConfig(next, animateDesignSwitch: true);
    _switchController.forward(from: 0.0);
  }

  void _animateRotationTo(
    double targetY, {
    Duration duration = const Duration(milliseconds: 560),
    Curve curve = Curves.easeOutCubic,
  }) {
    _spinController.stop();
    _spinController.duration = duration;
    _spinAnimation = Tween<double>(
      begin: _rotationY,
      end: targetY,
    ).animate(CurvedAnimation(parent: _spinController, curve: curve));
    _spinController.forward(from: 0.0);
  }

  void _flipCard({bool? showBack}) {
    final currentHalfTurns = (_rotationY / pi).round();
    final isCurrentlyBack = currentHalfTurns.isOdd;
    final wantBack = showBack ?? !isCurrentlyBack;
    if (wantBack == isCurrentlyBack) {
      _animateRotationTo(currentHalfTurns * pi);
      return;
    }
    final targetTurns = wantBack
        ? (isCurrentlyBack ? currentHalfTurns : currentHalfTurns + 1)
        : (isCurrentlyBack ? currentHalfTurns - 1 : currentHalfTurns);
    _animateRotationTo(
      targetTurns * pi,
      duration: const Duration(milliseconds: 580),
      curve: Curves.easeInOutCubic,
    );
  }

  void _selectDesign(String designId) {
    if (_config.designId == designId) return;
    HapticFeedback.selectionClick();
    // Smooth horizontal card-switch glide without flipping/spinning (Card.mp4 0:04-0:08).
    _triggerCardSwitch(_config.copyWith(designId: designId));
  }

  void _toggleFreeze() {
    HapticFeedback.mediumImpact();
    final nextFrozen = !_config.frozen;
    _updateConfig(_config.copyWith(frozen: nextFrozen));
    if (nextFrozen) {
      _freezeController.forward();
    } else {
      _freezeController.reverse();
    }
  }

  void _toggleDetails() {
    HapticFeedback.selectionClick();
    final nextDetails = !_detailsVisible;
    setState(() => _detailsVisible = nextDetails);
    _flipCard(showBack: nextDetails);
  }

  Future<void> _copyCardNumber() async {
    await Clipboard.setData(ClipboardData(text: _credentials.full));
    HapticFeedback.lightImpact();
    _copiedResetTimer?.cancel();
    if (!mounted) return;
    setState(() => _copiedNumber = true);
    _copiedResetTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copiedNumber = false);
    });
  }

  void _onCardDragStart(DragStartDetails details) {
    _spinController.stop();
    _isDragging = true;
    _dragDistance = 0.0;
  }

  void _onCardDragUpdate(DragUpdateDetails details, double cardWidth) {
    if (!_isDragging) return;
    _dragDistance += details.delta.dx.abs();
    setState(() {
      _rotationY += (details.delta.dx / max(cardWidth, 240.0)) * pi * 1.35;
      _tiltX = (_tiltX - details.delta.dy * 0.0025).clamp(-0.14, 0.14);
    });
  }

  void _onCardDragEnd(DragEndDetails details) {
    if (!_isDragging) return;
    _isDragging = false;
    final velocity = details.velocity.pixelsPerSecond.dx;

    // Momentum spin: brisk swipes spin an extra half or full turn, settling
    // smoothly onto front or back (Card.mp4 0:15 - 0:16).
    int extraHalfTurns = 0;
    if (velocity.abs() > 1400) {
      extraHalfTurns = velocity > 0 ? 2 : -2;
    } else if (velocity.abs() > 420) {
      extraHalfTurns = velocity > 0 ? 1 : -1;
    }
    final nearestHalfTurn = (_rotationY / pi).round() + extraHalfTurns;
    setState(() => _tiltX = 0.0);
    _animateRotationTo(
      nearestHalfTurn * pi,
      duration: Duration(milliseconds: extraHalfTurns.abs() >= 2 ? 720 : 520),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _openPayOrTopupSheet() async {
    if (_config.frozen) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your card is frozen. Unfreeze it to pay or top up.'),
        ),
      );
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final preset = _config.preset;
        final accent = preset.accentColor;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.contactless_rounded,
                        color: accent,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ready to pay',
                            style: TextStyle(
                              color: _inkOf(sheetContext),
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Available balance: ${widget.formattedBalance}',
                            style: TextStyle(
                              color: _mutedOf(sheetContext),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _recessOf(sheetContext),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _config.contactless
                            ? Icons.check_circle_rounded
                            : Icons.pause_circle_outline_rounded,
                        color: _config.contactless
                            ? const Color(0xFF16A34A)
                            : _mutedOf(sheetContext),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _config.contactless
                              ? 'Contactless ride pay is enabled for this wallet card.'
                              : 'Contactless pay is currently paused in Card controls.',
                          style: TextStyle(
                            color: _inkOf(sheetContext),
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (widget.onTopUp != null)
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      unawaited(widget.onTopUp!());
                    },
                    icon: const Icon(Icons.add_card_rounded),
                    label: const Text('Top up load balance'),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openEditLimitSheet() async {
    var draftLimit = _config.monthlyLimit;
    final textController = TextEditingController(
      text: draftLimit.round().toString(),
    );
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final presetAccent = _config.preset.accentColor;
            const quickLimits = [1000.0, 3000.0, 5000.0, 10000.0, 20000.0];
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  4,
                  20,
                  20 + MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Monthly spending limit',
                      style: TextStyle(
                        color: _inkOf(context),
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Customize how much you want to spend each month.',
                      style: TextStyle(
                        color: _mutedOf(context),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: Text(
                        _formatWalletMoney(draftLimit),
                        style: TextStyle(
                          color: _inkOf(context),
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Slider(
                      value: draftLimit.clamp(500.0, 25000.0),
                      min: 500,
                      max: 25000,
                      divisions: 49,
                      activeColor: presetAccent,
                      onChanged: (value) {
                        setSheetState(() {
                          draftLimit = (value / 500).round() * 500.0;
                          textController.text = draftLimit.round().toString();
                        });
                      },
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final amount in quickLimits)
                          ChoiceChip(
                            label: Text(_formatWalletMoney(amount)),
                            selected: (draftLimit - amount).abs() < 1,
                            onSelected: (_) {
                              setSheetState(() {
                                draftLimit = amount;
                                textController.text = amount.round().toString();
                              });
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: textController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                        labelText: 'Custom limit (₱)',
                        prefixText: '₱ ',
                      ),
                      onChanged: (raw) {
                        final parsed = double.tryParse(raw);
                        if (parsed != null && parsed >= 500) {
                          setSheetState(() {
                            draftLimit = parsed.clamp(500.0, 100000.0);
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: () {
                        final parsed = double.tryParse(textController.text);
                        final finalLimit = (parsed ?? draftLimit).clamp(
                          500.0,
                          100000.0,
                        );
                        _updateConfig(
                          _config.copyWith(monthlyLimit: finalLimit),
                        );
                        Navigator.of(sheetContext).pop();
                      },
                      child: const Text('Save monthly limit'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    textController.dispose();
  }

  Future<void> _openCustomCardDesigner() async {
    var startColor = Color(_config.customStartColor);
    var endColor = Color(_config.customEndColor);
    final labelController = TextEditingController(text: _config.customTitle);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final previewConfig = _config.copyWith(
              designId: 'custom',
              customStartColor: startColor.toARGB32(),
              customEndColor: endColor.toARGB32(),
              customTitle: labelController.text.trim(),
            );
            return SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  4,
                  20,
                  20 + MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Customize your card',
                      style: TextStyle(
                        color: _inkOf(context),
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Create a custom gradient and card title.',
                      style: TextStyle(
                        color: _mutedOf(context),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _WalletCardSurface(
                      month: widget.month,
                      formattedBalance: widget.formattedBalance,
                      balanceVisible: true,
                      accountLabel: widget.accountLabel,
                      config: previewConfig,
                      cardholderName: _cardholderName,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: labelController,
                      maxLength: 24,
                      decoration: const InputDecoration(
                        labelText: 'Card title (optional)',
                        hintText: 'Load Balance',
                        counterText: '',
                      ),
                      onChanged: (_) => setSheetState(() {}),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Start color',
                      style: TextStyle(
                        color: _inkOf(context),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final c in _kWalletCustomPalette)
                          _colorDot(
                            color: c,
                            selected: c.toARGB32() == startColor.toARGB32(),
                            onTap: () => setSheetState(() => startColor = c),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'End color',
                      style: TextStyle(
                        color: _inkOf(context),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final c in _kWalletCustomPalette)
                          _colorDot(
                            color: c,
                            selected: c.toARGB32() == endColor.toARGB32(),
                            onTap: () => setSheetState(() => endColor = c),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: () {
                        final next = _config.copyWith(
                          designId: 'custom',
                          customStartColor: startColor.toARGB32(),
                          customEndColor: endColor.toARGB32(),
                          customTitle: labelController.text.trim(),
                        );
                        Navigator.of(sheetContext).pop();
                        _triggerCardSwitch(next);
                      },
                      child: const Text('Apply custom design'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    labelController.dispose();
  }

  Widget _colorDot({
    required Color color,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? Colors.white : Colors.transparent,
            width: 2.5,
          ),
          boxShadow: [
            if (selected)
              BoxShadow(
                color: color.withValues(alpha: 0.55),
                blurRadius: 8,
                spreadRadius: 1,
              ),
          ],
        ),
        child: selected
            ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
            : null,
      ),
    );
  }

  Widget _buildInteractive3DCard(double maxWidth) {
    final cardWidth = min(maxWidth, 380.0);
    final normalizedAngle = ((_rotationY % (2 * pi)) + 2 * pi) % (2 * pi);
    final showingBack =
        normalizedAngle > pi * 0.5 && normalizedAngle < pi * 1.5;
    final sinAngle = sin(_rotationY);
    final liftScale = 1.0 + 0.035 * sinAngle.abs();

    final matrix = Matrix4.identity()
      ..setEntry(3, 2, 0.00125)
      ..rotateX(_tiltX)
      ..rotateY(_rotationY);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (_dragDistance > 12) return;
        HapticFeedback.lightImpact();
        _flipCard();
      },
      onHorizontalDragStart: _onCardDragStart,
      onHorizontalDragUpdate: (d) => _onCardDragUpdate(d, cardWidth),
      onHorizontalDragEnd: _onCardDragEnd,
      child: AnimatedBuilder(
        animation: Listenable.merge([_freezeController, _switchController]),
        builder: (context, _) {
          final freezeProgress = _freezeController.value;
          final activeCardConfig = _displayedConfig;

          // Horizontal card-switch glide (slide out -> swap -> slide in) without flipping.
          double slideDx = 0.0;
          double switchScale = 1.0;
          double switchTiltZ = 0.0;
          double switchOpacity = 1.0;
          if (_switchController.isAnimating) {
            final t = _switchController.value;
            final travel = cardWidth + 80.0;
            if (t < 0.42) {
              final p = Curves.easeInCubic.transform(t / 0.42);
              slideDx = _switchDirection * travel * p;
              switchScale = 1.0 - 0.06 * p;
              switchTiltZ = _switchDirection * 0.035 * p;
              switchOpacity = (1.0 - p * 1.15).clamp(0.0, 1.0);
            } else if (t < 0.48) {
              slideDx = -_switchDirection * travel;
              switchScale = 0.94;
              switchTiltZ = -_switchDirection * 0.035;
              switchOpacity = 0.0;
            } else {
              final enterRaw = ((t - 0.48) / 0.52).clamp(0.0, 1.0);
              final eased = const Cubic(
                0.22,
                1.0,
                0.36,
                1.0,
              ).transform(enterRaw);
              slideDx = -_switchDirection * travel * (1.0 - eased);
              switchScale = 0.94 + 0.06 * eased;
              switchTiltZ = -_switchDirection * 0.03 * (1.0 - eased);
              switchOpacity = Curves.easeOut.transform(
                (enterRaw * 2.2).clamp(0.0, 1.0),
              );
            }
          }

          final frontFace = _WalletCardSurface(
            month: widget.month,
            formattedBalance: widget.formattedBalance,
            balanceVisible: true,
            accountLabel: widget.accountLabel,
            config: activeCardConfig,
            cardholderName: _cardholderName,
            freezeProgress: freezeProgress,
            sheenOffset: sinAngle,
          );
          final backFace = Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()..rotateY(pi),
            child: _WalletCardBackSurface(
              config: activeCardConfig,
              credentials: _credentials,
              accountLabel: widget.accountLabel,
              cardholderName: _cardholderName,
              revealDetails: _detailsVisible,
              freezeProgress: freezeProgress,
              sheenOffset: -sinAngle,
            ),
          );

          return Center(
            child: SizedBox(
              width: cardWidth,
              child: Hero(
                tag: widget.heroTag,
                flightShuttleBuilder:
                    (
                      flightContext,
                      animation,
                      flightDirection,
                      fromHeroContext,
                      toHeroContext,
                    ) {
                      return Material(
                        color: Colors.transparent,
                        child: _WalletCardSurface(
                          month: widget.month,
                          formattedBalance: widget.formattedBalance,
                          balanceVisible: true,
                          accountLabel: widget.accountLabel,
                          config: _config,
                          cardholderName: _cardholderName,
                          freezeProgress: freezeProgress,
                          showCompactFrozenBadge:
                              flightDirection == HeroFlightDirection.pop,
                        ),
                      );
                    },
                child: Material(
                  color: Colors.transparent,
                  child: Opacity(
                    opacity: switchOpacity,
                    child: Transform.translate(
                      offset: Offset(slideDx, 0),
                      child: Transform.rotate(
                        angle: switchTiltZ,
                        child: Transform.scale(
                          scale: liftScale * switchScale,
                          child: Transform(
                            alignment: Alignment.center,
                            transform: matrix,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(
                                      alpha: 0.34 + 0.12 * sinAngle.abs(),
                                    ),
                                    blurRadius: 24 + 10 * sinAngle.abs(),
                                    offset: Offset(
                                      -sinAngle * 10,
                                      12 + 4 * sinAngle.abs(),
                                    ),
                                  ),
                                ],
                              ),
                              child: showingBack ? backFace : frontFace,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCardCaption() {
    if (_holdingPin) {
      return Container(
        key: const ValueKey('caption-pin'),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: Colors.white.withValues(alpha: 0.32)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.vpn_key_rounded, size: 15, color: Colors.white),
            const SizedBox(width: 8),
            Text(
              'Wallet PIN:  ${_credentials.pin}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      );
    }

    if (_detailsVisible || _showingBack) {
      return GestureDetector(
        key: const ValueKey('caption-copy'),
        onTap: () => unawaited(_copyCardNumber()),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: _copiedNumber
                ? const Color(0xFF16A34A).withValues(alpha: 0.32)
                : Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.24),
              width: 0.9,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _copiedNumber
                    ? Icons.check_rounded
                    : Icons.copy_rounded,
                size: 14,
                color: Colors.white,
              ),
              const SizedBox(width: 6),
              Text(
                _copiedNumber ? 'Number copied' : 'Copy number',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_config.frozen) {
      return const Row(
        key: ValueKey('caption-frozen'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.ac_unit_rounded, size: 14, color: Color(0xFFA5B4FC)),
          SizedBox(width: 6),
          Text(
            'Frozen. Payments are paused',
            style: TextStyle(
              color: Color(0xFFC7D2FE),
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    }

    return Text(
      'Tap to flip · Swipe to spin',
      key: const ValueKey('caption-hint'),
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.65),
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required bool active,
    required Color activeColor,
    required Color sheetInk,
    required Color sheetMuted,
    required bool darkSheet,
    VoidCallback? onTap,
    GestureTapDownCallback? onTapDown,
    GestureTapUpCallback? onTapUp,
    VoidCallback? onTapCancel,
  }) {
    final circleBg = active
        ? activeColor
        : (darkSheet
              ? Colors.white.withValues(alpha: 0.08)
              : const Color(0xFFF1F3F8));
    final iconColor = active ? Colors.white : sheetInk;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        onTapDown: onTapDown,
        onTapUp: onTapUp,
        onTapCancel: onTapCancel,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: circleBg,
                shape: BoxShape.circle,
                boxShadow: [
                  if (active)
                    BoxShadow(
                      color: activeColor.withValues(alpha: 0.36),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                ],
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: active ? activeColor : sheetMuted,
                fontSize: 11.5,
                fontWeight: active ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesignSwatch({
    required _WalletCardThemePreset preset,
    required bool selected,
    required bool darkSheet,
    required VoidCallback onTap,
  }) {
    final ringColor = darkSheet ? Colors.white : const Color(0xFF1E293B);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: selected ? 1.06 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: 54,
          height: 36,
          padding: EdgeInsets.all(selected ? 2.2 : 0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: selected ? Border.all(color: ringColor, width: 2) : null,
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(selected ? 7 : 9),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: preset.isClassic
                    ? const [Color(0xFFFFFFFF), Color(0xFFE6EEF6)]
                    : preset.gradientColors,
                stops: preset.isClassic ? null : preset.gradientStops,
              ),
              border: preset.isClassic
                  ? Border.all(color: const Color(0xFFCBD5E1), width: 0.9)
                  : null,
            ),
            child: preset.isClassic
                ? const Center(
                    child: Text(
                      'A&C',
                      style: TextStyle(
                        color: Color(0xFF234F75),
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }

  Widget _buildCustomSwatch({
    required bool selected,
    required bool darkSheet,
  }) {
    final ringColor = darkSheet ? Colors.white : const Color(0xFF1E293B);
    final customPreset = _config.copyWith(designId: 'custom').preset;
    return GestureDetector(
      onTap: () => unawaited(_openCustomCardDesigner()),
      child: AnimatedScale(
        scale: selected ? 1.06 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: 54,
          height: 36,
          padding: EdgeInsets.all(selected ? 2.2 : 0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: selected ? Border.all(color: ringColor, width: 2) : null,
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(selected ? 7 : 9),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: selected
                    ? customPreset.gradientColors
                    : (darkSheet
                          ? [
                              Colors.white.withValues(alpha: 0.10),
                              Colors.white.withValues(alpha: 0.06),
                            ]
                          : const [Color(0xFFF1F5F9), Color(0xFFE2E8F0)]),
              ),
            ),
            child: Icon(
              selected ? Icons.palette_rounded : Icons.add_rounded,
              size: 16,
              color: selected
                  ? Colors.white
                  : (darkSheet ? Colors.white70 : const Color(0xFF475569)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControlRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required Color accent,
    required Color sheetInk,
    required Color sheetMuted,
    required bool darkSheet,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: darkSheet
                  ? Colors.white.withValues(alpha: 0.07)
                  : const Color(0xFFF3F4F8),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: sheetMuted),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: sheetInk,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: sheetMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch.adaptive(
            value: value,
            activeTrackColor: accent,
            activeThumbColor: Colors.white,
            onChanged: (next) {
              HapticFeedback.selectionClick();
              onChanged(next);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final preset = _config.preset;
    final activeAccent = preset.isClassic ? _accentOf(context) : preset.accentColor;
    final sheetBg = dark ? _raisedOf(context) : Colors.white;
    final sheetInk = dark ? _inkOf(context) : const Color(0xFF0F172A);
    final sheetMuted = dark ? _mutedOf(context) : const Color(0xFF64748B);

    final spent = widget.monthlySpent.clamp(0.0, 9999999.0);
    final limit = _config.monthlyLimit.clamp(500.0, 100000.0);
    final remaining = max(0.0, limit - spent);
    final ratio = (spent / limit).clamp(0.0, 1.0);

    final slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.14),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: Curves.easeOutCubic,
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: preset.backdropColors.first,
        body: AnimatedContainer(
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                preset.backdropColors.first,
                preset.backdropColors.last,
                preset.backdropColors.first,
              ],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final contentWidth = min(constraints.maxWidth, 560.0);
                return Center(
                  child: SizedBox(
                    width: contentWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Top bar: Back button + "My card" + Customize icon
                        Padding(
                          padding: const EdgeInsets.fromLTRB(8, 6, 12, 8),
                          child: Row(
                            children: [
                              IconButton(
                                tooltip: 'Back',
                                onPressed: () => Navigator.of(context).pop(),
                                icon: const Icon(
                                  Icons.arrow_back_rounded,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 2),
                              const Expanded(
                                child: Text(
                                  'My card',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Customize card',
                                onPressed: () =>
                                    unawaited(_openCustomCardDesigner()),
                                icon: Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.12),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.palette_outlined,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Pinned 3D interactive card stage with ambient radial glow
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 450),
                              width: min(contentWidth * 0.85, 340),
                              height: 170,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: activeAccent.withValues(alpha: 0.34),
                                    blurRadius: 72,
                                    spreadRadius: 12,
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: _buildInteractive3DCard(contentWidth - 40),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        // Caption / Copy Number / Frozen / PIN pill
                        SizedBox(
                          height: 36,
                          child: Center(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 240),
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              child: _buildCardCaption(),
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Rounded scrollable white/surface sheet (Card.mp4 0:03-0:18)
                        Expanded(
                          child: FadeTransition(
                            opacity: CurvedAnimation(
                              parent: _entranceController,
                              curve: Curves.easeOut,
                            ),
                            child: SlideTransition(
                              position: slideAnimation,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: sheetBg,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(28),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.18,
                                      ),
                                      blurRadius: 24,
                                      offset: const Offset(0, -6),
                                    ),
                                  ],
                                ),
                                child: SingleChildScrollView(
                                  physics: const BouncingScrollPhysics(),
                                  padding: EdgeInsets.fromLTRB(
                                    20,
                                    22,
                                    20,
                                    28 + MediaQuery.of(context).padding.bottom,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      // 4 circular action buttons
                                      Row(
                                        children: [
                                          _buildQuickActionButton(
                                            icon: Icons.contactless_rounded,
                                            label: 'Pay',
                                            active: false,
                                            activeColor: activeAccent,
                                            sheetInk: sheetInk,
                                            sheetMuted: sheetMuted,
                                            darkSheet: dark,
                                            onTap: () => unawaited(
                                              _openPayOrTopupSheet(),
                                            ),
                                          ),
                                          _buildQuickActionButton(
                                            icon: Icons.ac_unit_rounded,
                                            label: _config.frozen
                                                ? 'Unfreeze'
                                                : 'Freeze',
                                            active: _config.frozen,
                                            activeColor: activeAccent,
                                            sheetInk: sheetInk,
                                            sheetMuted: sheetMuted,
                                            darkSheet: dark,
                                            onTap: _toggleFreeze,
                                          ),
                                          _buildQuickActionButton(
                                            icon: _detailsVisible
                                                ? Icons.visibility_off_outlined
                                                : Icons.visibility_outlined,
                                            label: _detailsVisible
                                                ? 'Hide'
                                                : 'Details',
                                            active: _detailsVisible,
                                            activeColor: activeAccent,
                                            sheetInk: sheetInk,
                                            sheetMuted: sheetMuted,
                                            darkSheet: dark,
                                            onTap: _toggleDetails,
                                          ),
                                          _buildQuickActionButton(
                                            icon: Icons.vpn_key_outlined,
                                            label: _holdingPin
                                                ? 'Showing PIN'
                                                : 'Hold for PIN',
                                            active: _holdingPin,
                                            activeColor: activeAccent,
                                            sheetInk: sheetInk,
                                            sheetMuted: sheetMuted,
                                            darkSheet: dark,
                                            onTapDown: (_) {
                                              HapticFeedback.mediumImpact();
                                              setState(
                                                () => _holdingPin = true,
                                              );
                                            },
                                            onTapUp: (_) => setState(
                                              () => _holdingPin = false,
                                            ),
                                            onTapCancel: () => setState(
                                              () => _holdingPin = false,
                                            ),
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 24),

                                      // Card design selector
                                      Row(
                                        children: [
                                          Text(
                                            'Card design',
                                            style: TextStyle(
                                              color: sheetInk,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          const Spacer(),
                                          AnimatedSwitcher(
                                            duration: const Duration(
                                              milliseconds: 200,
                                            ),
                                            child: Text(
                                              preset.name,
                                              key: ValueKey(preset.name),
                                              style: TextStyle(
                                                color: sheetMuted,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      SizedBox(
                                        height: 40,
                                        child: ListView.separated(
                                          scrollDirection: Axis.horizontal,
                                          physics:
                                              const BouncingScrollPhysics(),
                                          itemCount:
                                              _kWalletCardPresets.length + 1,
                                          separatorBuilder: (_, _) =>
                                              const SizedBox(width: 10),
                                          itemBuilder: (context, index) {
                                            if (index ==
                                                _kWalletCardPresets.length) {
                                              return _buildCustomSwatch(
                                                selected: _config.isCustom,
                                                darkSheet: dark,
                                              );
                                            }
                                            final item =
                                                _kWalletCardPresets[index];
                                            return _buildDesignSwatch(
                                              preset: item,
                                              selected:
                                                  _config.designId == item.id,
                                              darkSheet: dark,
                                              onTap: () =>
                                                  _selectDesign(item.id),
                                            );
                                          },
                                        ),
                                      ),

                                      const SizedBox(height: 24),
                                      Divider(
                                        color: sheetMuted.withValues(
                                          alpha: 0.16,
                                        ),
                                        height: 1,
                                      ),
                                      const SizedBox(height: 20),

                                      // Monthly limit section
                                      Row(
                                        children: [
                                          Text(
                                            'Monthly limit',
                                            style: TextStyle(
                                              color: sheetInk,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          const Spacer(),
                                          GestureDetector(
                                            onTap: () => unawaited(
                                              _openEditLimitSheet(),
                                            ),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 4,
                                                    vertical: 2,
                                                  ),
                                              child: Text(
                                                'Edit',
                                                style: TextStyle(
                                                  color: activeAccent,
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.baseline,
                                        textBaseline: TextBaseline.alphabetic,
                                        children: [
                                          Text(
                                            _formatWalletMoney(spent),
                                            style: TextStyle(
                                              color: sheetInk,
                                              fontSize: 22,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: -0.4,
                                            ),
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            'of ${_formatWalletMoney(limit)}',
                                            style: TextStyle(
                                              color: sheetMuted,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            '${_formatWalletMoney(remaining)} left',
                                            style: TextStyle(
                                              color: sheetMuted,
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(99),
                                        child: Container(
                                          height: 6,
                                          color: dark
                                              ? Colors.white.withValues(
                                                  alpha: 0.12,
                                                )
                                              : const Color(0xFFE9ECF3),
                                          alignment: Alignment.centerLeft,
                                          child: TweenAnimationBuilder<double>(
                                            tween: Tween<double>(
                                              begin: 0,
                                              end: ratio,
                                            ),
                                            duration: const Duration(
                                              milliseconds: 420,
                                            ),
                                            curve: Curves.easeOutCubic,
                                            builder: (context, value, _) {
                                              return FractionallySizedBox(
                                                widthFactor: value,
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          99,
                                                        ),
                                                    gradient: LinearGradient(
                                                      colors: [
                                                        activeAccent,
                                                        Color.lerp(
                                                              activeAccent,
                                                              const Color(
                                                                0xFFA855F7,
                                                              ),
                                                              0.45,
                                                            ) ??
                                                            activeAccent,
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      ),

                                      const SizedBox(height: 24),
                                      Divider(
                                        color: sheetMuted.withValues(
                                          alpha: 0.16,
                                        ),
                                        height: 1,
                                      ),
                                      const SizedBox(height: 20),

                                      // Card controls section (Card.mp4 0:17-0:18)
                                      Text(
                                        'Card controls',
                                        style: TextStyle(
                                          color: sheetInk,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      _buildControlRow(
                                        icon: Icons.public_rounded,
                                        title: 'Online payments',
                                        subtitle:
                                            'Ride bookings and in-app charges',
                                        value: _config.onlinePayments,
                                        accent: activeAccent,
                                        sheetInk: sheetInk,
                                        sheetMuted: sheetMuted,
                                        darkSheet: dark,
                                        onChanged: (v) => _updateConfig(
                                          _config.copyWith(onlinePayments: v),
                                        ),
                                      ),
                                      _buildControlRow(
                                        icon: Icons.contactless_rounded,
                                        title: 'Contactless',
                                        subtitle:
                                            'Tap your phone to pay for rides',
                                        value: _config.contactless,
                                        accent: activeAccent,
                                        sheetInk: sheetInk,
                                        sheetMuted: sheetMuted,
                                        darkSheet: dark,
                                        onChanged: (v) => _updateConfig(
                                          _config.copyWith(contactless: v),
                                        ),
                                      ),
                                      _buildControlRow(
                                        icon: Icons
                                            .account_balance_wallet_outlined,
                                        title: 'Top-up & transfers',
                                        subtitle:
                                            'Wallet load top-ups and transfers',
                                        value: _config.topupTransfers,
                                        accent: activeAccent,
                                        sheetInk: sheetInk,
                                        sheetMuted: sheetMuted,
                                        darkSheet: dark,
                                        onChanged: (v) => _updateConfig(
                                          _config.copyWith(topupTransfers: v),
                                        ),
                                      ),
                                      _buildControlRow(
                                        icon: Icons
                                            .notifications_active_outlined,
                                        title: 'Spending alerts',
                                        subtitle:
                                            'Notify when nearing monthly limit',
                                        value: _config.spendingAlerts,
                                        accent: activeAccent,
                                        sheetInk: sheetInk,
                                        sheetMuted: sheetMuted,
                                        darkSheet: dark,
                                        onChanged: (v) => _updateConfig(
                                          _config.copyWith(spendingAlerts: v),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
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
}

PageRoute<void> _buildWalletCardDetailRoute({
  required Object heroTag,
  required String month,
  required String formattedBalance,
  required String accountLabel,
  required Map<String, dynamic> user,
  required double monthlySpent,
  required _WalletCardConfig initialConfig,
  required ValueChanged<_WalletCardConfig> onConfigChanged,
  Future<void> Function()? onTopUp,
}) {
  return PageRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 420),
    reverseTransitionDuration: const Duration(milliseconds: 360),
    pageBuilder: (context, animation, secondaryAnimation) {
      return _WalletCardDetailPage(
        heroTag: heroTag,
        month: month,
        formattedBalance: formattedBalance,
        accountLabel: accountLabel,
        user: user,
        monthlySpent: monthlySpent,
        initialConfig: initialConfig,
        onConfigChanged: onConfigChanged,
        onTopUp: onTopUp,
      );
    },
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(opacity: curved, child: child);
    },
  );
}
