part of '../main.dart';

extension _CommuterTransactionView on _RoleHomeState {
  String _commuterPointsStamp(Object? value) {
    final at = _parseUtcTimestamp(value)?.toLocal();
    if (at == null) return '';

    return '${at.day} ${_kMonthNames[at.month - 1]} · ${_chatTimeLabel(at)}';
  }

  List<({DateTime? at, Map<String, dynamic> row, bool topup})>
  _commuterTransactionEntries() {
    final entries =
        <({DateTime? at, Map<String, dynamic> row, bool topup})>[
          for (final row in _topupHistory)
            (at: _parseUtcTimestamp(row['created_at']), row: row, topup: true),
          for (final row in _pointsTransactions)
            if (row['kind'] == 'Reversal')
              (
                at: _parseUtcTimestamp(row['created_at']),
                row: row,
                topup: false,
              ),
        ]..sort(
          (a, b) => (b.at ?? DateTime.fromMillisecondsSinceEpoch(0)).compareTo(
            a.at ?? DateTime.fromMillisecondsSinceEpoch(0),
          ),
        );
    return entries.take(20).toList();
  }

  Widget _commuterTransactionCard() {
    final l = widget.locale;
    return _IoCard(
      radius: 18,
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: _IoKey(
          icon: Icons.receipt_long_rounded,
          tone: _accentOf(context),
        ),
        title: Text(
          _tr(l, 'transaction_history'),
          style: TextStyle(fontWeight: FontWeight.w600, color: _inkOf(context)),
        ),
        subtitle: Text(
          _tr(l, 'transaction_subtitle'),
          style: TextStyle(color: _mutedOf(context)),
        ),
        trailing: Icon(Icons.chevron_right, color: _mutedOf(context)),
        onTap: _openCommuterTransactionHistory,
      ),
    );
  }

  void _openCommuterTransactionHistory() {
    unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => _commuterTransactionHistoryPage(),
        ),
      ),
    );
  }

  Widget _commuterTransactionHistoryPage() {
    final l = widget.locale;
    final rows = _commuterTransactionEntries();
    return Scaffold(
      appBar: AppBar(
        title: Text(_tr(l, 'transaction_history_title')),
        actions: [
          IconButton(
            tooltip: _tr(l, 'new_top_up'),
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => unawaited(_openTopupSheet()),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _IoCard(
            radius: 18,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                if (rows.isEmpty)
                  ListTile(
                    leading: const Icon(Icons.inbox_outlined),
                    title: Text(_tr(l, 'no_transactions')),
                    subtitle: Text(
                      _tr(l, 'no_transactions_subtitle'),
                      style: TextStyle(color: _mutedOf(context)),
                    ),
                  ),
                for (final entry in rows) ...[
                  if (entry != rows.first) const _IoSeparator(indent: 68),
                  if (entry.topup)
                    _commuterTopupHistoryTile(entry.row)
                  else
                    _commuterPointsMovementTile(entry.row),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _commuterTopupHistoryTile(Map<String, dynamic> row) {
    final l = widget.locale;
    final status = '${row['status'] ?? 'Pending'}';
    final label = status == 'Completed'
        ? _tr(l, 'successful')
        : status == 'Rejected'
        ? _tr(l, 'cancelled')
        : _tr(l, 'pending');
    final tone = status == 'Completed'
        ? _kStateVehicle
        : status == 'Rejected'
        ? _kStateAlert
        : _accentOf(context);
    final icon = status == 'Completed'
        ? Icons.check_circle_outline
        : status == 'Rejected'
        ? Icons.cancel_outlined
        : Icons.hourglass_top_rounded;
    return ListTile(
      leading: _IoKey(icon: icon, tone: tone, size: 30),
      title: Text(
        _topupPeso(row['amount']),
        style: TextStyle(fontWeight: FontWeight.w700, color: _inkOf(context)),
      ),
      subtitle: Text(
        '$label · ${_commuterPointsStamp(row['created_at'])}',
        style: TextStyle(color: _mutedOf(context)),
      ),
      trailing: Icon(Icons.chevron_right, color: _mutedOf(context)),
      onTap: () => unawaited(_showTopupReceipt(row)),
    );
  }

  Widget _commuterPointsMovementTile(Map<String, dynamic> movement) {
    final l = widget.locale;
    final credited = movement['entry_type'] == 'Credit';
    final amount = '${credited ? '+' : '-'}${movement['amount'] ?? '0.00'}';
    final note = movement['note'] is String
        ? (movement['note'] as String).trim()
        : '';
    final kind = movement['kind'] is String
        ? (movement['kind'] as String)
        : 'Change';
    final reverted = _intValue(movement['reverted']) == 1;
    final stamp = _commuterPointsStamp(movement['created_at']);

    return ListTile(
      leading: _IoKey(
        icon: credited ? Icons.add_circle_outline : Icons.remove_circle_outline,
        tone: credited ? _kStateVehicle : _kStateAlert,
        size: 30,
      ),
      title: Text(
        reverted ? '$kind · reverted' : kind,
        style: TextStyle(fontWeight: FontWeight.w600, color: _inkOf(context)),
      ),
      subtitle: Text(
        [
          if (note.isNotEmpty) note,
          if (stamp.isNotEmpty) stamp,
          _tr(l, 'leaves_balance',
              {'bal': '${movement['balance_after'] ?? '0.00'}'}),
        ].join(' · '),
        style: TextStyle(color: _mutedOf(context)),
      ),
      trailing: Text(
        '$amount pts',
        style: TextStyle(
          color: credited ? _kStateVehicle : _kStateAlert,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
