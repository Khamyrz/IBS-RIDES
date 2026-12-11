part of '../main.dart';

class _CommuterRiderProfileLookup {
  const _CommuterRiderProfileLookup({
    required this.identity,
    required this.profile,
    required this.loading,
    this.error,
  });

  final Map<String, dynamic> identity;
  final Map<String, dynamic> profile;
  final bool loading;
  final String? error;
}

class _CommuterRideRoutePreview {
  const _CommuterRideRoutePreview({
    required this.pickup,
    required this.destination,
    required this.route,
    required this.pickupLabel,
    required this.destinationLabel,
    required this.meters,
    required this.seconds,
  });

  final LatLng pickup;
  final LatLng destination;
  final List<LatLng> route;
  final String pickupLabel;
  final String destinationLabel;
  final double meters;
  final double seconds;
}

enum _CommuterRideHistoryFilterMode { date, month, year }

class _CommuterHistoryPeriod {
  const _CommuterHistoryPeriod({required this.at, required this.rides});

  final DateTime at;
  final List<Map<String, dynamic>> rides;
}

double? _commuterHistoryFare(Object? value) {
  final fare = value is num ? value.toDouble() : double.tryParse('$value');
  return fare != null && fare.isFinite && fare >= 0 ? fare : null;
}

String _formatCommuterHistoryFare(double fare) => '₱${fare.toStringAsFixed(2)}';

class _CommuterRideHistoryHost extends StatefulWidget {
  const _CommuterRideHistoryHost({required this.owner, required this.rides});

  final _RoleHomeState owner;
  final List<Map<String, dynamic>> rides;

  @override
  State<_CommuterRideHistoryHost> createState() =>
      _CommuterRideHistoryHostState();
}

class _CommuterRideHistoryHostState extends State<_CommuterRideHistoryHost> {
  var _mode = _CommuterRideHistoryFilterMode.date;
  DateTime? _selectedDay = DateTime.now();
  DateTime? _selectedMonth;
  int? _selectedYear;
  bool _showRecords = false;
  _CommuterRideHistoryFilterMode? _recordsReturnMode;

  List<Map<String, dynamic>> get _filteredRides {
    if (_mode == _CommuterRideHistoryFilterMode.date && _selectedDay == null) {
      return widget.rides;
    }
    return widget.rides.where((ride) {
      final at = widget.owner._commuterRideFilterTimestamp(ride);
      if (at == null) return false;
      switch (_mode) {
        case _CommuterRideHistoryFilterMode.date:
          final day = _selectedDay;
          return day != null &&
              at.year == day.year &&
              at.month == day.month &&
              at.day == day.day;
        case _CommuterRideHistoryFilterMode.month:
          final month = _selectedMonth;
          return month != null &&
              at.year == month.year &&
              at.month == month.month;
        case _CommuterRideHistoryFilterMode.year:
          final year = _selectedYear;
          return year != null && at.year == year;
      }
    }).toList();
  }

