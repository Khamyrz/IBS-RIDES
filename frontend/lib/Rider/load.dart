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
  });

  final String month;
  final String balance;
  final String accountLabel;
  final VoidCallback? onTopUp;
  final bool showBalanceVisibilityToggle;

  @override
  State<_CommuterWalletCard> createState() => _CommuterWalletCardState();
}

class _CommuterWalletCardState extends State<_CommuterWalletCard> {
  bool _balanceVisible = true;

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
    final dark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = dark ? const Color(0xFFF4F1E8) : const Color(0xFF234F75);
    final secondaryColor = dark
        ? const Color(0xFFA8B5C6)
        : const Color(0xFF60758A);
    final balanceColor = dark ? Colors.white : const Color(0xFF173B5B);
    return ClipRRect(
      borderRadius: BorderRadius.circular(19),
      child: DecoratedBox(
        key: const ValueKey('commuter-wallet-card'),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: dark
                ? const [
                    Color(0xFF101A29),
                    Color(0xFF080D16),
                    Color(0xFF10192A),
                  ]
                : const [
                    Color(0xFFFFFFFF),
                    Color(0xFFF4F8FC),
                    Color(0xFFFFFFFF),
                  ],
          ),
          border: dark
              ? null
              : Border.all(color: const Color(0xFFD6E0E9), width: 1),
        ),
        child: CustomPaint(
          painter: _WalletCardPatternPainter(dark: dark),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(19, 13, 16, 18),
            child: Column(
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
                            style: TextStyle(
                              color: dark
                                  ? titleColor
                                  : const Color(0xFF57965A),
                            ),
                          ),
                          const TextSpan(text: 'C'),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'ASSURANCES & COMMUNITIES',
                        style: TextStyle(
                          color: secondaryColor,
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.05,
                        ),
                      ),
                    ),
                    Text(
                      widget.accountLabel,
                      key: ValueKey(
                        'commuter-wallet-${widget.accountLabel.toLowerCase()}',
                      ),
                      style: TextStyle(
                        color: secondaryColor,
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (widget.onTopUp != null)
                      IconButton(
                        key: const ValueKey('rider-load-topup'),
                        tooltip: 'Top up points',
                        visualDensity: VisualDensity.compact,
                        onPressed: widget.onTopUp,
                        icon: Icon(
                          Icons.add_card_rounded,
                          color: dark
                              ? const Color(0xFFF1F4F8)
                              : const Color(0xFF234F75),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Load Balance',
                  style: TextStyle(
                    color: titleColor,
                    fontSize: 14,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  '${widget.month} · Account Summary',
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
                            'Current load balance',
                            style: TextStyle(
                              color: secondaryColor,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _balanceVisible ? _formattedBalance : '••••••',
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
                    if (widget.showBalanceVisibilityToggle)
                      IconButton(
                        key: const ValueKey('wallet-balance-visibility'),
                        tooltip: _balanceVisible
                            ? 'Hide balance'
                            : 'Show balance',
                        visualDensity: VisualDensity.compact,
                        onPressed: () =>
                            setState(() => _balanceVisible = !_balanceVisible),
                        icon: Icon(
                          _balanceVisible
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
        ),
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
  const _WalletCardPatternPainter({required this.dark});

  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 1.12, size.height * 0.3);
    final rings = [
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
    final sweepColors = dark
        ? const [Color(0x00D5B875), Color(0x26D5B875), Color(0x00D5B875)]
        : const [Color(0x00315F84), Color(0x20315F84), Color(0x00315F84)];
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
      dark != oldDelegate.dark;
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
