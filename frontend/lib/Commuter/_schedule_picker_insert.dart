enum _CommuterScheduleWheel { date, time }

class CommuterSchedulePickerSheet extends StatefulWidget {
  const CommuterSchedulePickerSheet({
    required this.initialPickup,
    required this.onConfirm,
    this.isEditing = false,
    super.key,
  });

  final DateTime initialPickup;
  final ValueChanged<DateTime> onConfirm;
  final bool isEditing;

  @override
  State<CommuterSchedulePickerSheet> createState() =>
      _CommuterSchedulePickerSheetState();
}

class _CommuterSchedulePickerSheetState
    extends State<CommuterSchedulePickerSheet> {
  late DateTime _now;
  late DateTime _selected;
  _CommuterScheduleWheel _wheel = _CommuterScheduleWheel.date;
  int _pickerEpoch = 0;
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    final initial = _alignScheduledPickup(widget.initialPickup.toLocal());
    final initialUtc = initial.toUtc();
    final nowUtc = _now.toUtc();
    final isValidInitial =
        !initialUtc.isBefore(nowUtc.add(const Duration(minutes: 2))) &&
        !initialUtc.isAfter(nowUtc.add(const Duration(days: 30)));
    _selected = isValidInitial ? initial : _roundedScheduledPickup(_now);
    _clock = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  DateTime get _earliestPickup =>
      _alignScheduledPickup(_now.add(const Duration(minutes: 2)));

  DateTime get _latestPickup {
    final latest = _now.add(const Duration(days: 30));
    return DateTime(
      latest.year,
      latest.month,
      latest.day,
      latest.hour,
      latest.minute - (latest.minute % _kScheduleMinuteInterval),
    );
  }

  DateTime get _minimumDate => _scheduleDateOnly(_now);

  DateTime get _maximumDate => _scheduleDateOnly(_latestPickup);

  bool _isValidPickup(DateTime localPickup) {
    final pickupUtc = localPickup.toUtc();
    final nowUtc = _now.toUtc();
    return !pickupUtc.isBefore(nowUtc.add(const Duration(minutes: 2))) &&
        !pickupUtc.isAfter(nowUtc.add(const Duration(days: 30)));
  }

  DateTime _combine(DateTime date, DateTime time) => DateTime(
    date.year,
    date.month,
    date.day,
    time.hour,
    time.minute,
  );

  void _shiftDate(int days) {
    final next = _combine(_scheduleDateOnly(_selected).add(Duration(days: days)), _selected);
    if (next.isBefore(_minimumDate) || _scheduleDateOnly(next).isAfter(_maximumDate)) {
      return;
    }
    setState(() {
      _selected = next;
      _pickerEpoch++;
    });
  }

  void _onDateChanged(DateTime date) {
    setState(() => _selected = _combine(date, _selected));
  }

  void _onTimeChanged(DateTime time) {
    setState(() => _selected = _combine(_selected, time));
  }

  void _showInfo(String title, String body) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Color _pillFill(bool selected) {
    if (selected) {
      return Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFFE8E8E8)
          : const Color(0xFF2B2B2B);
    }
    return Theme.of(context).brightness == Brightness.dark
        ? _raisedOf(context)
        : const Color(0xFFF3F3F3);
  }

  Color _pillInk(bool selected) {
    if (selected) {
      return Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF1A1A1A)
          : Colors.white;
    }
    return _inkOf(context);
  }

  Widget _modePill({
    required Key key,
    required bool selected,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    VoidCallback? onIncrease,
    VoidCallback? onDecrease,
  }) {
    return Semantics(
      button: true,
      selected: selected,
      onTap: onTap,
      onIncrease: onIncrease,
      onDecrease: onDecrease,
      label: label,
      child: Material(
        color: _pillFill(selected),
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          key: key,
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: _pillInk(selected)),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _pillInk(selected),
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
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

  Widget _infoRow({
    required Key key,
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    final muted = _mutedOf(context);
    return Material(
      color: Theme.of(context).brightness == Brightness.dark
          ? _raisedOf(context)
          : const Color(0xFFF5F5F5),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        key: key,
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Icon(icon, size: 20, color: muted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: _inkOf(context),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  color: muted,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right_rounded, color: muted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWheel(double height) {
    final overlay = const Color(0xFFF0F0F0);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: dark ? _raisedOf(context) : overlay,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          CupertinoTheme(
            data: CupertinoThemeData(
              brightness: Theme.of(context).brightness,
              textTheme: CupertinoTextThemeData(
                dateTimePickerTextStyle: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: _inkOf(context),
                ),
              ),
            ),
            child: CupertinoDatePicker(
              key: ValueKey(
                _wheel == _CommuterScheduleWheel.date
                    ? 'commuter-schedule-date-picker-$_pickerEpoch'
                    : 'commuter-schedule-time-picker-$_pickerEpoch',
              ),
              mode: _wheel == _CommuterScheduleWheel.date
                  ? CupertinoDatePickerMode.date
                  : CupertinoDatePickerMode.time,
              showDayOfWeek: _wheel == _CommuterScheduleWheel.date,
              use24hFormat: false,
              minuteInterval: _kScheduleMinuteInterval,
              initialDateTime: _selected,
              minimumDate: _wheel == _CommuterScheduleWheel.date
                  ? _minimumDate
                  : null,
              maximumDate: _wheel == _CommuterScheduleWheel.date
                  ? _maximumDate
                  : null,
              itemExtent: 36,
              selectionOverlayBuilder:
                  (
                    context, {
                    required int selectedIndex,
                    required int columnCount,
                  }) => const SizedBox.shrink(),
              onDateTimeChanged: _wheel == _CommuterScheduleWheel.date
                  ? _onDateChanged
                  : _onTimeChanged,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final compact = mediaQuery.size.height < 600;
    final isValid = _isValidPickup(_selected);
    final dateLabel = _scheduleDatePillLabel(_selected, _now);
    final timeLabel = _scheduleClockLabel(_selected);
    final windowEnd = _selected.add(_kSchedulePickupWindow);
    final windowLabel =
        '${_scheduleClockLabel(_selected).replaceAll(RegExp(r' [AP]M$'), '')} - ${_scheduleClockLabel(windowEnd)}';
    final pickerHeight = compact ? 150.0 : 196.0;
    final cta = Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : const Color(0xFF111111);
    final onCta = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF111111)
        : Colors.white;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: mediaQuery.viewInsets.bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20, compact ? 14 : 18, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Schedule a ride',
                    style: TextStyle(
                      color: _inkOf(context),
                      fontSize: compact ? 22 : 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Book up to 30 days ahead',
                    style: TextStyle(
                      color: _mutedOf(context),
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: compact ? 14 : 18),
                  Row(
                    children: [
                      Expanded(
                        child: _modePill(
                          key: const ValueKey('commuter-schedule-date-pill'),
                          selected: _wheel == _CommuterScheduleWheel.date,
                          icon: Icons.calendar_today_rounded,
                          label: dateLabel,
                          onTap: () => setState(
                            () => _wheel = _CommuterScheduleWheel.date,
                          ),
                          onIncrease: () => _shiftDate(1),
                          onDecrease: () => _shiftDate(-1),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _modePill(
                          key: ValueKey(
                            'commuter-schedule-time-${_selected.hour}-${_selected.minute}',
                          ),
                          selected: _wheel == _CommuterScheduleWheel.time,
                          icon: Icons.schedule_rounded,
                          label: timeLabel,
                          onTap: () => setState(
                            () => _wheel = _CommuterScheduleWheel.time,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            KeyedSubtree(
              key: const ValueKey('commuter-schedule-selection-summary'),
              child: _buildWheel(pickerHeight),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Column(
                children: [
                  _infoRow(
                    key: const ValueKey('commuter-schedule-pickup-window'),
                    icon: Icons.timelapse_rounded,
                    label: 'Pickup window',
                    value: windowLabel,
                    onTap: () => _showInfo(
                      'Pickup window',
                      'Your rider may arrive between ${_scheduleClockLabel(_selected)} and ${_scheduleClockLabel(windowEnd)}.',
                    ),
                  ),
                  const SizedBox(height: 8),
                  _infoRow(
                    key: const ValueKey('commuter-schedule-cancellation'),
                    icon: Icons.do_not_disturb_on_outlined,
                    label: 'Cancellation',
                    value: 'Free until pickup',
                    onTap: () => _showInfo(
                      'Cancellation',
                      'You can cancel for free until pickup.',
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 4, 16, compact ? 10 : 16),
              child: SizedBox(
                width: double.infinity,
                height: compact ? 48 : 54,
                child: FilledButton(
                  key: const ValueKey('commuter-schedule-confirm'),
                  onPressed: isValid ? () => widget.onConfirm(_selected) : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: cta,
                    foregroundColor: onCta,
                    disabledBackgroundColor: _mutedOf(
                      context,
                    ).withValues(alpha: 0.18),
                    disabledForegroundColor: _mutedOf(context),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: Text(
                    widget.isEditing ? 'Update pickup time' : 'Set pickup time',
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

