part of '../main.dart';

enum _RiderRideHistoryFilterMode { date, month, year }

class _RiderHistoryPeriod {
  const _RiderHistoryPeriod({required this.at, required this.rides});

  final DateTime at;
  final List<Map<String, dynamic>> rides;
}

double? _riderHistoryFare(Object? value) {
  final fare = value is num ? value.toDouble() : double.tryParse('$value');
  return fare != null && fare.isFinite && fare >= 0 ? fare : null;
}

String _formatRiderHistoryFare(double fare) => '₱${fare.toStringAsFixed(2)}';

class _RiderRideHistoryHost extends StatefulWidget {
  const _RiderRideHistoryHost({required this.owner, required this.rides});

  final _RoleHomeState owner;
  final List<Map<String, dynamic>> rides;

  @override
  State<_RiderRideHistoryHost> createState() => _RiderRideHistoryHostState();
}

class _RiderRideHistoryHostState extends State<_RiderRideHistoryHost> {
  var _mode = _RiderRideHistoryFilterMode.date;
  DateTime? _selectedDay;
  DateTime? _selectedMonth;
  int? _selectedYear;
  bool _showRecords = false;
  _RiderRideHistoryFilterMode? _recordsReturnMode;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDay = DateTime(now.year, now.month, now.day);
  }

  bool get _showsDailyPeriods =>
      _mode == _RiderRideHistoryFilterMode.date ||
      (_mode == _RiderRideHistoryFilterMode.month && _selectedMonth != null);

  List<Map<String, dynamic>> get _filteredRides {
    if ((_mode == _RiderRideHistoryFilterMode.date && _selectedDay == null) ||
        (_mode == _RiderRideHistoryFilterMode.month &&
            _selectedMonth == null) ||
        (_mode == _RiderRideHistoryFilterMode.year && _selectedYear == null)) {
      return widget.rides;
    }
    return widget.rides.where((ride) {
      final at = widget.owner._commuterRideFilterTimestamp(ride);
      if (at == null) return false;
      switch (_mode) {
        case _RiderRideHistoryFilterMode.date:
          final day = _selectedDay;
          return day != null &&
              at.year == day.year &&
              at.month == day.month &&
              at.day == day.day;
        case _RiderRideHistoryFilterMode.month:
          final month = _selectedMonth;
          return month != null &&
              at.year == month.year &&
              at.month == month.month;
        case _RiderRideHistoryFilterMode.year:
          final year = _selectedYear;
          return year != null && at.year == year;
      }
    }).toList();
  }

  Future<void> _pickDay() async {
    final now = DateTime.now();
    if (_mode != _RiderRideHistoryFilterMode.date) {
      setState(() {
        _mode = _RiderRideHistoryFilterMode.date;
        _selectedDay = DateTime(now.year, now.month, now.day);
        _selectedMonth = null;
        _selectedYear = null;
      });
      return;
    }

    setState(() {
      _selectedDay ??= DateTime(now.year, now.month, now.day);
    });
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDay ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() {
        _mode = _RiderRideHistoryFilterMode.date;
        _selectedDay = picked;
      });
    }
  }

  Future<void> _pickMonth() async {
    final now = DateTime.now();
    if (_mode != _RiderRideHistoryFilterMode.month || _selectedMonth == null) {
      setState(() {
        _mode = _RiderRideHistoryFilterMode.month;
        _selectedMonth = DateTime(now.year, now.month);
        _selectedDay = null;
        _selectedYear = null;
      });
      return;
    }

    setState(() => _mode = _RiderRideHistoryFilterMode.month);
    final initial = _selectedMonth ?? DateTime(now.year, now.month);
    final choice = await showDialog<_CommuterMonthChoice>(
      context: context,
      builder: (dialogContext) {
        var year = initial.year;
        return StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Row(
              children: [
                IconButton(
                  key: const ValueKey('rider-filter-month-prev-year'),
                  onPressed: () => setDialogState(() => year--),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Text(
                    '$year',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  key: const ValueKey('rider-filter-month-next-year'),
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
                                .pop(_CommuterMonthChoice(year, month)),
                        key: ValueKey('rider-filter-month-$month'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(82, 44),
                        ),
                        child: Text(
                          const [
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
                          ][month - 1],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (choice != null && mounted) {
      setState(() {
        _mode = _RiderRideHistoryFilterMode.month;
        _selectedMonth = DateTime(choice.year, choice.month);
        _selectedDay = null;
        _selectedYear = null;
      });
    }
  }

  Future<void> _pickYear() async {
    final now = DateTime.now().year;
    if (_mode != _RiderRideHistoryFilterMode.year || _selectedYear == null) {
      setState(() {
        _mode = _RiderRideHistoryFilterMode.year;
        _selectedYear = now;
        _selectedDay = null;
        _selectedMonth = null;
      });
      return;
    }

    setState(() => _mode = _RiderRideHistoryFilterMode.year);
    final initial = _selectedYear ?? now;
    final choice = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select year'),
        content: SizedBox(
          width: 280,
          height: 280,
          child: ListView(
            children: [
              for (var year = now + 5; year >= 2000; year--)
                ListTile(
                  key: ValueKey('rider-filter-year-$year'),
                  selected: year == initial,
                  title: Text('$year'),
                  trailing: year == initial
                      ? const Icon(Icons.check_rounded)
                      : null,
                  onTap: () => Navigator.of(context).pop(year),
                ),
            ],
          ),
        ),
      ),
    );
    if (choice != null && mounted) {
      setState(() {
        _mode = _RiderRideHistoryFilterMode.year;
        _selectedYear = choice;
        _selectedDay = null;
        _selectedMonth = null;
      });
    }
  }

  void _clearFilter() {
    final now = DateTime.now();
    setState(() {
      _mode = _RiderRideHistoryFilterMode.date;
      _selectedDay = DateTime(now.year, now.month, now.day);
      _selectedMonth = null;
      _selectedYear = null;
      _showRecords = false;
      _recordsReturnMode = null;
    });
  }

  void _closeRecords() {
    setState(() {
      if (_recordsReturnMode == _RiderRideHistoryFilterMode.month) {
        _mode = _RiderRideHistoryFilterMode.month;
        _selectedDay = null;
      }
      _showRecords = false;
      _recordsReturnMode = null;
    });
  }

  void _openDateRecords(DateTime day) {
    setState(() {
      _recordsReturnMode = _mode;
      _mode = _RiderRideHistoryFilterMode.date;
      _selectedDay = day;
      if (_recordsReturnMode != _RiderRideHistoryFilterMode.month) {
        _selectedMonth = null;
        _selectedYear = null;
      }
      _showRecords = true;
    });
  }

  void _openMonthFromYear(DateTime month) {
    setState(() {
      _mode = _RiderRideHistoryFilterMode.month;
      _selectedMonth = DateTime(month.year, month.month);
      _selectedDay = null;
      _showRecords = false;
    });
  }

  Widget _filterChip({
    Key? key,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      key: key,
      height: 46,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? _accentOf(context) : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: active ? Colors.white : _inkOf(context),
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }

  List<_RiderHistoryPeriod> _periods() {
    final groups = <String, _RiderHistoryPeriod>{};
    for (final ride in _filteredRides) {
      final at = widget.owner._commuterRideFilterTimestamp(ride);
      if (at == null) continue;
      if (_mode == _RiderRideHistoryFilterMode.year &&
          _selectedYear != null &&
          _selectedYear == DateTime.now().year &&
          at.year == _selectedYear &&
          at.month > DateTime.now().month) {
        continue;
      }
      final key = switch (_mode) {
        _RiderRideHistoryFilterMode.date =>
          '${at.year}-${at.month.toString().padLeft(2, '0')}-${at.day.toString().padLeft(2, '0')}',
        _RiderRideHistoryFilterMode.month =>
          '${at.year}-${at.month.toString().padLeft(2, '0')}-${at.day.toString().padLeft(2, '0')}',
        _RiderRideHistoryFilterMode.year =>
          '${at.year}-${at.month.toString().padLeft(2, '0')}',
      };
      final existing = groups[key];
      if (existing == null) {
        groups[key] = _RiderHistoryPeriod(
          at: switch (_mode) {
            _RiderRideHistoryFilterMode.date => DateTime(
              at.year,
              at.month,
              at.day,
            ),
            _RiderRideHistoryFilterMode.month => DateTime(
              at.year,
              at.month,
              at.day,
            ),
            _RiderRideHistoryFilterMode.year => DateTime(at.year, at.month),
          },
          rides: [ride],
        );
      } else {
        existing.rides.add(ride);
      }
    }
    if (_mode == _RiderRideHistoryFilterMode.date && _selectedDay != null) {
      final day = _selectedDay!;
      final key =
          '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
      groups.putIfAbsent(
        key,
        () => _RiderHistoryPeriod(
          at: DateTime(day.year, day.month, day.day),
          rides: [],
        ),
      );
    } else if (_showsDailyPeriods) {
      final now = DateTime.now();
      final month = _mode == _RiderRideHistoryFilterMode.month
          ? _selectedMonth!
          : DateTime(now.year, now.month);
      final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
      final lastDay = month.year == now.year && month.month == now.month
          ? now.day
          : daysInMonth;
      for (var day = 1; day <= lastDay; day++) {
        final at = DateTime(month.year, month.month, day);
        final key =
            '${at.year}-${at.month.toString().padLeft(2, '0')}-${at.day.toString().padLeft(2, '0')}';
        groups.putIfAbsent(key, () => _RiderHistoryPeriod(at: at, rides: []));
      }
    }
    if (_mode == _RiderRideHistoryFilterMode.year && _selectedYear != null) {
      final now = DateTime.now();
      final lastMonth = _selectedYear == now.year ? now.month : 12;
      for (var month = 1; month <= lastMonth; month++) {
        final at = DateTime(_selectedYear!, month);
        final key = '${at.year}-${at.month.toString().padLeft(2, '0')}';
        groups.putIfAbsent(key, () => _RiderHistoryPeriod(at: at, rides: []));
      }
    }
    final periods = groups.values.toList()
      ..sort((a, b) => b.at.compareTo(a.at));
    return periods;
  }

  int _periodTripCount(_RiderHistoryPeriod period) {
    final rideIds = <int>{};
    var ridesWithoutIds = 0;
    for (final ride in period.rides) {
      final rideId = _historyInt(ride['id']);
      if (rideId > 0) {
        rideIds.add(rideId);
      } else {
        ridesWithoutIds++;
      }
    }
    return rideIds.length + ridesWithoutIds;
  }

  int _periodPassengerCount(_RiderHistoryPeriod period) {
    final passengerIds = <int>{};
    for (final ride in period.rides) {
      final passengerId = _historyInt(
        ride['commuter_id'] ?? ride['commuterId'],
      );
      if (passengerId > 0) passengerIds.add(passengerId);
    }
    return passengerIds.length;
  }

  double? _periodFareTotal(_RiderHistoryPeriod period) {
    var total = 0.0;
    var hasFare = false;
    for (final ride in period.rides) {
      if (widget.owner._commuterRideStatus(ride).toLowerCase() != 'completed') {
        continue;
      }
      final fare = _riderHistoryFare(ride['fare_amount']);
      if (fare == null) continue;
      total += fare;
      hasFare = true;
    }
    return hasFare ? total : null;
  }

  double? _fareTotal(Iterable<Map<String, dynamic>> rides) {
    var total = 0.0;
    var hasFare = false;
    for (final ride in rides) {
      if (widget.owner._commuterRideStatus(ride).toLowerCase() != 'completed') {
        continue;
      }
      final fare = _riderHistoryFare(ride['fare_amount']);
      if (fare == null) continue;
      total += fare;
      hasFare = true;
    }
    return hasFare ? total : null;
  }

  int _historyInt(Object? value) =>
      value is int ? value : int.tryParse('$value') ?? 0;

  String _periodFareLabel(_RiderHistoryPeriod period) {
    final fare = _periodFareTotal(period);
    return fare == null ? '—' : _formatRiderHistoryFare(fare);
  }

  Widget _periodMetric({required String label, required int value}) {
    return SizedBox(
      width: label == 'Trip' ? 58 : 72,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$value',
            style: TextStyle(
              color: _inkOf(context),
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: _mutedOf(context),
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryTile({
    Key? key,
    required IconData icon,
    required String label,
    required String value,
    int flex = 1,
    bool prominent = false,
  }) {
    final earningsGreen = Colors.green.shade700;
    return Expanded(
      flex: flex,
      child: Container(
        key: key,
        padding: prominent
            ? const EdgeInsets.symmetric(horizontal: 10, vertical: 10)
            : const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: prominent
              ? earningsGreen.withValues(alpha: 0.10)
              : _raisedOf(context),
          borderRadius: BorderRadius.circular(prominent ? 16 : 12),
          border: Border.all(
            color: prominent
                ? earningsGreen.withValues(alpha: 0.48)
                : _hairlineOf(context),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: prominent ? 17 : 14,
                  color: prominent ? earningsGreen : _accentOf(context),
                ),
                SizedBox(width: prominent ? 5 : 3),
                Expanded(
                  child: FittedBox(
                    alignment: Alignment.centerLeft,
                    fit: BoxFit.scaleDown,
                    child: Text(
                      value,
                      maxLines: 1,
                      style: TextStyle(
                        color: prominent ? earningsGreen : _inkOf(context),
                        fontSize: prominent ? 19 : 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: prominent ? 5 : 3),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: prominent ? earningsGreen : _mutedOf(context),
                fontSize: prominent ? 10 : 8,
                height: 1.15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _overviewPage() {
    const monthNames = [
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
    final scopedRides = _filteredRides;
    final completed = scopedRides
        .where(
          (ride) =>
              widget.owner._commuterRideStatus(ride).toLowerCase() ==
              'completed',
        )
        .length;
    final cancelled = scopedRides.where((ride) {
      final status = widget.owner._commuterRideStatus(ride).toLowerCase();
      return status == 'cancelled' ||
          status == 'canceled' ||
          status == 'rejected';
    }).length;
    final earnings = _fareTotal(scopedRides);
    final earningsLabel = switch (_mode) {
      _RiderRideHistoryFilterMode.date =>
        _selectedDay != null &&
                _selectedDay!.year == DateTime.now().year &&
                _selectedDay!.month == DateTime.now().month &&
                _selectedDay!.day == DateTime.now().day
            ? "Today's earning"
            : 'Date earning',
      _RiderRideHistoryFilterMode.month => 'Month Earnings',
      _RiderRideHistoryFilterMode.year => 'Year earning',
    };
    final periods = _periods();
    final hasSelection =
        (_mode == _RiderRideHistoryFilterMode.date && _selectedDay != null) ||
        (_mode == _RiderRideHistoryFilterMode.month &&
            _selectedMonth != null) ||
        (_mode == _RiderRideHistoryFilterMode.year && _selectedYear != null);
    final dayLabel = _selectedDay == null
        ? 'Date'
        : '${_selectedDay!.day} ${monthNames[_selectedDay!.month - 1]}';
    final monthLabel = _selectedMonth == null
        ? 'Month'
        : '${monthNames[_selectedMonth!.month - 1]} ${_selectedMonth!.year}';
    final yearLabel = _selectedYear == null ? 'Year' : '$_selectedYear';

    return Scaffold(
      appBar: AppBar(title: const Text('Ride History'), centerTitle: false),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 18),
          children: [
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 52,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: _raisedOf(context),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: _hairlineOf(context)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _filterChip(
                            key: const ValueKey('rider-overview-filter-date'),
                            label: dayLabel,
                            active: _mode == _RiderRideHistoryFilterMode.date,
                            onTap: _pickDay,
                          ),
                        ),
                        Expanded(
                          child: _filterChip(
                            key: const ValueKey('rider-overview-filter-month'),
                            label: monthLabel,
                            active: _mode == _RiderRideHistoryFilterMode.month,
                            onTap: _pickMonth,
                          ),
                        ),
                        Expanded(
                          child: _filterChip(
                            key: const ValueKey('rider-overview-filter-year'),
                            label: yearLabel,
                            active: _mode == _RiderRideHistoryFilterMode.year,
                            onTap: _pickYear,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (hasSelection) ...[
                  const SizedBox(width: 6),
                  IconButton(
                    key: const ValueKey('rider-overview-filter-clear'),
                    tooltip: 'Clear ride filter',
                    onPressed: _clearFilter,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _summaryTile(
                  key: const ValueKey('rider-all-rides-summary'),
                  icon: Icons.route_rounded,
                  label: 'All rides',
                  value: '${scopedRides.length}',
                ),
                const SizedBox(width: 8),
                _summaryTile(
                  key: const ValueKey('rider-completed-summary'),
                  icon: Icons.check_circle_outline_rounded,
                  label: 'Completed',
                  value: '$completed',
                ),
                const SizedBox(width: 8),
                _summaryTile(
                  key: const ValueKey('rider-cancelled-summary'),
                  icon: Icons.cancel_outlined,
                  label: 'Cancelled',
                  value: '$cancelled',
                ),
                const SizedBox(width: 8),
                _summaryTile(
                  key: const ValueKey('rider-earnings-summary'),
                  icon: Icons.payments_outlined,
                  label: earningsLabel,
                  value: earnings == null
                      ? '—'
                      : _formatRiderHistoryFare(earnings),
                  flex: 2,
                  prominent: true,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              switch (_mode) {
                _RiderRideHistoryFilterMode.date => 'RIDES BY DATE',
                _RiderRideHistoryFilterMode.month => 'RIDES BY DATE',
                _RiderRideHistoryFilterMode.year => 'RIDES BY MONTH',
              },
              style: TextStyle(
                color: _mutedOf(context),
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(height: 8),
            if (periods.isNotEmpty)
              Padding(
                key: const ValueKey('rider-period-metrics-header'),
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
                child: Row(
                  children: [
                    const SizedBox(width: 54),
                    Expanded(
                      child: Text(
                        switch (_mode) {
                          _RiderRideHistoryFilterMode.date => 'DATE',
                          _RiderRideHistoryFilterMode.month => 'DATE',
                          _RiderRideHistoryFilterMode.year => 'MONTH',
                        },
                        style: TextStyle(
                          color: _mutedOf(context),
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 72,
                      child: Text(
                        'Passengers',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _mutedOf(context),
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 58,
                      child: Text(
                        'Trips',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _mutedOf(context),
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 82,
                      child: Text(
                        'Fare',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: _mutedOf(context),
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 32),
                  ],
                ),
              ),
            if (periods.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 44),
                child: Column(
                  children: [
                    Icon(
                      Icons.history_rounded,
                      size: 42,
                      color: _mutedOf(context),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'No ride history yet',
                      style: TextStyle(
                        color: _inkOf(context),
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              )
            else
              for (final period in periods)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _IoCard(
                    radius: 14,
                    padding: EdgeInsets.zero,
                    child: InkWell(
                      key: ValueKey(switch (_mode) {
                        _RiderRideHistoryFilterMode.date =>
                          'rider-period-date-${period.at.year}-${period.at.month}-${period.at.day}',
                        _RiderRideHistoryFilterMode.month =>
                          'rider-period-date-${period.at.year}-${period.at.month}-${period.at.day}',
                        _RiderRideHistoryFilterMode.year =>
                          'rider-period-month-${period.at.year}-${period.at.month}',
                      }),
                      onTap: () => switch (_mode) {
                        _RiderRideHistoryFilterMode.date => _openDateRecords(
                          period.at,
                        ),
                        _RiderRideHistoryFilterMode.month => _openDateRecords(
                          period.at,
                        ),
                        _RiderRideHistoryFilterMode.year => _openMonthFromYear(
                          period.at,
                        ),
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _accentOf(context)
                                    .withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                switch (_mode) {
                                  _RiderRideHistoryFilterMode.date =>
                                    Icons.calendar_today_rounded,
                                  _RiderRideHistoryFilterMode.month =>
                                    Icons.calendar_today_rounded,
                                  _RiderRideHistoryFilterMode.year =>
                                    Icons.calendar_month_rounded,
                                },
                                size: 20,
                                color: _accentOf(context),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                switch (_mode) {
                                  _RiderRideHistoryFilterMode.date =>
                                    '${period.at.day} ${monthNames[period.at.month - 1]}',
                                  _RiderRideHistoryFilterMode.month =>
                                    '${period.at.day} ${monthNames[period.at.month - 1]}',
                                  _RiderRideHistoryFilterMode.year =>
                                    '${monthNames[period.at.month - 1]} ${period.at.year}',
                                },
                                style: TextStyle(
                                  color: _inkOf(context),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Row(
                              key: ValueKey(switch (_mode) {
                                _RiderRideHistoryFilterMode.date =>
                                  'rider-period-metrics-date-${period.at.year}-${period.at.month}-${period.at.day}',
                                _RiderRideHistoryFilterMode.month =>
                                  'rider-period-metrics-date-${period.at.year}-${period.at.month}-${period.at.day}',
                                _RiderRideHistoryFilterMode.year =>
                                  'rider-period-metrics-month-${period.at.year}-${period.at.month}',
                              }),
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _periodMetric(
                                  label: 'Passenger',
                                  value: _periodPassengerCount(period),
                                ),
                                const SizedBox(width: 8),
                                _periodMetric(
                                  label: 'Trip',
                                  value: _periodTripCount(period),
                                ),
                              ],
                            ),
                            const SizedBox(width: 4),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 82,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _periodFareLabel(period),
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      color: _periodFareTotal(period) == null
                                          ? _inkOf(context)
                                          : Colors.green.shade700,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Text(
                                    'Fare',
                                    style: TextStyle(
                                      color: _mutedOf(context),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: _mutedOf(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const monthNames = [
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
    final monthLabel = _selectedMonth == null
        ? 'Month'
        : '${monthNames[_selectedMonth!.month - 1]} ${_selectedMonth!.year}';
    final yearLabel = _selectedYear == null ? 'Year' : '$_selectedYear';
    final dayLabel = _selectedDay == null
        ? 'Date'
        : '${_selectedDay!.day} ${monthNames[_selectedDay!.month - 1]}';
    final hasConstraint =
        (_mode == _RiderRideHistoryFilterMode.date && _selectedDay != null) ||
        (_mode == _RiderRideHistoryFilterMode.month &&
            _selectedMonth != null) ||
        (_mode == _RiderRideHistoryFilterMode.year && _selectedYear != null);
    final filterBar = Container(
      key: const ValueKey('rider-ride-history-filter-bar'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 52,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: _raisedOf(context),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: _hairlineOf(context)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _filterChip(
                      key: const ValueKey('rider-filter-date'),
                      label: dayLabel,
                      active: _mode == _RiderRideHistoryFilterMode.date,
                      onTap: _pickDay,
                    ),
                  ),
                  Expanded(
                    child: _filterChip(
                      key: const ValueKey('rider-filter-month'),
                      label: monthLabel,
                      active: _mode == _RiderRideHistoryFilterMode.month,
                      onTap: _pickMonth,
                    ),
                  ),
                  Expanded(
                    child: _filterChip(
                      key: const ValueKey('rider-filter-year'),
                      label: yearLabel,
                      active: _mode == _RiderRideHistoryFilterMode.year,
                      onTap: _pickYear,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (hasConstraint)
            IconButton(
              key: const ValueKey('rider-filter-clear'),
              tooltip: 'Clear ride filter',
              onPressed: _clearFilter,
              icon: const Icon(Icons.close_rounded),
            ),
        ],
      ),
    );
    if (_showRecords) {
      return PopScope<void>(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) _closeRecords();
        },
        child: widget.owner._buildRiderRideHistoryRecordsPage(
          _filteredRides,
          filterBar,
          onClose: _closeRecords,
        ),
      );
    }
    return _overviewPage();
  }
}

extension _RiderRideHistoryView on _RoleHomeState {
  Widget buildRiderRideHistoryPage(List<Map<String, dynamic>> rides) {
    return _RiderRideHistoryHost(owner: this, rides: rides);
  }

  String _riderRideCommuterName(Map<String, dynamic> ride) {
    final first = ride['commuter_first_name'];
    final last = ride['commuter_last_name'];
    final name = [
      first is String ? first.trim() : '',
      last is String ? last.trim() : '',
    ].where((part) => part.isNotEmpty).join(' ');
    return name.isEmpty ? 'Commuter' : name;
  }

  Widget _buildRiderRideHistoryRecordsPage(
    List<Map<String, dynamic>> rides,
    Widget filterBar, {
    VoidCallback? onClose,
  }) {
    return Scaffold(
      appBar: AppBar(
        leading: onClose == null
            ? null
            : IconButton(
                key: const ValueKey('rider-ride-history-back'),
                tooltip: 'Back to ride history overview',
                onPressed: onClose,
                icon: const Icon(Icons.arrow_back_rounded),
              ),
        title: Row(
          children: [
            const Expanded(child: Text('Ride Records')),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _raisedOf(context),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: _hairlineOf(context)),
              ),
              child: Text(
                '${rides.length}',
                style: TextStyle(
                  color: _mutedOf(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: filterBar,
        ),
      ),
      body: rides.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.history_rounded,
                      size: 42,
                      color: _mutedOf(context),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No ride records yet',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: _inkOf(context),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Your completed trips will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: _mutedOf(context)),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
              itemCount: rides.length,
              itemBuilder: (context, index) {
                final ride = rides[index];
                final status = _commuterRideStatus(ride);
                final commuterName = _riderRideCommuterName(ride);
                final timestamp = _commuterRideTimestamp(ride);
                final fare = _riderHistoryFare(ride['fare_amount']);
                final pickup =
                    _commuterRideFirstText([
                      ride['pickup_label'],
                      ride['pickup'],
                    ]) ??
                    'Pickup';
                final destination =
                    _commuterRideFirstText([
                      ride['destination_label'],
                      ride['destination'],
                    ]) ??
                    'Destination';
                final statusColor = _commuterRideStatusColor(context, status);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _IoCard(
                    radius: 16,
                    padding: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  timestamp,
                                  style: TextStyle(
                                    color: _mutedOf(context),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  status,
                                  style: TextStyle(
                                    color: statusColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          InkWell(
                            key: ValueKey(
                              'rider-ride-commuter-${_intValue(ride['id'])}',
                            ),
                            borderRadius: BorderRadius.circular(6),
                            onTap: () =>
                                unawaited(_showRiderCommuterDetails(ride)),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Text(
                                commuterName,
                                style: TextStyle(
                                  color: _inkOf(context),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Commuter',
                            style: TextStyle(
                              color: _mutedOf(context),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text(
                                'Fare',
                                style: TextStyle(
                                  color: _mutedOf(context),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                fare == null
                                    ? 'Not provided'
                                    : _formatRiderHistoryFare(fare),
                                key: ValueKey(
                                  'rider-ride-fare-${_intValue(ride['id'])}',
                                ),
                                style: TextStyle(
                                  color: fare == null
                                      ? _mutedOf(context)
                                      : Colors.green.shade700,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () =>
                                  unawaited(_showCommuterRideRouteSheet(ride)),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 3,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.route_rounded,
                                      size: 18,
                                      color: _accentOf(context),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '$pickup → $destination',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: _inkOf(context),
                                          fontSize: 13,
                                          height: 1.25,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 11),
                          Divider(
                            height: 1,
                            thickness: 1,
                            color: _hairlineOf(context),
                          ),
                          const SizedBox(height: 7),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Ride details',
                                  style: TextStyle(
                                    color: _mutedOf(context),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () =>
                                    unawaited(_showRiderRideDetails(ride)),
                                style: TextButton.styleFrom(
                                  foregroundColor: _accentOf(context),
                                  visualDensity: VisualDensity.compact,
                                  textStyle: const TextStyle(fontSize: 11),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                ),
                                child: const Text('View details →'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _showRiderRideDetails(Map<String, dynamic> ride) async {
    final rideId = _intValue(ride['id']);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: _surfaceOf(context),
      builder: (sheetContext) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.52,
        minChildSize: 0.35,
        maxChildSize: 0.82,
        builder: (context, scrollController) =>
            FutureBuilder<Map<String, dynamic>>(
              future: rideId == 0
                  ? Future<Map<String, dynamic>>.value(const {})
                  : widget.api.rideDetails(rideId),
              builder: (context, snapshot) {
                final details = snapshot.data;
                final commuterName = _riderRideCommuterName(details ?? ride);
                final pickup =
                    _commuterRideFirstText([
                      details?['pickup_label'],
                      ride['pickup_label'],
                      details?['pickup'],
                      ride['pickup'],
                    ]) ??
                    'Pickup unavailable';
                final destination =
                    _commuterRideFirstText([
                      details?['destination_label'],
                      ride['destination_label'],
                      details?['destination'],
                      ride['destination'],
                    ]) ??
                    'Destination unavailable';
                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: ListView(
                    controller: scrollController,
                    children: [
                      Center(
                        child: Container(
                          width: 36,
                          height: 4,
                          decoration: BoxDecoration(
                            color: _hairlineOf(context),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Ride #$rideId',
                        style: TextStyle(
                          color: _inkOf(context),
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (snapshot.connectionState == ConnectionState.waiting)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 28),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else ...[
                        _commuterRideDetailRow(
                          context,
                          'Ride time',
                          _commuterRideTimestamp(details ?? ride),
                        ),
                        _commuterRideDetailRow(
                          context,
                          'Status',
                          _commuterRideStatus(details ?? ride),
                        ),
                        _commuterRideDetailRow(
                          context,
                          'Commuter',
                          commuterName,
                        ),
                        _commuterRideDetailRow(context, 'Pickup', pickup),
                        _commuterRideDetailRow(
                          context,
                          'Destination',
                          destination,
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
      ),
    );
  }

  Future<void> _showRiderCommuterDetails(Map<String, dynamic> ride) async {
    final rideId = _intValue(ride['id']);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: _surfaceOf(context),
      shape: _kModalSheetShape,
      builder: (sheetContext) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.48,
        minChildSize: 0.35,
        maxChildSize: 0.78,
        builder: (context, scrollController) =>
            FutureBuilder<Map<String, dynamic>>(
              future: rideId > 0
                  ? widget.api.rideDetails(rideId)
                  : Future<Map<String, dynamic>>.value(const {}),
              builder: (context, snapshot) {
                final commuter = {...ride, ...?snapshot.data};
                final name = _riderRideCommuterName(commuter);
                final photoPath = commuter['commuter_photo_path'];
                final photo = photoPath is String && photoPath.isNotEmpty
                    ? _photoUrl(photoPath)
                    : null;
                final tenure = _accountTenureLabel(
                  commuter['commuter_created_at'],
                );
                final pickup =
                    _commuterRideFirstText([
                      commuter['pickup_label'],
                      commuter['pickup'],
                    ]) ??
                    'Pickup location unavailable';
                final destination =
                    _commuterRideFirstText([
                      commuter['destination_label'],
                      commuter['destination'],
                    ]) ??
                    'Destination unavailable';

                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
                  child: ListView(
                    controller: scrollController,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 29,
                            backgroundColor: _raisedOf(context),
                            foregroundImage: photo == null
                                ? null
                                : NetworkImage(photo),
                            onForegroundImageError: photo == null
                                ? null
                                : (_, _) {},
                            child: Icon(
                              Icons.person_outline_rounded,
                              size: 31,
                              color: _accentOf(context),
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
                                    color: _inkOf(context),
                                    fontSize: 21,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Commuter · Ride #$rideId',
                                  style: TextStyle(
                                    color: _mutedOf(context),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Close commuter details',
                            onPressed: () => Navigator.of(sheetContext).pop(),
                            icon: Icon(
                              Icons.close_rounded,
                              color: _mutedOf(context),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      if (snapshot.connectionState == ConnectionState.waiting)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        ),
                      if (snapshot.hasError)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _kStateAlert.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _kStateAlert.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Text(
                            'Couldn’t load the latest commuter details. Showing saved ride history.',
                            style: TextStyle(
                              color: _kStateAlert,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      if (tenure != null) ...[
                        const SizedBox(height: 10),
                        _commuterDetailTile(
                          icon: Icons.verified_user_outlined,
                          title: 'Account tenure',
                          value: tenure,
                        ),
                      ],
                      const SizedBox(height: 10),
                      _commuterDetailTile(
                        icon: Icons.route_outlined,
                        title: 'Ride status',
                        value: _commuterRideStatus(commuter),
                      ),
                      const SizedBox(height: 16),
                      _rideDetailPoint(
                        context: context,
                        icon: Icons.trip_origin_rounded,
                        color: _RideProgressPalette.green,
                        title: 'Pickup',
                        value: pickup,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 12,
                          top: 3,
                          bottom: 3,
                        ),
                        child: Container(
                          width: 2,
                          height: 18,
                          color: _RideProgressPalette.green.withValues(
                            alpha: 0.5,
                          ),
                        ),
                      ),
                      _rideDetailPoint(
                        context: context,
                        icon: Icons.flag_rounded,
                        color: _kStateAlert,
                        title: 'Destination',
                        value: destination,
                      ),
                    ],
                  ),
                );
              },
            ),
      ),
    );
  }
}