  Future<void> _pickDay() async {
    final now = DateTime.now();
    if (_mode != _CommuterRideHistoryFilterMode.date || _selectedDay == null) {
      setState(() {
        _mode = _CommuterRideHistoryFilterMode.date;
        _selectedDay = DateTime(now.year, now.month, now.day);
      });
      return;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDay ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() {
        _mode = _CommuterRideHistoryFilterMode.date;
        _selectedDay = picked;
      });
    }
  }

  Future<void> _pickMonth() async {
    final now = DateTime.now();
    if (_mode != _CommuterRideHistoryFilterMode.month ||
        _selectedMonth == null) {
      setState(() {
        _mode = _CommuterRideHistoryFilterMode.month;
        _selectedMonth = DateTime(now.year, now.month);
      });
      return;
    }

    final initial = _selectedMonth!;
    final choice = await showDialog<_CommuterMonthChoice>(
      context: context,
      builder: (dialogContext) {
        var year = initial.year;
        return StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Row(
              children: [
                IconButton(
                  key: const ValueKey('commuter-filter-month-prev-year'),
                  tooltip: 'Previous year',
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
                  key: const ValueKey('commuter-filter-month-next-year'),
                  tooltip: 'Next year',
                  onPressed: year >= DateTime.now().year
                      ? null
                      : () => setDialogState(() => year++),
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
                        key: ValueKey('commuter-filter-month-$month'),
                        onPressed:
                            year == DateTime.now().year &&
                                month > DateTime.now().month
                            ? null
                            : () =>
                                  Navigator.of(dialogContext)
                                      .pop(_CommuterMonthChoice(year, month)),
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
        _mode = _CommuterRideHistoryFilterMode.month;
        _selectedMonth = DateTime(choice.year, choice.month);
      });
    }
  }

  Future<void> _pickYear() async {
    final now = DateTime.now().year;
    final initial = _selectedYear ?? now;
    if (_mode != _CommuterRideHistoryFilterMode.year || _selectedYear == null) {
      setState(() {
        _mode = _CommuterRideHistoryFilterMode.year;
        _selectedYear = now;
      });
      return;
    }

    final choice = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select year'),
        content: SizedBox(
          width: 280,
          height: 280,
          child: ListView(
            children: [
              for (var year = now; year >= 2000; year--)
                ListTile(
                  key: ValueKey('commuter-filter-year-$year'),
                  selected: year == initial,
                  minVerticalPadding: 12,
                  minTileHeight: 44,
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
        _mode = _CommuterRideHistoryFilterMode.year;
        _selectedYear = choice;
      });
    }
  }

  void _clearFilter() {
    setState(() {
      _mode = _CommuterRideHistoryFilterMode.date;
      _selectedDay = DateTime.now();
      _selectedMonth = null;
      _selectedYear = null;
      _showRecords = false;
      _recordsReturnMode = null;
    });
  }

  void _closeRecords() {
    setState(() {
      if (_recordsReturnMode == _CommuterRideHistoryFilterMode.month) {
        _mode = _CommuterRideHistoryFilterMode.month;
        _selectedDay = null;
      }
      _showRecords = false;
      _recordsReturnMode = null;
    });
  }

  void _openDateRecords(DateTime day) {
    setState(() {
      _recordsReturnMode = _mode;
      _mode = _CommuterRideHistoryFilterMode.date;
      _selectedDay = day;
      if (_recordsReturnMode != _CommuterRideHistoryFilterMode.month) {
        _selectedMonth = null;
        _selectedYear = null;
      }
      _showRecords = true;
    });
  }

  void _openMonthFromYear(DateTime month) {
    setState(() {
      _mode = _CommuterRideHistoryFilterMode.month;
      _selectedMonth = DateTime(month.year, month.month);
      _selectedDay = null;
      _selectedYear = null;
      _showRecords = false;
    });
  }

  bool get _showsDailyPeriods =>
      _mode == _CommuterRideHistoryFilterMode.date ||
      (_mode == _CommuterRideHistoryFilterMode.month && _selectedMonth != null);

  int _historyInt(Object? value) =>
      value is int ? value : int.tryParse('$value') ?? 0;

  String _riderIdentity(Map<String, dynamic> ride) {
    final nestedRider = ride['rider'] is Map ? ride['rider'] as Map : null;
    final id = _historyInt(
      ride['rider_id'] ?? ride['riderId'] ?? nestedRider?['id'],
    );
    if (id > 0) return 'rider:$id';

    final nested = ride['rider'];
    final nameParts = nested is Map
        ? [
            nested['first_name'] ?? nested['firstName'],
            nested['last_name'] ?? nested['lastName'],
            nested['name'],
          ]
        : const <Object?>[];
    final fallbackName = [
      for (final part in [
        ride['rider_first_name'] ??
            ride['riderFirstName'] ??
            (nameParts.isNotEmpty ? nameParts[0] : null),
        ride['rider_last_name'] ??
            ride['riderLastName'] ??
            (nameParts.length > 1 ? nameParts[1] : null),
      ])
        if (part != null) '$part',
    ].join(' ').trim();
    if (fallbackName.isNotEmpty) return 'name:${fallbackName.toLowerCase()}';
    final nestedName = nested is Map ? nested['name'] : null;
    return nestedName is String && nestedName.trim().isNotEmpty
        ? 'name:${nestedName.trim().toLowerCase()}'
        : 'unknown';
  }

  String _vehicleIdentity(Map<String, dynamic> ride) {
    final direct = ride['vehicle_type'] ?? ride['vehicleType'];
    if (direct is String && direct.trim().isNotEmpty) {
      return direct.trim().toLowerCase();
    }
    final vehicle = ride['vehicle'];
    if (vehicle is Map) {
      final type = vehicle['type'] ?? vehicle['vehicle_type'];
      if (type is String && type.trim().isNotEmpty) {
        return type.trim().toLowerCase();
      }
    }
    return 'unknown';
  }

  List<_CommuterHistoryPeriod> _periods() {
    final groups = <String, _CommuterHistoryPeriod>{};
    for (final ride in _filteredRides) {
      final at = widget.owner._commuterRideFilterTimestamp(ride);
      if (at == null) continue;
      if (_mode == _CommuterRideHistoryFilterMode.year &&
          _selectedYear != null &&
          _selectedYear == DateTime.now().year &&
          at.month > DateTime.now().month) {
        continue;
      }
      final key = switch (_mode) {
        _CommuterRideHistoryFilterMode.date =>
          '${at.year}-${at.month.toString().padLeft(2, '0')}-${at.day.toString().padLeft(2, '0')}',
        _CommuterRideHistoryFilterMode.month =>
          '${at.year}-${at.month.toString().padLeft(2, '0')}-${at.day.toString().padLeft(2, '0')}',
        _CommuterRideHistoryFilterMode.year =>
          '${at.year}-${at.month.toString().padLeft(2, '0')}',
      };
      final existing = groups[key];
      if (existing == null) {
        groups[key] = _CommuterHistoryPeriod(
          at: switch (_mode) {
            _CommuterRideHistoryFilterMode.date => DateTime(
              at.year,
              at.month,
              at.day,
            ),
            _CommuterRideHistoryFilterMode.month => DateTime(
              at.year,
              at.month,
              at.day,
            ),
            _CommuterRideHistoryFilterMode.year => DateTime(at.year, at.month),
          },
          rides: [ride],
        );
      } else {
        existing.rides.add(ride);
      }
    }
    if (_mode == _CommuterRideHistoryFilterMode.date && _selectedDay != null) {
      final day = _selectedDay!;
      final key =
          '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
      groups.putIfAbsent(
        key,
        () => _CommuterHistoryPeriod(
          at: DateTime(day.year, day.month, day.day),
          rides: [],
        ),
      );
    } else if (_showsDailyPeriods) {
      final now = DateTime.now();
      final month = _mode == _CommuterRideHistoryFilterMode.month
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
        groups.putIfAbsent(
          key,
          () => _CommuterHistoryPeriod(at: at, rides: []),
        );
      }
    }
    if (_mode == _CommuterRideHistoryFilterMode.year && _selectedYear != null) {
      final now = DateTime.now();
      final lastMonth = _selectedYear == now.year ? now.month : 12;
      for (var month = 1; month <= lastMonth; month++) {
        final at = DateTime(_selectedYear!, month);
        final key = '${at.year}-${at.month.toString().padLeft(2, '0')}';
        groups.putIfAbsent(
          key,
          () => _CommuterHistoryPeriod(at: at, rides: []),
        );
      }
    }
    final periods = groups.values.toList()
      ..sort((a, b) => b.at.compareTo(a.at));
    return periods;
  }

  int _periodRiderCount(_CommuterHistoryPeriod period) => period.rides
      .map(_riderIdentity)
      .where((id) => id != 'unknown')
      .toSet()
      .length;

  int _periodVehicleTypeCount(_CommuterHistoryPeriod period) => period.rides
      .map(_vehicleIdentity)
      .where((type) => type != 'unknown')
      .toSet()
      .length;

  int _periodTripCount(_CommuterHistoryPeriod period) {
    final ids = <int>{};
    var withoutIds = 0;
    for (final ride in period.rides) {
      final id = _historyInt(ride['id'] ?? ride['ride_id'] ?? ride['rideId']);
      if (id > 0) {
        ids.add(id);
      } else {
        withoutIds++;
      }
    }
    return ids.length + withoutIds;
  }

  double? _periodFareTotal(_CommuterHistoryPeriod period) {
    var total = 0.0;
    var hasFare = false;
    for (final ride in period.rides) {
      final fare = _commuterHistoryFare(
        ride['fare_amount'] ??
            ride['fare'] ??
            ride['total_fare'] ??
            ride['amount'],
      );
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
      final fare = _commuterHistoryFare(
        ride['fare_amount'] ??
            ride['fare'] ??
            ride['total_fare'] ??
            ride['amount'],
      );
      if (fare == null) continue;
      total += fare;
      hasFare = true;
    }
    return hasFare ? total : null;
  }

  Widget _filterChip({
    required Key key,
    Key? overviewKey,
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
          key: overviewKey,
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
    final hasSelection =
        (_mode == _CommuterRideHistoryFilterMode.date &&
            _selectedDay != null) ||
        (_mode == _CommuterRideHistoryFilterMode.month &&
            _selectedMonth != null) ||
        (_mode == _CommuterRideHistoryFilterMode.year && _selectedYear != null);
    final filterBar = Container(
      key: const ValueKey('commuter-ride-history-filter-bar'),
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
                      key: const ValueKey('commuter-filter-date'),
                      overviewKey: const ValueKey(
                        'commuter-overview-filter-date',
                      ),
                      label: dayLabel,
                      active: _mode == _CommuterRideHistoryFilterMode.date,
                      onTap: _pickDay,
                    ),
                  ),
                  Expanded(
                    child: _filterChip(
                      key: const ValueKey('commuter-filter-month'),
                      overviewKey: const ValueKey(
                        'commuter-overview-filter-month',
                      ),
                      label: monthLabel,
                      active: _mode == _CommuterRideHistoryFilterMode.month,
                      onTap: _pickMonth,
                    ),
                  ),
                  Expanded(
                    child: _filterChip(
                      key: const ValueKey('commuter-filter-year'),
                      overviewKey: const ValueKey(
                        'commuter-overview-filter-year',
                      ),
                      label: yearLabel,
                      active: _mode == _CommuterRideHistoryFilterMode.year,
                      onTap: _pickYear,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (hasSelection)
            IconButton(
              key: const ValueKey('commuter-filter-clear'),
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
        child: widget.owner._buildCommuterRideHistoryRecordsPage(
          _filteredRides,
          filterBar,
          onClose: _closeRecords,
        ),
      );
    }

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
    final fare = _fareTotal(scopedRides);
    final earningsLabel = switch (_mode) {
      _CommuterRideHistoryFilterMode.date =>
        _selectedDay != null &&
                _selectedDay!.year == DateTime.now().year &&
                _selectedDay!.month == DateTime.now().month &&
                _selectedDay!.day == DateTime.now().day
            ? "Today's fare"
            : 'Date fare',
      _CommuterRideHistoryFilterMode.month => 'Month fare',
      _CommuterRideHistoryFilterMode.year => 'Year fare',
    };
    final periods = _periods();

    Widget summaryTile({
      required Key key,
      required IconData icon,
      required String label,
      required String value,
      int flex = 1,
      bool prominent = false,
    }) {
      final green = Colors.green.shade700;
      return Expanded(
        flex: flex,
        child: Container(
          key: key,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: prominent
                ? green.withValues(alpha: 0.10)
                : _raisedOf(context),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: prominent
                  ? green.withValues(alpha: 0.48)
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
                    color: prominent ? green : _accentOf(context),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        value,
                        style: TextStyle(
                          color: prominent ? green : _inkOf(context),
                          fontSize: prominent ? 19 : 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: prominent ? green : _mutedOf(context),
                  fontSize: prominent ? 10 : 8,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Ride History'), centerTitle: false),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 18),
          children: [
            filterBar,
            const SizedBox(height: 12),
            Row(
              children: [
                summaryTile(
                  key: const ValueKey('commuter-all-rides-summary'),
                  icon: Icons.alt_route_rounded,
                  label: 'All rides',
                  value: '${scopedRides.length}',
                ),
                const SizedBox(width: 8),
                summaryTile(
                  key: const ValueKey('commuter-completed-summary'),
                  icon: Icons.check_circle_outline_rounded,
                  label: 'Completed',
                  value: '$completed',
                ),
                const SizedBox(width: 8),
                summaryTile(
                  key: const ValueKey('commuter-cancelled-summary'),
                  icon: Icons.cancel_outlined,
                  label: 'Cancelled',
                  value: '$cancelled',
                ),
                const SizedBox(width: 8),
                summaryTile(
                  key: const ValueKey('commuter-fare-summary'),
                  icon: Icons.payments_outlined,
                  label: earningsLabel,
                  value: fare == null ? '—' : _formatCommuterHistoryFare(fare),
                  flex: 2,
                  prominent: true,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              switch (_mode) {
                _CommuterRideHistoryFilterMode.year => 'RIDES BY MONTH',
                _ => 'RIDES BY DATE',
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
                key: const ValueKey('commuter-period-metrics-header'),
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 4),
                child: Row(
                  children: [
                    const SizedBox(width: 44),
                    const Expanded(
                      child: Text(
                        'DATE / MONTH',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 46,
                      child: Text(
                        key: const ValueKey('commuter-period-header-riders'),
                        'Riders',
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
                      width: 46,
                      child: Text(
                        key: const ValueKey('commuter-period-header-rides'),
                        'Rides',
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
                      width: 46,
                      child: Text(
                        key: const ValueKey('commuter-period-header-trips'),
                        'Trips',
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
                      width: 70,
                      child: Text(
                        key: const ValueKey('commuter-period-header-fare'),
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
                        _CommuterRideHistoryFilterMode.year =>
                          'commuter-period-month-${period.at.year}-${period.at.month}',
                        _ =>
                          'commuter-period-date-${period.at.year}-${period.at.month}-${period.at.day}',
                      }),
                      onTap: () => switch (_mode) {
                        _CommuterRideHistoryFilterMode.year =>
                          _openMonthFromYear(period.at),
                        _ => _openDateRecords(period.at),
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
                              width: 32,
                              height: 32,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _accentOf(context)
                                    .withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                _mode == _CommuterRideHistoryFilterMode.year
                                    ? Icons.calendar_month_rounded
                                    : Icons.calendar_today_rounded,
                                size: 20,
                                color: _accentOf(context),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _mode == _CommuterRideHistoryFilterMode.year
                                    ? '${monthNames[period.at.month - 1]} ${period.at.year}'
                                    : '${period.at.day} ${monthNames[period.at.month - 1]}',
                                style: TextStyle(
                                  color: _inkOf(context),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              key: ValueKey(switch (_mode) {
                                _CommuterRideHistoryFilterMode.year =>
                                  'commuter-period-metrics-month-${period.at.year}-${period.at.month}',
                                _ =>
                                  'commuter-period-metrics-date-${period.at.year}-${period.at.month}-${period.at.day}',
                              }),
                              width: 232,
                              child: Row(
                                children: [
                                  for (final metric in [
                                    (
                                      key:
                                          'commuter-period-value-riders-${period.at.year}-${period.at.month}-${period.at.day}',
                                      value: _periodRiderCount(period),
                                      gapAfter: true,
                                    ),
                                    (
                                      key:
                                          'commuter-period-value-rides-${period.at.year}-${period.at.month}-${period.at.day}',
                                      value: _periodVehicleTypeCount(period),
                                      gapAfter: true,
                                    ),
                                    (
                                      key:
                                          'commuter-period-value-trips-${period.at.year}-${period.at.month}-${period.at.day}',
                                      value: _periodTripCount(period),
                                      gapAfter: false,
                                    ),
                                  ]) ...[
                                    SizedBox(
                                      width: 46,
                                      child: Text(
                                        key: ValueKey(metric.key),
                                        '${metric.value}',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: _inkOf(context),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                    if (metric.gapAfter)
                                      const SizedBox(width: 8),
                                  ],
                                  const SizedBox(width: 8),
                                  SizedBox(
                                    width: 70,
                                    child: Text(
                                      key: ValueKey(
                                        'commuter-period-value-fare-${period.at.year}-${period.at.month}-${period.at.day}',
                                      ),
                                      _periodFareTotal(period) == null
                                          ? '—'
                                          : _formatCommuterHistoryFare(
                                              _periodFareTotal(period)!,
                                            ),
                                      textAlign: TextAlign.right,
                                      style: TextStyle(
                                        color: _periodFareTotal(period) == null
                                            ? _inkOf(context)
                                            : Colors.green.shade700,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(
                              width: 32,
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Icon(Icons.chevron_right_rounded),
                              ),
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
}

class _CommuterMonthChoice {
  const _CommuterMonthChoice(this.year, this.month);

  final int year;
  final int month;
}

extension _CommuterRideHistoryView on _RoleHomeState {
  Widget buildCommuterRideHistoryPage(List<Map<String, dynamic>> rides) {
    return _CommuterRideHistoryHost(owner: this, rides: rides);
  }

  Widget _buildCommuterRideHistoryRecordsPage(
    List<Map<String, dynamic>> rides,
    Widget filterBar, {
    VoidCallback? onClose,
  }) {
    return Scaffold(
      appBar: AppBar(
        leading: onClose == null
            ? null
            : IconButton(
                key: const ValueKey('commuter-ride-history-back'),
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
                final canRate = status == 'Completed' && ride['rated'] != true;
                final riderName = _commuterRideRiderName(ride);
                final vehicleTypeValue = ride['vehicle_type'];
                final vehicle = ride['vehicle'];
                final vehicleType =
                    vehicleTypeValue is String &&
                        vehicleTypeValue.trim().isNotEmpty
                    ? vehicleTypeValue.trim()
                    : vehicle is Map<String, dynamic> &&
                          vehicle['type'] is String &&
                          (vehicle['type'] as String).trim().isNotEmpty
                    ? (vehicle['type'] as String).trim()
                    : null;
                final timestamp = _commuterRideTimestamp(ride);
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
                final fareAmount = _commuterHistoryFare(
                  ride['fare_amount'] ??
                      ride['fare'] ??
                      ride['total_fare'] ??
                      ride['amount'],
                );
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
                              'commuter-rider-name-${_intValue(ride['id'])}',
                            ),
                            borderRadius: BorderRadius.circular(6),
                            onTap: () =>
                                unawaited(_showCommuterRiderProfile(ride)),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Text(
                                riderName,
                                style: TextStyle(
                                  color: _inkOf(context),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  vehicleType?.trim().isNotEmpty == true
                                      ? vehicleType!.trim()
                                      : 'Vehicle',
                                  style: TextStyle(
                                    color: _mutedOf(context),
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              if (fareAmount != null)
                                Container(
                                  key: ValueKey(
                                    'commuter-ride-fare-${_intValue(ride['id'])}',
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withValues(alpha: 0.10),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: Colors.green.withValues(
                                        alpha: 0.24,
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.payments_outlined,
                                        size: 14,
                                        color: Colors.green.shade700,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '₱${fareAmount.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          color: Colors.green.shade700,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              key: ValueKey(
                                'commuter-ride-route-${_intValue(ride['id'])}',
                              ),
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
                                      Icons.alt_route_rounded,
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
                                  'Ride details and rating',
                                  style: TextStyle(
                                    color: _mutedOf(context),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (canRate)
                                TextButton.icon(
                                  onPressed: _busy
                                      ? null
                                      : () => unawaited(_rateRide(ride)),
                                  icon: const Icon(
                                    Icons.star_outline,
                                    size: 18,
                                  ),
                                  label: const Text('Rate'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: Colors.amber.shade700,
                                    visualDensity: VisualDensity.compact,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    textStyle: const TextStyle(fontSize: 11),
                                  ),
                                ),
                              TextButton(
                                onPressed: () =>
                                    unawaited(_showCommuterRideDetails(ride)),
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

  Future<_CommuterRideRoutePreview> _loadCommuterRideRoute(
    Map<String, dynamic> ride,
  ) async {
    final rideId = _intValue(ride['id']);
    if (rideId < 1) {
      throw StateError('This ride has no valid ride ID.');
    }

    final details = await widget.api.rideDetails(rideId);
    final pickup = _coordinatePoint(
      details['pickup_latitude'],
      details['pickup_longitude'],
    );
    final destination = _coordinatePoint(
      details['destination_latitude'],
      details['destination_longitude'],
    );
    if (pickup == null || destination == null) {
      throw StateError('Pickup and destination coordinates are unavailable.');
    }

    final navigationRoute = await widget.api.navigationRoute(
      fromLatitude: pickup.latitude,
      fromLongitude: pickup.longitude,
      toLatitude: destination.latitude,
      toLongitude: destination.longitude,
    );

    return _CommuterRideRoutePreview(
      pickup: pickup,
      destination: destination,
      route: [
        for (final point in navigationRoute.points) LatLng(point[0], point[1]),
      ],
      pickupLabel:
          _commuterRideFirstText([
            details['pickup_label'],
            ride['pickup_label'],
            ride['pickup'],
          ]) ??
          'Pickup',
      destinationLabel:
          _commuterRideFirstText([
            details['destination_label'],
            ride['destination_label'],
            ride['destination'],
          ]) ??
          'Destination',
      meters: navigationRoute.meters,
      seconds: navigationRoute.seconds,
    );
  }

  Future<void> _showCommuterRideRouteSheet(Map<String, dynamic> ride) async {
    final routeFuture = _loadCommuterRideRoute(ride);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: _surfaceOf(context),
      shape: _kModalSheetShape,
      builder: (sheetContext) => FractionallySizedBox(
        heightFactor: 0.96,
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 9),
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _mutedOf(sheetContext).withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Trip route',
                        style: TextStyle(
                          color: _inkOf(sheetContext),
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close trip route',
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: FutureBuilder<_CommuterRideRoutePreview>(
                  key: ValueKey(
                    'commuter-trip-route-sheet-${_intValue(ride['id'])}',
                  ),
                  future: routeFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'Could not load this trip route.\n${snapshot.error}',
                            key: const ValueKey('commuter-trip-route-error'),
                            textAlign: TextAlign.center,
                            style: TextStyle(color: _mutedOf(context)),
                          ),
                        ),
                      );
                    }

                    final trip = snapshot.data;
                    if (trip == null) {
                      return const Center(
                        child: Text('Trip route details are unavailable.'),
                      );
                    }
                    final height = (MediaQuery.sizeOf(context).height * 0.52)
                        .clamp(300.0, 520.0)
                        .toDouble();
                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      child: KeyedSubtree(
                        key: const ValueKey('commuter-trip-route-map'),
                        child: CommuterRoutePreviewCard(
                          pickup: trip.pickup,
                          destination: trip.destination,
                          route: trip.route,
                          loading: false,
                          destinationMovable: false,
                          onDestinationMoved: (_) {},
                          onDestinationMoveEnd: () {},
                          pickupMovable: false,
                          onPickupMoved: (_) {},
                          onPickupMoveEnd: () {},
                          onMapControllerReady: (_) {},
                          pickupLabel: trip.pickupLabel,
                          destinationLabel: trip.destinationLabel,
                          routeMeters: trip.meters,
                          etaText: trip.seconds > 0
                              ? '${(trip.seconds / 60).ceil()} min'
                              : null,
                          interactive: true,
                          mapHeight: height,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _commuterRideRiderName(Map<String, dynamic> ride) {
    final first = _commuterRideText(ride['rider_first_name']);
    final last = _commuterRideText(ride['rider_last_name']);
    final name = [
      first?.trim(),
      last?.trim(),
    ].whereType<String>().where((part) => part.isNotEmpty).join(' ');
    return name.isEmpty ? 'Rider' : name;
  }

  String _commuterRideRiderNameWithFallback(
    Map<String, dynamic>? details,
    Map<String, dynamic> ride,
  ) {
    if (details != null) {
      final detailName = _commuterRideRiderName(details);
      if (detailName != 'Rider') return detailName;
    }
    return _commuterRideRiderName(ride);
  }

  String _commuterRideStatus(Map<String, dynamic> ride) {
    final status = _commuterRideText(ride['status']).toLowerCase();
    return switch (status) {
      'completed' || 'complete' => 'Completed',
      'cancelled' || 'canceled' => 'Cancelled',
      'rejected' => 'Rejected',
      'accepted' => 'Accepted',
      'arriving' => 'Arriving',
      'in progress' || 'in-progress' || 'started' => 'In Progress',
      'picking up' || 'pickup' || 'picking_up' => 'Picking up',
      _ =>
        _commuterRideText(ride['status']).isEmpty
            ? 'Unknown'
            : _commuterRideText(ride['status']),
    };
  }

  String _commuterRideStatusWithFallback(
    Map<String, dynamic>? details,
    Map<String, dynamic> ride,
  ) {
    if (details != null && _commuterRideText(details['status']).isNotEmpty) {
      return _commuterRideStatus(details);
    }
    return _commuterRideStatus(ride);
  }

  String _commuterRideText(Object? value) =>
      value is String ? value.trim() : '';

  String? _commuterRideFirstText(List<Object?> values) {
    for (final value in values) {
      final text = _commuterRideText(value);
      if (text.isNotEmpty) return text;
    }
    return null;
  }

  DateTime? _commuterRideFilterTimestamp(Map<String, dynamic> ride) {
    final status = _commuterRideStatus(ride).toLowerCase();
    final keys = switch (status) {
      'completed' => const [
        'completed_at',
        'finished_at',
        'ended_at',
        'updated_at',
        'created_at',
        'requested_at',
      ],
      'cancelled' || 'canceled' || 'rejected' => const [
        'cancelled_at',
        'canceled_at',
        'rejected_at',
        'updated_at',
        'created_at',
        'requested_at',
      ],
      'accepted' || 'arriving' => const [
        'accepted_at',
        'accepted_time',
        'started_at',
        'start_time',
        'updated_at',
        'created_at',
        'requested_at',
      ],
      'in progress' || 'started' || 'picking up' => const [
        'started_at',
        'start_time',
        'accepted_at',
        'accepted_time',
        'updated_at',
        'created_at',
        'requested_at',
      ],
      _ => const [
        'updated_at',
        'accepted_at',
        'started_at',
        'start_time',
        'created_at',
        'requested_at',
      ],
    };
    for (final key in keys) {
      final at = _parseUtcTimestamp(ride[key])?.toLocal();
      if (at != null) return at;
    }
    return null;
  }

  String _commuterRideTimestamp(Map<String, dynamic> ride) {
    final status = _commuterRideStatus(ride).toLowerCase();
    final keys = switch (status) {
      'completed' => const [
        'completed_at',
        'finished_at',
        'ended_at',
        'updated_at',
        'created_at',
        'requested_at',
      ],
      'cancelled' || 'canceled' || 'rejected' => const [
        'cancelled_at',
        'canceled_at',
        'rejected_at',
        'updated_at',
        'created_at',
        'requested_at',
      ],
      'accepted' || 'arriving' => const [
        'accepted_at',
        'accepted_time',
        'started_at',
        'start_time',
        'updated_at',
        'created_at',
        'requested_at',
      ],
      'in progress' || 'started' || 'picking up' => const [
        'started_at',
        'start_time',
        'accepted_at',
        'accepted_time',
        'updated_at',
        'created_at',
        'requested_at',
      ],
      _ => const [
        'updated_at',
        'accepted_at',
        'started_at',
        'start_time',
        'created_at',
        'requested_at',
      ],
    };
    DateTime? at;
    for (final key in keys) {
      at = _parseUtcTimestamp(ride[key])?.toLocal();
      if (at != null) break;
    }
    if (at == null) return 'Time unavailable';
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
    final hour = at.hour == 0
        ? 12
        : at.hour > 12
        ? at.hour - 12
        : at.hour;
    final period = at.hour >= 12 ? 'PM' : 'AM';
    final minute = at.minute.toString().padLeft(2, '0');
    return '${at.day} ${months[at.month - 1]} · $hour:$minute $period';
  }

  Color _commuterRideStatusColor(BuildContext context, String status) {
    if (status == 'Completed') return _kStateVehicle;
    if (status == 'Cancelled' || status == 'Rejected') {
      return _kStateAlert;
    }
    if (status == 'Accepted' ||
        status == 'Arriving' ||
        status == 'In Progress') {
      return _kStateWaiting;
    }
    return _mutedOf(context);
  }

  Future<void> _showCommuterRiderProfile(Map<String, dynamic> ride) async {
    final rideId = _intValue(ride['id']);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: _surfaceOf(context),
      builder: (sheetContext) => DraggableScrollableSheet(
        key: const ValueKey('commuter-rider-profile-sheet'),
        expand: false,
        initialChildSize: 0.48,
        minChildSize: 0.35,
        maxChildSize: 0.78,
        builder: (context, scrollController) =>
            FutureBuilder<_CommuterRiderProfileLookup>(
              future: _loadCommuterRiderProfile(rideId, ride),
              builder: (context, snapshot) {
                final lookup = snapshot.data;
                final identity = lookup?.identity ?? ride;
                final profile = lookup?.profile ?? const {};
                final name = _commuterRiderProfileName(profile, identity, ride);
                final vehicle = _commuterRiderProfileVehicle(
                  profile,
                  identity,
                  ride,
                );
                final photo = _commuterRiderProfilePhoto(
                  profile,
                  identity,
                  ride,
                );
                final rating = _commuterRiderProfileDouble(profile, const [
                  'rating_average',
                  'average_rating',
                ]);
                final ratingCount = _commuterRiderProfileInt(profile, const [
                  'rating_count',
                  'ratings_count',
                ]);
                final totalTrips = _commuterRiderProfileInt(profile, const [
                  'total_rides',
                  'total_trips',
                  'trips',
                ]);
                final location = _commuterRiderProfileText(profile, const [
                  'city',
                  'location',
                ]);
                final phone = _commuterRiderProfileText(profile, const [
                  'phone',
                  'phone_number',
                  'mobile',
                  'mobile_number',
                ]);
                final loading =
                    snapshot.connectionState == ConnectionState.waiting;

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
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 38,
                            backgroundColor: _raisedOf(context),
                            foregroundColor: _accentOf(context),
                            foregroundImage: photo == null
                                ? null
                                : NetworkImage(photo),
                            onForegroundImageError: photo == null
                                ? null
                                : (_, _) {},
                            child: const Icon(Icons.person_rounded, size: 40),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: _inkOf(context),
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _accentOf(context)
                                        .withValues(alpha: 0.11),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    vehicle,
                                    style: TextStyle(
                                      color: _accentOf(context),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (loading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        ),
                      if (snapshot.hasError || lookup?.error != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          key: const ValueKey('commuter-rider-profile-error'),
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _kStateAlert.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _kStateAlert.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Text(
                            lookup?.error ?? 'Couldn’t load the Rider profile. Showing saved ride history.',
                            style: TextStyle(
                              color: _kStateAlert,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                      if (rating != null || ratingCount != null) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: Color(0xFFD99A24),
                              size: 23,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              rating == null
                                  ? 'Rating unavailable'
                                  : rating.toStringAsFixed(2),
                              style: TextStyle(
                                color: _inkOf(context),
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            if (ratingCount != null) ...[
                              const SizedBox(width: 6),
                              Text(
                                '($ratingCount ${ratingCount == 1 ? 'rating' : 'ratings'})',
                                style: TextStyle(
                                  color: _mutedOf(context),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                        Divider(height: 25, color: _hairlineOf(context)),
                      ],
                      if (location != null)
                        _commuterRiderProfileRow(
                          context,
                          Icons.location_on_outlined,
                          'Location',
                          location,
                        ),
                      if (phone != null)
                        _commuterRiderProfileRow(
                          context,
                          Icons.phone_outlined,
                          'Phone',
                          phone,
                        ),
                      if (totalTrips != null)
                        _commuterRiderProfileRow(
                          context,
                          Icons.directions_car_filled_outlined,
                          'Total trips',
                          '$totalTrips',
                        ),
                    ],
                  ),
                );
              },
            ),
      ),
    );
  }

  Future<_CommuterRiderProfileLookup> _loadCommuterRiderProfile(
    int rideId,
    Map<String, dynamic> ride,
  ) async {
    if (rideId <= 0) {
      return _CommuterRiderProfileLookup(
        identity: ride,
        profile: const {},
        loading: false,
        error: 'Rider profile unavailable: this ride has no valid ride ID.',
      );
    }

    Map<String, dynamic> identity;
    try {
      identity = await widget.api.rideDetails(rideId);
    } on Object {
      return _CommuterRiderProfileLookup(
        identity: ride,
        profile: const {},
        loading: false,
        error: 'Couldn’t load ride details, so the Rider profile could not be found. Showing saved ride history.',
      );
    }

    final riderId = _intValue(identity['rider_id'] ?? identity['riderId']);
    if (riderId <= 0) {
      return _CommuterRiderProfileLookup(
        identity: identity,
        profile: const {},
        loading: false,
        error: 'Ride details did not include a Rider ID. Showing saved ride history.',
      );
    }

    try {
      final profile = await widget.api.riderDetails(riderId);
      return _CommuterRiderProfileLookup(
        identity: identity,
        profile: profile,
        loading: false,
      );
    } on Object {
      return _CommuterRiderProfileLookup(
        identity: identity,
        profile: const {},
        loading: false,
        error: 'Couldn’t load the Rider profile. Showing saved ride history.',
      );
    }
  }

  String _commuterRiderProfileName(
    Map<String, dynamic> profile,
    Map<String, dynamic> identity,
    Map<String, dynamic> ride,
  ) {
    final profileName = _commuterRideFirstText([
      profile['name'],
      profile['full_name'],
    ]);
    if (profileName != null) return profileName;

    final profileFirst = _commuterRideText(profile['first_name']);
    final profileLast = _commuterRideText(profile['last_name']);
    final profileParts = [
      profileFirst,
      profileLast,
    ].where((part) => part.isNotEmpty).join(' ');
    if (profileParts.isNotEmpty) return profileParts;

    final identityName = _commuterRideRiderNameWithFallback(identity, ride);
    if (identityName != 'Rider') return identityName;
    return _commuterRideRiderName(ride);
  }

  String _commuterRiderProfileVehicle(
    Map<String, dynamic> profile,
    Map<String, dynamic> identity,
    Map<String, dynamic> ride,
  ) {
    final profileVehicle = profile['vehicle'];
    if (profileVehicle is Map) {
      final type = profileVehicle['type'];
      if (type is String && type.trim().isNotEmpty) return type.trim();
    }
    final profileType = _commuterRideText(profile['vehicle_type']);
    if (profileType.isNotEmpty) return profileType;

    final identityLabel = _commuterRideVehicleLabel(identity);
    if (identityLabel != 'Vehicle unavailable') return identityLabel;
    final rideLabel = _commuterRideVehicleLabel(ride);
    return rideLabel == 'Vehicle unavailable' ? 'Vehicle' : rideLabel;
  }

  String? _commuterRiderProfilePhoto(
    Map<String, dynamic> profile,
    Map<String, dynamic> identity,
    Map<String, dynamic> ride,
  ) {
    for (final source in [profile, identity, ride]) {
      final path = _commuterRideFirstText([
        source['photo_path'],
        source['rider_photo_path'],
        source['avatar'],
      ]);
      if (path != null) {
        final uri = Uri.tryParse(path);
        if (path.startsWith('//') ||
            (uri != null &&
                uri.hasScheme &&
                (uri.scheme == 'http' || uri.scheme == 'https'))) {
          return path;
        }
        final baseUrl = widget.api.baseUrl.replaceFirst(RegExp(r'/+$'), '');
        final relativePath = path.replaceFirst(RegExp(r'^/+'), '');
        return '$baseUrl/$relativePath';
      }
    }
    return null;
  }

  String? _commuterRiderProfileText(
    Map<String, dynamic> profile,
    List<String> keys,
  ) {
    for (final key in keys) {
      final text = _commuterRideText(profile[key]);
      if (text.isNotEmpty) return text;
    }
    return null;
  }

  double? _commuterRiderProfileDouble(
    Map<String, dynamic> profile,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = profile[key];
      if (value is num && value.isFinite) return value.toDouble();
      if (value is String) {
        final parsed = double.tryParse(value.trim());
        if (parsed != null && parsed.isFinite) return parsed;
      }
    }
    return null;
  }

  int? _commuterRiderProfileInt(
    Map<String, dynamic> profile,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = profile[key];
      if (value is num && value.isFinite) return value.toInt();
      if (value is String) {
        final parsed = int.tryParse(value.trim());
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  Widget _commuterRiderProfileRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: _mutedOf(context)),
          const SizedBox(width: 9),
          SizedBox(
            width: 72,
            child: Text(
              label,
              style: TextStyle(
                color: _mutedOf(context),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: _inkOf(context),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showCommuterRideDetails(Map<String, dynamic> ride) async {
    final rideId = _intValue(ride['id']);
    final detailsFuture = rideId == 0
        ? Future<Map<String, dynamic>>.value(const {})
        : widget.api.rideDetails(rideId);
    Map<String, dynamic>? detailsOverride;
    var reviewWasUpdated = false;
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
        builder: (context, scrollController) => StatefulBuilder(
          builder: (sheetContext, setSheetState) =>
              FutureBuilder<Map<String, dynamic>>(
                future: detailsFuture,
                builder: (context, snapshot) {
                  final details = detailsOverride ?? snapshot.data;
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
                          if (snapshot.hasError)
                            Container(
                              key: const ValueKey(
                                'commuter-ride-details-error',
                              ),
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: _kStateAlert.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: _kStateAlert.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Text(
                                'Couldn’t load ride details. Showing saved ride history.',
                                style: TextStyle(
                                  color: _kStateAlert,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          _commuterRideDetailRow(
                            context,
                            'Status',
                            _commuterRideStatusWithFallback(details, ride),
                          ),
                          _commuterRideDetailRow(
                            context,
                            'Rider',
                            _commuterRideRiderNameWithFallback(details, ride),
                          ),
                          _commuterRideDetailRow(
                            context,
                            'Vehicle',
                            _commuterRideVehicleLabelWithFallback(
                              details,
                              ride,
                            ),
                          ),
                          _commuterRideDetailRow(
                            context,
                            'Pickup',
                            _commuterRideFirstText([
                                  details?['pickup_label'],
                                  ride['pickup_label'],
                                  details?['pickup'],
                                  ride['pickup'],
                                ]) ??
                                'Pickup unavailable',
                          ),
                          _commuterRideDetailRow(
                            context,
                            'Destination',
                            _commuterRideFirstText([
                                  details?['destination_label'],
                                  ride['destination_label'],
                                  details?['destination'],
                                  ride['destination'],
                                ]) ??
                                'Destination unavailable',
                          ),
                          _commuterRideReviewPanel(
                            context: context,
                            fare: _commuterRideFare(details, ride),
                            comment: _commuterRideComment(details, ride),
                            canEdit:
                                _commuterRideStatusWithFallback(
                                  details,
                                  ride,
                                ) ==
                                'Completed',
                            onEdit: () async {
                              final updated = await _editCommuterRideReview(
                                ride: ride,
                                details: details,
                              );
                              if (updated == null || !sheetContext.mounted) {
                                return;
                              }
                              setSheetState(() {
                                detailsOverride = {...?details, ...updated};
                              });
                              ride.addAll(updated);
                              reviewWasUpdated = true;
                            },
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
        ),
      ),
    );
    if (reviewWasUpdated && mounted) await _refresh(silent: true);
  }

  Widget _commuterRideReviewPanel({
    required BuildContext context,
    required String? fare,
    required String? comment,
    required bool canEdit,
    required VoidCallback onEdit,
  }) {
    final green = Colors.green.shade700;
    return Container(
      key: const ValueKey('commuter-ride-review-panel'),
      margin: const EdgeInsets.only(top: 2, bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: green.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: green.withValues(alpha: 0.30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.payments_outlined, size: 18, color: green),
              const SizedBox(width: 7),
              Text(
                'Fare',
                style: TextStyle(
                  color: _mutedOf(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                fare ?? 'Not set',
                key: const ValueKey('commuter-ride-detail-fare'),
                style: TextStyle(
                  color: green,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (canEdit)
                IconButton(
                  key: const ValueKey('commuter-ride-review-edit'),
                  tooltip: 'Edit fare and comment',
                  onPressed: onEdit,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(Icons.edit_outlined, size: 18, color: green),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Comment',
            style: TextStyle(
              color: _mutedOf(context),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            comment == null || comment.isEmpty ? 'No comment yet' : comment,
            key: const ValueKey('commuter-ride-detail-comment'),
            style: TextStyle(
              color: comment == null || comment.isEmpty
                  ? _mutedOf(context)
                  : _inkOf(context),
              fontSize: 13,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  Future<Map<String, dynamic>?> _editCommuterRideReview({
    required Map<String, dynamic> ride,
    required Map<String, dynamic>? details,
  }) async {
    final fare =
        _commuterHistoryFare(
          details?['fare_amount'] ??
              ride['fare_amount'] ??
              ride['fare'] ??
              ride['total_fare'] ??
              ride['amount'],
        ) ??
        0;
    final comment = _commuterRideComment(details, ride) ?? '';
    final rating = _intValue(details?['rider_rating'] ?? ride['rider_rating']);
    return showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _CommuterRideReviewEditDialog(
        initialFare: fare,
        initialComment: comment,
        initialRating: rating,
        onSave: (fareAmount, comment, rating) =>
            widget.api.updateRideFareAndComment(
              rideId: _intValue(ride['id']),
              fareAmount: fareAmount,
              comment: comment,
              rating: rating,
            ),
      ),
    );
  }

  Widget _commuterRideDetailRow(
    BuildContext context,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 92,
            child: Text(
              label,
              style: TextStyle(
                color: _mutedOf(context),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: _inkOf(context), fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  String _commuterRideVehicleLabel(Map<String, dynamic> ride) {
    final direct = _commuterRideText(ride['vehicle_type']);
    if (direct.isNotEmpty) return direct;
    final vehicle = ride['vehicle'];
    if (vehicle is Map) {
      final type = vehicle['type'];
      if (type is String && type.trim().isNotEmpty) return type.trim();
    }
    return 'Vehicle unavailable';
  }

  String _commuterRideVehicleLabelWithFallback(
    Map<String, dynamic>? details,
    Map<String, dynamic> ride,
  ) {
    if (details != null) {
      final detailLabel = _commuterRideVehicleLabel(details);
      if (detailLabel != 'Vehicle unavailable') return detailLabel;
    }
    final rideLabel = _commuterRideVehicleLabel(ride);
    return rideLabel == 'Vehicle unavailable'
        ? 'Vehicle unavailable'
        : rideLabel;
  }

  String? _commuterRideFare(
    Map<String, dynamic>? details,
    Map<String, dynamic> ride,
  ) {
    for (final source in [if (details != null) details, ride]) {
      for (final key in const ['fare', 'fare_amount', 'total_fare', 'amount']) {
        final value = source[key];
        if (value is num && value.isFinite) {
          return '₱${value.toStringAsFixed(2)}';
        }
        if (value is String) {
          final parsed = num.tryParse(value.trim());
          if (parsed != null && parsed.isFinite) {
            return '₱${parsed.toStringAsFixed(2)}';
          }
        }
      }
    }
    return null;
  }

  String? _commuterRideComment(
    Map<String, dynamic>? details,
    Map<String, dynamic> ride,
  ) {
    for (final source in [if (details != null) details, ride]) {
      final value = source['rating_comment'] ?? source['comment'];
      if (value is String && value.trim().isNotEmpty) return value.trim();
    }
    return null;
  }

  Future<void> _rateRide(Map<String, dynamic> ride) async {
    var rating = 0;
    final comment = TextEditingController();
    final riderName = ride['rider_first_name'] as String? ?? 'the Rider';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Rate your ride with $riderName'),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    for (var star = 1; star <= 5; star++)
                      IconButton(
                        tooltip: '$star star${star == 1 ? '' : 's'}',
                        onPressed: () => setDialogState(() => rating = star),
                        color: Colors.amber,
                        icon: Icon(
                          star <= rating ? Icons.star : Icons.star_border,
                        ),
                      ),
                  ],
                ),
                TextField(
                  controller: comment,
                  maxLength: 280,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Comment (optional)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: rating == 0
                  ? null
                  : () => Navigator.pop(dialogContext, true),
              child: const Text('Submit rating'),
            ),
          ],
        ),
      ),
    );
    final text = comment.text.trim();
    comment.dispose();
    if (confirmed != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    await _perform(() async {
      await widget.api.rateRide(
        rideId: _intValue(ride['id']),
        rating: rating,
        comment: text,
      );
      await _refresh(silent: true);
      messenger.showSnackBar(
        SnackBar(content: Text('Thanks for rating $riderName.')),
      );
    });
  }
}

class _CommuterRideReviewEditDialog extends StatefulWidget {
  const _CommuterRideReviewEditDialog({
    required this.initialFare,
    required this.initialComment,
    required this.initialRating,
    required this.onSave,
  });

  final double initialFare;
  final String initialComment;
  final int initialRating;
  final Future<void> Function(double fareAmount, String comment, int? rating)
  onSave;

  @override
  State<_CommuterRideReviewEditDialog> createState() =>
      _CommuterRideReviewEditDialogState();
}

class _CommuterRideReviewEditDialogState
    extends State<_CommuterRideReviewEditDialog> {
  late final TextEditingController _fareText;
  late final TextEditingController _commentText;
  late int _selectedRating;
  String? _error;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    _fareText = TextEditingController(
      text: widget.initialFare > 0 ? widget.initialFare.toStringAsFixed(2) : '',
    );
    _commentText = TextEditingController(text: widget.initialComment);
    _selectedRating = widget.initialRating;
  }

  @override
  void dispose() {
    _fareText.dispose();
    _commentText.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final fare = double.tryParse(_fareText.text.trim());
    final comment = _commentText.text.trim();
    if (fare == null || !fare.isFinite || fare <= 0 || fare > 99999999.99) {
      setState(() => _error = 'Enter a fare greater than ₱0.00.');
      return;
    }
    if (comment.isNotEmpty && _selectedRating < 1) {
      setState(() => _error = 'Choose a rating before adding a comment.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(
        fare,
        comment,
        _selectedRating > 0 ? _selectedRating : null,
      );
      if (!mounted) return;
      Navigator.pop(context, {
        'fare_amount': fare,
        'rating_comment': comment.isEmpty ? null : comment,
        if (_selectedRating > 0) 'rider_rating': _selectedRating,
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      key: const ValueKey('commuter-ride-review-edit-dialog'),
      title: const Text('Edit ride fare and comment'),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                key: const ValueKey('commuter-ride-edit-fare'),
                controller: _fareText,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Fare',
                  prefixText: '₱ ',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('commuter-ride-edit-comment'),
                controller: _commentText,
                maxLength: 280,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Comment (optional)',
                  alignLabelWithHint: true,
                ),
              ),
              if (widget.initialRating < 1)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Rating required to add a comment'),
                    Row(
                      children: [
                        for (var star = 1; star <= 5; star++)
                          IconButton(
                            key: ValueKey('commuter-ride-edit-star-$star'),
                            tooltip: '$star star${star == 1 ? '' : 's'}',
                            onPressed: () =>
                                setState(() => _selectedRating = star),
                            color: Colors.amber,
                            icon: Icon(
                              star <= _selectedRating
                                  ? Icons.star
                                  : Icons.star_border,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_error!, style: TextStyle(color: _kStateAlert)),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          key: const ValueKey('commuter-ride-review-save'),
          onPressed: _saving ? null : _save,
          icon: const Icon(Icons.save_outlined),
          label: const Text('Save'),
        ),
      ],
    );
  }
}
