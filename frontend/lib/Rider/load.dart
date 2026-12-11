part of '../main.dart';

class _RiderLoadPage extends StatefulWidget {
  const _RiderLoadPage({required this.owner});

  final _RoleHomeState owner;

  @override
  State<_RiderLoadPage> createState() => _RiderLoadPageState();
}

class _RiderLoadPageState extends State<_RiderLoadPage> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  double _amount(Object? value) {
    if (value is num) return value.toDouble();
    return double.tryParse('$value') ?? 0;
  }

  String _money(double amount) => '₱${amount.toStringAsFixed(2)}';

  DateTime? _localTimestamp(Object? value) =>
      _parseUtcTimestamp(value)?.toLocal();

  bool _isReverted(Map<String, dynamic> transaction) =>
      transaction['reverted'] == true || _intValue(transaction['reverted']) > 0;

  Future<void> _selectMonth() async {
    final selected = await showDialog<DateTime>(
      context: context,
      builder: (dialogContext) {
        var year = _month.year;
        return StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Row(
              children: [
                IconButton(
                  tooltip: 'Previous year',
                  onPressed: () => setDialogState(() => year--),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(child: Text('$year', textAlign: TextAlign.center)),
                IconButton(
                  tooltip: 'Next year',
                  onPressed: () => setDialogState(() => year++),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            content: SizedBox(
              width: 280,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var month = 1; month <= 12; month++)
                    SizedBox(
                      width: 82,
                      height: 44,
                      child: OutlinedButton(
                        onPressed: () =>
                            Navigator.of(dialogContext)
                                .pop(DateTime(year, month)),
                        child: Text(_kMonthNames[month - 1].substring(0, 3)),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (selected != null && mounted) {
      setState(() => _month = selected);
    }
  }

  Map<DateTime, _RiderLoadDay> _monthlyDays() {
    final days = <DateTime, _RiderLoadDay>{};
    final transactions = widget.owner._pointsTransactions;
    for (final transaction in transactions) {
      final at = _localTimestamp(transaction['created_at']);
      if (at == null || at.year != _month.year || at.month != _month.month) {
        continue;
      }

      final day = DateTime(at.year, at.month, at.day);
      final row = days.putIfAbsent(day, () => _RiderLoadDay());
      final amount = _amount(transaction['amount']);
      final entryType = transaction['entry_type'];
      final kind = transaction['kind'];

      if (kind == 'Ride commission' &&
          entryType == 'Debit' &&
          !_isReverted(transaction)) {
        row.fees += amount;
      }
      if (entryType == 'Credit') {
        row.balanceChange += amount;
      } else if (entryType == 'Debit') {
        row.balanceChange -= amount;
      }

      final timestamp = at.millisecondsSinceEpoch;
      if (timestamp >= row.lastTransactionTime) {
        row.lastTransactionTime = timestamp;
        row.balanceAfter = _amount(transaction['balance_after']);
        row.hasBalance = transaction['balance_after'] != null;
      }
    }

    for (final topup in widget.owner._topupHistory) {
      if (topup['status'] != 'Completed') continue;
      final transactionId = topup['point_transaction_id'];
      final ledgerEntry = transactions.cast<Map<String, dynamic>?>().firstWhere(
        (transaction) =>
            transaction != null && '${transaction['id']}' == '$transactionId',
        orElse: () => null,
      );
      if (ledgerEntry != null && _isReverted(ledgerEntry)) continue;

      final at = _localTimestamp(topup['decided_at'] ?? topup['created_at']);
      if (at == null || at.year != _month.year || at.month != _month.month) {
        continue;
      }
      final day = DateTime(at.year, at.month, at.day);
      final row = days.putIfAbsent(day, () => _RiderLoadDay());
      row.topups += _amount(topup['amount']);
    }
    return days;
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isCurrentMonth = _month.year == now.year && _month.month == now.month;
    final lastDay = isCurrentMonth
        ? now.day
        : DateTime(_month.year, _month.month + 1, 0).day;
    final days = _monthlyDays();
    var feesTotal = 0.0;
    var topupsTotal = 0.0;
    for (final row in days.values) {
      feesTotal += row.fees;
      topupsTotal += row.topups;
    }

    var carriedBalance = 0.0;
    var hasCarriedBalance = false;
    final balance = double.tryParse(widget.owner._pointsBalance);
    if (isCurrentMonth && balance != null) {
      carriedBalance =
          balance -
          days.values.fold<double>(
            0,
            (total, row) => total + row.balanceChange,
          );
      hasCarriedBalance = true;
    }

    final rows = <({int day, double fees, double topups, String balance})>[];
    for (var dayNumber = 1; dayNumber <= lastDay; dayNumber++) {
      final day = DateTime(_month.year, _month.month, dayNumber);
      final summary = days[day];
      if (summary?.hasBalance == true) {
        carriedBalance = summary!.balanceAfter;
        hasCarriedBalance = true;
      } else if (summary != null && hasCarriedBalance) {
        carriedBalance += summary.balanceChange;
      }
      rows.add((
        day: dayNumber,
        fees: summary?.fees ?? 0,
        topups: summary?.topups ?? 0,
        balance: hasCarriedBalance ? _money(carriedBalance) : '—',
      ));
    }

    return Scaffold(
      backgroundColor: _surfaceOf(context),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
          children: [
            _CommuterWalletCard(
              month: _kMonthNames[_month.month - 1],
              balance: _money(_amount(widget.owner._pointsBalance)),
              accountLabel: 'RIDER',
              onTopUp: () => unawaited(widget.owner._openTopupSheet()),
              config: widget.owner._walletCardConfig,
              heroTag: 'rider-load-wallet-card',
              onTap: () => widget.owner._openWalletCardDetail(
                heroTag: 'rider-load-wallet-card',
              ),
            ),
            const SizedBox(height: 14),
            _IoCard(
              radius: 16,
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 10, 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Transaction History',
                            style: TextStyle(
                              color: _inkOf(context),
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: _selectMonth,
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            backgroundColor: _tintOf(context),
                            foregroundColor: _accentOf(context),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 4,
                            ),
                          ),
                          child: Text(_kMonthNames[_month.month - 1]),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _totalCard(
                          context,
                          label: 'Total Fees',
                          amount: feesTotal,
                          negative: true,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _totalCard(
                          context,
                          label: 'Total TopUp',
                          amount: topupsTotal,
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 5, 14, 8),
                    child: _tableRow(
                      context,
                      date: 'Date',
                      fees: 'Fees',
                      topup: 'TopUp',
                      balance: 'Balance',
                      header: true,
                    ),
                  ),
                  Divider(height: 1, color: _hairlineOf(context)),
                  if (rows.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'No transactions this month',
                        style: TextStyle(color: _mutedOf(context)),
                      ),
                    )
                  else
                    for (final row in rows.reversed)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        child: _tableRow(
                          context,
                          date:
                              '${_kMonthNames[_month.month - 1].substring(0, 3)} ${row.day.toString().padLeft(2, '0')}',
                          fees: row.fees == 0 ? '—' : '-${_money(row.fees)}',
                          topup: row.topups == 0 ? '—' : _money(row.topups),
                          balance: row.balance,
                          feeRow: row.fees > 0,
                        ),
                      ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 2, 14, 12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Scroll to see more transactions',
                        style: TextStyle(
                          color: _mutedOf(context),
                          fontSize: 11,
                        ),
                      ),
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

  Widget _tableRow(
    BuildContext context, {
    required String date,
    required String fees,
    required String topup,
    required String balance,
    bool header = false,
    bool feeRow = false,
  }) {
    final color = header ? _inkOf(context) : _mutedOf(context);
    final style = TextStyle(
      color: feeRow ? _kStateAlert : color,
      fontSize: header ? 12 : 11,
      fontWeight: header ? FontWeight.w700 : FontWeight.w500,
    );
    return Row(
      children: [
        Expanded(flex: 3, child: Text(date, style: style)),
        Expanded(
          flex: 2,
          child: Text(fees, textAlign: TextAlign.right, style: style),
        ),
        Expanded(
          flex: 2,
          child: Text(
            topup,
            textAlign: TextAlign.right,
            style: style.copyWith(
              color: header
                  ? color
                  : topup == '—'
                  ? color
                  : _kStateVehicle,
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            balance,
            textAlign: TextAlign.right,
            style: style.copyWith(color: header ? color : _inkOf(context)),
          ),
        ),
      ],
    );
  }

  Widget _totalCard(
    BuildContext context, {
    required String label,
    required double amount,
    bool negative = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _raisedOf(context),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: _mutedOf(context), fontSize: 11)),
          const SizedBox(height: 3),
          Text(
            '${negative && amount > 0 ? '-' : ''}${_money(amount)}',
            style: TextStyle(
              color: _inkOf(context),
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _CommuterWalletCard extends StatefulWidget {
  const _CommuterWalletCard({
    required this.month,
    required this.balance,
    required this.accountLabel,
    this.onTopUp,
    this.showBalanceVisibilityToggle = false,
    this.config = const _WalletCardConfig(),
    this.heroTag,
    this.onTap,
  });

  final String month;
  final String balance;
  final String accountLabel;
  final VoidCallback? onTopUp;
  final bool showBalanceVisibilityToggle;
  final _WalletCardConfig config;
  final Object? heroTag;
  final VoidCallback? onTap;

  @override
  State<_CommuterWalletCard> createState() => _CommuterWalletCardState();
}

class _CommuterWalletCardState extends State<_CommuterWalletCard> {
  bool _balanceVisible = true;
  bool _pressed = false;

  String get _formattedBalance {
    final match = RegExp(r'\d+(?:\.\d+)?').firstMatch(widget.balance);
    if (match == null) return widget.balance;

    final amount = match.group(0)!;
    final parts = amount.split('.');
    final groupedInteger = parts.first.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    final formatted = parts.length == 1
        ? groupedInteger
        : '$groupedInteger.${parts.last}';
    return widget.balance.replaceRange(match.start, match.end, formatted);
  }

  @override
  Widget build(BuildContext context) {
    Widget card = KeyedSubtree(
      key: const ValueKey('commuter-wallet-card'),
      child: _WalletCardSurface(
        month: widget.month,
        formattedBalance: _formattedBalance,
        balanceVisible: _balanceVisible,
        accountLabel: widget.accountLabel,
        config: widget.config,
        showBalanceVisibilityToggle: widget.showBalanceVisibilityToggle,
        onToggleBalanceVisibility: () =>
            setState(() => _balanceVisible = !_balanceVisible),
        onTopUp: widget.onTopUp,
        showCompactFrozenBadge: true,
      ),
    );

    if (widget.heroTag != null) {
      card = Hero(
        tag: widget.heroTag!,
        child: Material(color: Colors.transparent, child: card),
      );
    }

    if (widget.onTap == null) return card;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: card,
      ),
    );
  }
}

class _WalletCardChip extends StatelessWidget {
  const _WalletCardChip();

  @override
  Widget build(BuildContext context) => Container(
    width: 43,
    height: 32,
    margin: const EdgeInsets.only(left: 14, bottom: 3),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFE6D4A1), Color(0xFFB99A58)],
      ),
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: const Color(0xFFF2E5C5), width: 0.6),
    ),
    child: Stack(
      children: [
        Align(
          alignment: Alignment.center,
          child: Container(height: 1, color: const Color(0x88816D42)),
        ),
        Align(
          alignment: Alignment.center,
          child: Container(width: 1, color: const Color(0x88816D42)),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: 9,
            height: 15,
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0x66816D42), width: 0.6),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Container(
            width: 9,
            height: 15,
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0x66816D42), width: 0.6),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ],
    ),
  );
}

class _WalletCardPatternPainter extends CustomPainter {
  const _WalletCardPatternPainter({required this.dark, this.colorful = false});

  final bool dark;
  final bool colorful;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 1.12, size.height * 0.3);
    final rings = colorful
        ? [
            (
              radius: size.width * 0.39,
              color: Colors.white.withValues(alpha: 0.16),
              width: 1.2,
            ),
            (
              radius: size.width * 0.52,
              color: Colors.white.withValues(alpha: 0.12),
              width: 1.1,
            ),
            (
              radius: size.width * 0.66,
              color: Colors.white.withValues(alpha: 0.09),
              width: 1.0,
            ),
            (
              radius: size.width * 0.8,
              color: Colors.white.withValues(alpha: 0.07),
              width: 1.0,
            ),
          ]
        : [
            (
              radius: size.width * 0.39,
              color: dark ? const Color(0x1FFFFFFF) : const Color(0x18315F84),
              width: 1.2,
            ),
            (
              radius: size.width * 0.52,
              color: dark ? const Color(0x1AD5B875) : const Color(0x1457965A),
              width: 1.1,
            ),
            (
              radius: size.width * 0.66,
              color: dark ? const Color(0x16FFFFFF) : const Color(0x12315F84),
              width: 1.0,
            ),
            (
              radius: size.width * 0.8,
              color: dark ? const Color(0x12D5B875) : const Color(0x1057965A),
              width: 1.0,
            ),
          ];
    for (final ring in rings) {
      canvas.drawCircle(
        center,
        ring.radius,
        Paint()
          ..color = ring.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = ring.width,
      );
    }

    final sweep = Rect.fromCircle(center: center, radius: size.width * 0.56);
    final sweepColors = colorful
        ? [
            Colors.white.withValues(alpha: 0.0),
            Colors.white.withValues(alpha: 0.16),
            Colors.white.withValues(alpha: 0.0),
          ]
        : (dark
              ? const [Color(0x00D5B875), Color(0x26D5B875), Color(0x00D5B875)]
              : const [
                  Color(0x00315F84),
                  Color(0x20315F84),
                  Color(0x00315F84),
                ]);
    canvas.drawArc(
      sweep,
      0.78,
      1.6,
      false,
      Paint()
        ..shader = LinearGradient(colors: sweepColors).createShader(sweep)
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.height * 0.34,
    );
  }

  @override
  bool shouldRepaint(covariant _WalletCardPatternPainter oldDelegate) =>
      dark != oldDelegate.dark || colorful != oldDelegate.colorful;
}

class _RiderLoadDay {
  double fees = 0;
  double topups = 0;
  double balanceChange = 0;
  double balanceAfter = 0;
  int lastTransactionTime = -1;
  bool hasBalance = false;
}

extension _RiderLoadView on _RoleHomeState {
  Widget buildRiderLoadPage() => _RiderLoadPage(owner: this);
}
