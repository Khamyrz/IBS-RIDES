part of '../main.dart';

const Color _kCommuterBookingAccent = Color(0xFF20DC68);

bool _sameSavedPlaceCoordinate(LatLng? first, LatLng? second) =>
    first != null &&
    second != null &&
    (first.latitude - second.latitude).abs() <= 0.000001 &&
    (first.longitude - second.longitude).abs() <= 0.000001;

const int _kScheduleMinuteInterval = 5;
const Duration _kSchedulePickupWindow = Duration(minutes: 10);

DateTime _scheduleDateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime _scheduleAtMinute(DateTime value) =>
    DateTime(value.year, value.month, value.day, value.hour, value.minute);

DateTime _alignScheduledPickup(
  DateTime value, {
  int interval = _kScheduleMinuteInterval,
}) {
  final base = _scheduleAtMinute(value);
  final extra = base.minute % interval;
  if (extra == 0) return base;
  return base.add(Duration(minutes: interval - extra));
}

DateTime _roundedScheduledPickup(DateTime now) =>
    _alignScheduledPickup(now.add(const Duration(hours: 1)));

String _scheduleDatePillLabel(DateTime date, DateTime now) {
  if (_scheduleDateOnly(date) == _scheduleDateOnly(now)) return 'Today';
  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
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
  return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
}

String _scheduleClockLabel(DateTime value) {
  final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
  final period = value.hour >= 12 ? 'PM' : 'AM';
  return '${hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')} $period';
}

class CommuterFindRiderSwipe extends StatefulWidget {
  const CommuterFindRiderSwipe({
    required this.label,
    required this.instruction,
    required this.completedLabel,
    required this.onSwiped,
    this.busy = false,
    this.locked = false,
    super.key,
  });

  final String label;
  final String instruction;
  final String completedLabel;
  final VoidCallback? onSwiped;
  final bool busy;
  final bool locked;

  @override
  State<CommuterFindRiderSwipe> createState() => _CommuterFindRiderSwipeState();
}

class _CommuterFindRiderSwipeState extends State<CommuterFindRiderSwipe>
    with SingleTickerProviderStateMixin {
  late final AnimationController _snap;
  Animation<double>? _snapAnimation;
  double _value = 0;
  double _dragPointerOffset = 0;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _snap =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 240),
        )..addListener(() {
          if (_snapAnimation != null) {
            setState(() => _value = _snapAnimation!.value);
          }
        });
  }

  @override
  void dispose() {
    _snap.dispose();
    super.dispose();
  }

  void _snapBack() {
    if (MediaQuery.of(context).disableAnimations) {
      setState(() => _value = 0);
      return;
    }
    _snapAnimation = Tween<double>(
      begin: _value,
      end: 0,
    ).animate(CurvedAnimation(parent: _snap, curve: Curves.easeOutCubic));
    _snap.forward(from: 0);
  }

  void _complete() {
    if (_completed || widget.busy || widget.onSwiped == null) return;
    setState(() {
      _completed = true;
      _value = 1;
    });
    widget.onSwiped!.call();
  }

  @override
  Widget build(BuildContext context) {
    final accent = _kCommuterBookingAccent;
    final swipeForeground = _contrastInkFor(accent);
    final enabled =
        !widget.locked &&
        !widget.busy &&
        widget.onSwiped != null &&
        !_completed;
    final rightToLeft = Directionality.of(context) == TextDirection.rtl;
    final background = enabled || _completed
        ? _tintOf(context, accent)
        : _tintOf(context, _mutedOf(context));
    final foreground = enabled || _completed
        ? _inkOf(context)
        : _mutedOf(context);
    const thumbSize = 50.0;
    const inset = 6.0;

    return Semantics(
      container: true,
      label: _completed ? widget.completedLabel : widget.label,
      hint: enabled ? widget.instruction : null,
      button: true,
      enabled: enabled,
      liveRegion: _completed,
      customSemanticsActions: enabled
          ? {CustomSemanticsAction(label: widget.label): _complete}
          : null,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final travel = max(0.0, constraints.maxWidth - thumbSize - inset * 2);
          final thumbOffset = rightToLeft ? 1 - _value : _value;
          final thumbLeft = inset + thumbOffset * travel;
          return GestureDetector(
            key: const ValueKey('commuter-find-rider-swipe'),
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: enabled
                ? (details) {
                    _snap.stop();
                    _dragPointerOffset = details.localPosition.dx - thumbLeft;
                  }
                : null,
            onHorizontalDragUpdate: enabled
                ? (details) {
                    if (travel <= 0) return;
                    _snap.stop();
                    final left =
                        details.localPosition.dx - _dragPointerOffset - inset;
                    final thumbProgress = (left / travel).clamp(0.0, 1.0);
                    setState(() {
                      _value = rightToLeft ? 1 - thumbProgress : thumbProgress;
                    });
                  }
                : null,
            onHorizontalDragEnd: enabled
                ? (_) {
                    if (_value >= 0.82) {
                      _complete();
                    } else {
                      _snapBack();
                    }
                  }
                : null,
            onHorizontalDragCancel: enabled ? _snapBack : null,
            child: Container(
              height: thumbSize + inset * 2,
              decoration: BoxDecoration(
                color: _completed ? accent : background,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: enabled || _completed
                      ? accent.withValues(alpha: 0.55)
                      : _hairlineOf(context),
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 66),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _completed ? widget.completedLabel : widget.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _completed ? swipeForeground : foreground,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.15,
                          ),
                        ),
                        if (!_completed) ...[
                          const SizedBox(height: 1),
                          Text(
                            widget.instruction,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: _mutedOf(context),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (!_completed)
                    PositionedDirectional(
                      end: 12,
                      child: Icon(
                        rightToLeft
                            ? Icons.chevron_left_rounded
                            : Icons.chevron_right_rounded,
                        color: (enabled ? accent : _mutedOf(context))
                            .withValues(alpha: 0.55),
                        size: 22,
                      ),
                    ),
                  Positioned(
                    left: thumbLeft,
                    top: inset,
                    child: Container(
                      key: const ValueKey('commuter-find-rider-swipe-thumb'),
                      width: thumbSize,
                      height: thumbSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _completed ? Colors.white : accent,
                        boxShadow: [
                          BoxShadow(
                            color: _loOf(context).withValues(alpha: 0.28),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: widget.locked
                          ? Icon(
                              Icons.lock_rounded,
                              color: swipeForeground,
                              size: 23,
                            )
                          : _completed
                          ? Icon(Icons.check_rounded, color: accent, size: 25)
                          : _SwipeLottieThumb(
                              color: swipeForeground,
                              fallbackIcon: rightToLeft
                                  ? Icons.arrow_back_rounded
                                  : Icons.arrow_forward_rounded,
                              animate: enabled,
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
}

class _CommuterRouteDirectionLayer extends StatefulWidget {
  const _CommuterRouteDirectionLayer({
    required this.route,
    required this.color,
  });

  final List<LatLng> route;
  final Color color;

  @override
  State<_CommuterRouteDirectionLayer> createState() =>
      _CommuterRouteDirectionLayerState();
}

class _CommuterRouteDirectionLayerState
    extends State<_CommuterRouteDirectionLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress;
  List<double> _segmentLengths = const [];
  double _routeLength = 0;

  @override
  void initState() {
    super.initState();
    _progress = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    );
    _measureRoute();
    if (_routeLength > 0) _progress.repeat();
  }

  @override
  void didUpdateWidget(_CommuterRouteDirectionLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.route != widget.route) {
      _measureRoute();
      if (_routeLength > 0) {
        _progress
          ..stop()
          ..repeat();
      } else {
        _progress.stop();
      }
    }
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  void _measureRoute() {
    _segmentLengths = [
      for (var index = 0; index < widget.route.length - 1; index++)
        Geolocator.distanceBetween(
          widget.route[index].latitude,
          widget.route[index].longitude,
          widget.route[index + 1].latitude,
          widget.route[index + 1].longitude,
        ),
    ];
    _routeLength = _segmentLengths.fold(0, (total, length) => total + length);
  }

  ({LatLng point, double bearing}) _routePosition(double fraction) {
    var distance = _routeLength * fraction;
    for (var index = 0; index < _segmentLengths.length; index++) {
      final segmentLength = _segmentLengths[index];
      final start = widget.route[index];
      final end = widget.route[index + 1];
      if (distance <= segmentLength || index == _segmentLengths.length - 1) {
        final segmentFraction = segmentLength == 0
            ? 0.0
            : (distance / segmentLength).clamp(0.0, 1.0).toDouble();
        return (
          point: LatLng(
            start.latitude + (end.latitude - start.latitude) * segmentFraction,
            start.longitude +
                (end.longitude - start.longitude) * segmentFraction,
          ),
          bearing: Geolocator.bearingBetween(
            start.latitude,
            start.longitude,
            end.latitude,
            end.longitude,
          ),
        );
      }
      distance -= segmentLength;
    }
    return (point: widget.route.last, bearing: 0);
  }

  @override
  Widget build(BuildContext context) {
    if (_routeLength <= 0 || widget.route.length < 2) {
      return const SizedBox.shrink();
    }
    return AnimatedBuilder(
      animation: _progress,
      builder: (context, _) {
        final progress = _progress.value;
        final fraction = 0.04 + progress * 0.92;
        final opacity = progress < 0.04
            ? progress / 0.04
            : progress > 0.96
            ? (1 - progress) / 0.04
            : 1.0;
        final position = _routePosition(fraction);
        return MarkerLayer(
          markers: [
            Marker(
              key: const ValueKey('commuter-route-direction-arrow'),
              point: position.point,
              width: 18,
              height: 18,
              child: IgnorePointer(
                child: Opacity(
                  opacity: opacity.clamp(0.0, 1.0).toDouble(),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(color: widget.color, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Transform.rotate(
                      angle: position.bearing * pi / 180,
                      child: Icon(
                        Icons.navigation_rounded,
                        size: 9,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white
                            : Colors.black,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class CommuterDashboard extends RoleHome {
  const CommuterDashboard({
    required super.api,
    required super.storage,
    required super.user,
    required super.onSignedOut,
    super.onRoleChanged,
    super.onRiderRegistrationRequested,
    super.initialTab = _kNavOverview,
    super.darkMode = false,
    super.onToggleTheme,
    super.mapChat = false,
    super.onToggleMapChat,
    super.locale = 'en',
    super.onChangeLocale,
    super.userAccent = _kDefaultAccent,
    super.onChangeAccent,
    super.onResetAccent,
    super.key,
  });
}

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

  DateTime _combine(DateTime date, DateTime time) =>
      DateTime(date.year, date.month, date.day, time.hour, time.minute);

  void _shiftDate(int days) {
    final next = _combine(
      _scheduleDateOnly(_selected).add(Duration(days: days)),
      _selected,
    );
    if (next.isBefore(_minimumDate) ||
        _scheduleDateOnly(next).isAfter(_maximumDate)) {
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
      key: key,
      container: true,
      button: true,
      selected: selected,
      onTap: onTap,
      onIncrease: onIncrease,
      onDecrease: onDecrease,
      label: label,
      child: ExcludeSemantics(
        child: Material(
          color: _pillFill(selected),
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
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
              selectionOverlayBuilder: (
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
              padding: EdgeInsets.fromLTRB(20, compact ? 14 : 18, 8, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Schedule a ride',
                          style: TextStyle(
                            color: _inkOf(context),
                            fontSize: compact ? 22 : 26,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ),
                      IconButton(
                        key: const ValueKey('commuter-schedule-close'),
                        tooltip: 'Close schedule picker',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  Text(
                    'Book up to 30 days ahead',
                    style: TextStyle(color: _mutedOf(context), fontSize: 14),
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
                        child: KeyedSubtree(
                          key: const ValueKey('commuter-schedule-time-pill'),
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
                    disabledBackgroundColor: _mutedOf(context)
                        .withValues(alpha: 0.18),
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

extension _CommuterDashboardView on _RoleHomeState {
  // ---------------------------------------------------------------------------
  // MAIN CONTENT
  // ---------------------------------------------------------------------------
  Widget buildCommuterDashboardContent() {
    final theme = Theme.of(context);
    final activeRide = _activeRides.isEmpty ? null : _activeRides.first;
    final pendingRequests = _rideRequests
        .where(
          (request) =>
              request['status'] == 'Requested' ||
              request['status'] == 'Scheduled',
        )
        .toList(growable: false);

    // The map still has plenty to show before the first fix lands — Riders
    // already listed, a searched destination — so only a genuinely empty
    // dashboard falls back to the locating screen. A live ride or a ride that
    // just finished also earns the map: the locating screen has no sheet, and
    // with it the booking state and the completion message were both invisible.
    if (_currentLocation == null &&
        _mapCenter == null &&
        _nearbyRiders.isEmpty &&
        activeRide == null &&
        _finishedRide == null &&
        !_choosingRider) {
      return _buildCommuterLocatingStage();
    }
    return _buildCommuterMapStage(theme, activeRide, pendingRequests);
  }

  ({String label, IconData icon, VoidCallback? onPressed})
  get _commuterBookingAction {
    if (!_commuterScheduleModeSelected && _hasImminentScheduledRide) {
      return (
        label: 'Scheduled ride starting soon',
        icon: Icons.schedule_rounded,
        onPressed: null,
      );
    }
    if (_destination == null) {
      return (
        label: _tr(widget.locale, 'set_destination'),
        icon: Icons.search,
        onPressed: () => _destinationFocusNode.requestFocus(),
      );
    }
    if (_selectedRider == null) {
      return (
        label: _tr(widget.locale, 'find_a_rider'),
        icon: Icons.two_wheeler,
        onPressed: _startChoosingRider,
      );
    }
    return (
      label: !_commuterScheduleModeSelected
          ? _tr(widget.locale, 'request_ride')
          : _tr(widget.locale, 'schedule_ride'),
      icon: Icons.local_taxi,
      onPressed: _requestRide,
    );
  }

  List<(String, bool)> _commuterRideProgressSteps({
    required Map<String, dynamic>? activeRide,
    required List<Map<String, dynamic>> pendingRequests,
  }) {
    final destinationSet = _destination != null;
    final requestSubmitted = pendingRequests.isNotEmpty || activeRide != null;
    final riderSelected =
        destinationSet && (_selectedRiderId != null || requestSubmitted);
    return [
      ('Pickup', true),
      ('Drop-off', destinationSet),
      ('Rider', riderSelected),
      ('Request', riderSelected && requestSubmitted),
    ];
  }

  Future<void> _showCommuterRideRatingSheet(Map<String, dynamic> ride) async {
    if (!mounted || ride['rated'] == true) return;

    final rideId = _intValue(ride['id']);
    final riderName = [
      ride['rider_first_name'],
      ride['rider_last_name'],
    ].whereType<String>().where((name) => name.isNotEmpty).join(' ');
    final existingFare = _doubleValue(ride['fare_amount']);
    var fareText = existingFare > 0 ? existingFare.toStringAsFixed(2) : '';
    var rating = 0;
    final selectedTags = <String>{};
    var commentText = '';
    final messenger = ScaffoldMessenger.of(context);
    var submitting = false;
    String? submissionError;

    final riderPhotoUrl = _photoUrl(ride['rider_photo_path']);
    final vehiclePhotoUrl = _photoUrl(ride['vehicle_photo_path']);
    final vehicleTitle = [
      ride['color'],
      ride['make'],
      ride['model'],
    ].whereType<String>().map((s) => s.trim()).where((s) => s.isNotEmpty).join(' ');
    final vehicleType = (ride['vehicle_type'] as String? ?? '').trim();
    final plateNumber = (ride['plate_number'] as String? ?? '').trim();
    final pickup = ride['pickup_label'] is String
        ? (ride['pickup_label'] as String).trim()
        : '';
    final destination = ride['destination_label'] is String
        ? (ride['destination_label'] as String).trim()
        : '';
    final distanceMeters =
        ride['distance_meters'] ??
        ride['trip_distance_meters'] ??
        ride['route_distance_meters'];
    final distanceText = distanceMeters != null
        ? _formatDistance(distanceMeters)
        : (() {
            final distanceKm = ride['distance_km'] ?? ride['trip_distance_km'];
            final km = distanceKm is num
                ? distanceKm.toDouble()
                : double.tryParse('$distanceKm');
            return km != null && km.isFinite
                ? '${km >= 10 ? km.round() : km.toStringAsFixed(1)} km'
                : '';
          })();
    String? durationText;
    for (final key in const [
      'duration_minutes',
      'trip_duration_minutes',
      'elapsed_minutes',
    ]) {
      final value = ride[key];
      final minutes = value is num
          ? value.toDouble()
          : double.tryParse('$value');
      if (minutes != null && minutes.isFinite && minutes >= 0) {
        durationText = '${minutes.round()} min';
        break;
      }
    }
    durationText ??= (() {
      final secondsValue =
          ride['duration_seconds'] ?? ride['trip_duration_seconds'];
      final seconds = secondsValue is num
          ? secondsValue.toDouble()
          : double.tryParse('$secondsValue');
      if (seconds == null || !seconds.isFinite || seconds < 0) return null;
      final minutes = (seconds / 60).round();
      return '$minutes min';
    })();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: _surfaceOf(context),
      shape: _kModalSheetShape,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          final fare = double.tryParse(fareText.trim());
          final validFare =
              fare != null &&
              fare.isFinite &&
              fare > 0 &&
              fare <= 99999999.99 &&
              RegExp(r'^\d{1,8}(?:\.\d{1,2})?$').hasMatch(fareText.trim());
          final sentiment = switch (rating) {
            5 => 'Excellent',
            4 => 'Great',
            3 => 'Okay',
            2 => 'Not great',
            1 => 'Poor',
            _ => 'Tap a star to rate',
          };
          final isLowRating = rating > 0 && rating <= 3;
          final lowerVehicleType = vehicleType.toLowerCase();
          final isMotorcycle =
              lowerVehicleType.contains('motor') ||
              lowerVehicleType.contains('bike') ||
              lowerVehicleType.contains('scooter');
          final isCarOrTaxi =
              lowerVehicleType.contains('car') ||
              lowerVehicleType.contains('taxi') ||
              lowerVehicleType.contains('sedan') ||
              lowerVehicleType.contains('suv');
          final cleanVehicleTag = isMotorcycle
              ? 'Clean motorcycle'
              : isCarOrTaxi
              ? 'Clean car'
              : 'Clean vehicle';
          final availableTags = isLowRating
              ? const [
                  'Late pickup',
                  'Unsafe driving',
                  'Long route',
                  'Unfriendly',
                ]
              : [
                  isMotorcycle ? 'Smooth ride' : 'Smooth driving',
                  'Friendly',
                  cleanVehicleTag,
                  'On time',
                  'Good route',
                ];
          final ink = _inkOf(context);
          final surface = _surfaceOf(context);
          final muted = _mutedOf(context);
          final hairline = _hairlineOf(context);

          return TweenAnimationBuilder<double>(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 360),
            curve: Curves.easeOutCubic,
            tween: Tween<double>(begin: 1, end: 0),
            builder: (context, slide, child) => FractionallySizedBox(
              heightFactor: 0.92,
              child: Transform.translate(
                offset: Offset(0, slide * 48),
                child: Opacity(
                  opacity: (1 - slide).clamp(0.0, 1.0),
                  child: child,
                ),
              ),
            ),
            child: Column(
              children: [
                const SizedBox(height: 8),
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: muted.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 12, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'You\'ve arrived',
                              style: TextStyle(
                                color: ink,
                                fontSize: 25,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.6,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              riderName.isEmpty
                                  ? 'Thanks for riding with us'
                                  : 'Thanks for riding with $riderName',
                              style: TextStyle(
                                color: muted,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.pop(sheetContext),
                        icon: Icon(Icons.close, color: ink),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    key: const ValueKey('commuter-ride-review-scroll'),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                    children: [
                      // ---- Trip & Vehicle Summary Card ----------------------
                      Container(
                        key: const ValueKey('commuter-ride-review-receipt'),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: hairline),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (vehicleTitle.isNotEmpty ||
                                vehicleType.isNotEmpty ||
                                vehiclePhotoUrl != null) ...[
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          vehicleTitle.isNotEmpty
                                              ? vehicleTitle
                                              : vehicleType,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: ink,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        if (plateNumber.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: _raisedOf(context),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              border: Border.all(
                                                color: hairline,
                                              ),
                                            ),
                                            child: Text(
                                              plateNumber,
                                              style: TextStyle(
                                                color: ink,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      width: 78,
                                      height: 46,
                                      color: _raisedOf(context),
                                      child: vehiclePhotoUrl != null
                                          ? Image.network(
                                              vehiclePhotoUrl,
                                              width: 78,
                                              height: 46,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, _, _) => Icon(
                                                Icons
                                                    .directions_car_filled_rounded,
                                                color: muted,
                                                size: 22,
                                              ),
                                            )
                                          : Icon(
                                              vehicleType
                                                      .toLowerCase()
                                                      .contains('motor')
                                                  ? Icons.two_wheeler_rounded
                                                  : Icons
                                                        .directions_car_filled_rounded,
                                              color: muted,
                                              size: 22,
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Divider(height: 1, color: hairline),
                              const SizedBox(height: 12),
                            ],
                            if (pickup.isNotEmpty ||
                                destination.isNotEmpty) ...[
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: ink,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Pickup',
                                          style: TextStyle(
                                            color: muted,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          pickup.isEmpty
                                              ? 'Pickup location'
                                              : pickup,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: ink,
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.only(left: 3.5),
                                child: Container(
                                  width: 1.5,
                                  height: 14,
                                  color: hairline,
                                ),
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.only(top: 4),
                                    child: Icon(
                                      Icons.circle,
                                      size: 8,
                                      color: Color(0xFF22C55E),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Drop-off',
                                          style: TextStyle(
                                            color: muted,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          destination.isEmpty
                                              ? 'Destination'
                                              : destination,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: ink,
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (distanceText.isNotEmpty ||
                                  durationText != null) ...[
                                const SizedBox(height: 12),
                                Divider(height: 1, color: hairline),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        children: [
                                          Text(
                                            durationText ?? '--',
                                            style: TextStyle(
                                              color: ink,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Ride time',
                                            style: TextStyle(
                                              color: muted,
                                              fontSize: 11.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      width: 1,
                                      height: 28,
                                      color: hairline,
                                    ),
                                    Expanded(
                                      child: Column(
                                        children: [
                                          Text(
                                            distanceText.isEmpty
                                                ? '--'
                                                : distanceText,
                                            style: TextStyle(
                                              color: ink,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Distance',
                                            style: TextStyle(
                                              color: muted,
                                              fontSize: 11.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      // ---- Your Fare Card -----------------------------------
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: hairline),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Your fare',
                                    style: TextStyle(
                                      color: ink,
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                Text(
                                  'PHP',
                                  style: TextStyle(
                                    color: muted,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            TextFormField(
                              key: const ValueKey('commuter-ride-review-fare'),
                              initialValue: fareText,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: InputDecoration(
                                isDense: true,
                                prefixText: '₱ ',
                                hintText: 'Enter fare',
                                labelText: 'Trip fare (required)',
                                errorText: fareText.isNotEmpty && !validFare
                                    ? 'Enter a valid fare'
                                    : null,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onChanged: (value) =>
                                  setSheetState(() => fareText = value),
                            ),
                            const SizedBox(height: 12),
                            Divider(height: 1, color: hairline),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Text(
                                  'Total',
                                  style: TextStyle(
                                    color: ink,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  fare != null && fare.isFinite && fare > 0
                                      ? '₱${fare.toStringAsFixed(2)}'
                                      : '₱0.00',
                                  key: const ValueKey(
                                    'commuter-ride-review-total',
                                  ),
                                  style: TextStyle(
                                    color: ink,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      // ---- Rider Rating Card --------------------------------
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: hairline),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 26,
                              backgroundColor: _raisedOf(context),
                              backgroundImage: riderPhotoUrl == null
                                  ? null
                                  : NetworkImage(riderPhotoUrl),
                              child: riderPhotoUrl == null
                                  ? Icon(
                                      Icons.person_outline_rounded,
                                      size: 26,
                                      color: ink,
                                    )
                                  : null,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'How was your ride with ${riderName.isEmpty ? 'your rider' : riderName}?',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: ink,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (var star = 1; star <= 5; star++)
                                  IconButton(
                                    key: ValueKey(
                                      'commuter-ride-review-star-$star',
                                    ),
                                    tooltip: '$star star${star == 1 ? '' : 's'}',
                                    isSelected: star == rating,
                                    onPressed: () => setSheetState(() {
                                      rating = star;
                                      selectedTags.clear();
                                    }),
                                    iconSize: 36,
                                    color: star <= rating
                                        ? const Color(0xFFF59E0B)
                                        : muted.withValues(alpha: 0.35),
                                    selectedIcon: const Icon(
                                      Icons.star_rounded,
                                    ),
                                    icon: Icon(
                                      star <= rating
                                          ? Icons.star_rounded
                                          : Icons.star_outline_rounded,
                                    ),
                                  ),
                              ],
                            ),
                            Semantics(
                              key: const ValueKey(
                                'commuter-ride-review-sentiment',
                              ),
                              container: true,
                              liveRegion: true,
                              excludeSemantics: true,
                              label: 'Overall ride rating',
                              value: rating == 0
                                  ? 'Not rated'
                                  : '$rating of 5 stars, $sentiment',
                              child: Text(
                                sentiment,
                                style: TextStyle(
                                  color: rating > 0 ? ink : muted,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              isLowRating
                                  ? 'What could be better?'
                                  : 'What did ${riderName.isEmpty ? 'your rider' : riderName} do well?',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: muted,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final tag in availableTags)
                                  ChoiceChip(
                                    key: ValueKey(
                                      'commuter-ride-review-tag-${tag.toLowerCase().replaceAll(' ', '-')}',
                                    ),
                                    label: Text(tag),
                                    selected: selectedTags.contains(tag),
                                    showCheckmark: false,
                                    onSelected: (selected) => setSheetState(() {
                                      if (selected) {
                                        selectedTags.add(tag);
                                      } else {
                                        selectedTags.remove(tag);
                                      }
                                    }),
                                    selectedColor: ink,
                                    backgroundColor: surface,
                                    labelStyle: TextStyle(
                                      color: selectedTags.contains(tag)
                                          ? surface
                                          : ink,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    side: BorderSide(
                                      color: selectedTags.contains(tag)
                                          ? ink
                                          : hairline,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              key: const ValueKey(
                                'commuter-ride-review-comment',
                              ),
                              maxLength: 280,
                              minLines: 2,
                              maxLines: 3,
                              decoration: InputDecoration(
                                labelText: 'Comment (optional)',
                                hintText: 'Share any additional feedback',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignLabelWithHint: true,
                              ),
                              onChanged: (value) => commentText = value,
                            ),
                          ],
                        ),
                      ),
                      if (submissionError != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          submissionError!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    8,
                    16,
                    12 + MediaQuery.viewInsetsOf(context).bottom,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      key: const ValueKey('commuter-ride-review-submit'),
                      style: FilledButton.styleFrom(
                        backgroundColor: ink,
                        foregroundColor: surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: rating == 0 || !validFare || submitting
                          ? null
                          : () async {
                              setSheetState(() {
                                submitting = true;
                                submissionError = null;
                              });
                              final tagComment = selectedTags.isEmpty
                                  ? commentText.trim()
                                  : [
                                      if (commentText.trim().isNotEmpty)
                                        commentText.trim(),
                                      'Tags: ${selectedTags.join(', ')}',
                                    ].join('\n');
                              var submitted = false;
                              await _perform(() async {
                                await widget.api.rateRide(
                                  rideId: rideId,
                                  rating: rating,
                                  fareAmount: fare,
                                  comment: tagComment,
                                );
                                submitted = true;
                                await _refresh(silent: true);
                              });
                              if (submitted) {
                                if (sheetContext.mounted) {
                                  Navigator.pop(sheetContext);
                                }
                                messenger
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    SnackBar(
                                      behavior: SnackBarBehavior.floating,
                                      duration: const Duration(seconds: 3),
                                      content: Row(
                                        children: const [
                                          Icon(
                                            Icons.check_circle_rounded,
                                            color: Color(0xFF22C55E),
                                            size: 20,
                                          ),
                                          SizedBox(width: 10),
                                          Text(
                                            'Review submitted',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                              } else if (sheetContext.mounted) {
                                setSheetState(() {
                                  submitting = false;
                                  submissionError =
                                      _error ?? 'Could not submit your rating.';
                                });
                              }
                            },
                      child: submitting
                          ? Semantics(
                              label: 'Submitting review',
                              liveRegion: true,
                              child: SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : const Text(
                              'Done',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String get _commuterInstruction {
    final l = widget.locale;
    final activeRide = _activeRides.isEmpty ? null : _activeRides.first;
    if (activeRide != null) {
      return switch (activeRide['status']) {
        'Scheduled' =>
          'Pickup scheduled for ${_parseUtcTimestamp(activeRide['scheduled_pickup_at']) == null ? 'soon' : _formatScheduledPickup(_parseUtcTimestamp(activeRide['scheduled_pickup_at'])!)}',
        'Accepted' => _withEta(_tr(l, 'rider_on_the_way')),
        'Arriving' => _withEta(_tr(l, 'rider_nearby')),
        'In Progress' => _withEta(_tr(l, 'almost_there')),
        _ => _tr(l, 'ride_in_progress'),
      };
    }
    if (_choosingRider) {
      return _nearbyRiders.isEmpty
          ? _tr(l, 'no_riders_nearby')
          : _tr(l, 'tap_rider_map');
    }
    if (_destination == null) return _tr(l, 'search_destination');
    if (_selectedRiderId != null) return _tr(l, 'rider_selected_request');
    return _tr(l, 'choose_rider');
  }

  void _moveCommuterPreviewDestination(LatLng point) {
    if (_destination == point) return;
    final movingSavedHome = _sameSavedPlaceCoordinate(
      _destination,
      _commuterHomeLocation,
    );
    setState(() {
      _destination = point;
      _destinationRestored = false;
      if (movingSavedHome) _moveSavedCommuterHomeTo(point);
      if (_destinationLabel != null) {
        _destinationLabel = null;
        _destinationController.clear();
      }
    });
  }

  void _finishCommuterPreviewDestinationMove() {
    final destination = _destination;
    if (destination == null) return;
    unawaited(_persistDashboardState());
    unawaited(_syncDestinationLabelFromFlag());
    if (_sameSavedPlaceCoordinate(destination, _commuterHomeLocation)) {
      unawaited(_writeCommuterSavedPlaces(_commuterSavedPlaces));
    }
    unawaited(_loadCommuterPreviewRoute(destination));
  }

  IconData get _commuterInstructionIcon {
    if (_activeRides.isNotEmpty) return Icons.local_taxi;
    if (_choosingRider) return Icons.touch_app_outlined;
    if (_destination == null) return Icons.search;
    return Icons.two_wheeler;
  }

  void _returnToCommuterBooking() {
    if (!_choosingRider) return;
    setState(() {
      _choosingRider = false;
      _riderSelectionSheetOpen = false;
      _riderMapFilterExpanded = false;
      _commuterFullMapView = false;
      _commuterMapExpanded = false;
      _ridersFramed = false;
      _bookingPanelOpen = true;
      _sheetAtFull = true;
    });
    _animateSheetTo(_kSheetFull);
  }

  void _returnToCommuterHome() {
    if (_commuterFullMapView) {
      setState(() => _commuterFullMapView = false);
    }
    _selectTab(_kNavOverview);
  }

  void _showRiderSelectionMap() {
    if (!_choosingRider || !_riderSelectionSheetOpen) return;
    setState(() => _riderSelectionSheetOpen = false);
  }

  List<Map<String, dynamic>> _nearbyRidersForSelection() {
    final currentUserId = _intValue(widget.user['id']);
    final riders = _nearbyRiders.where((rider) {
      if (_intValue(rider['id']) == currentUserId) return false;
      if (rider['available'] == false || rider['on_trip'] == true) {
        return false;
      }
      if (_riderVehicleFilter == null) return true;
      final vehicle = _mapValue(rider['vehicle']);
      return vehicle?['type'] == _riderVehicleFilter;
    }).toList();
    riders.sort((a, b) {
      final ratingA = _commuterRiderRatingValue(a);
      final ratingB = _commuterRiderRatingValue(b);
      if (ratingA != null || ratingB != null) {
        if (ratingA == null) return 1;
        if (ratingB == null) return -1;
        final ratingOrder = ratingB.compareTo(ratingA);
        if (ratingOrder != 0) return ratingOrder;
      }
      final distanceOrder = _doubleValue(a['distance_meters'])
          .compareTo(_doubleValue(b['distance_meters']));
      if (distanceOrder != 0) return distanceOrder;
      return _intValue(a['id']).compareTo(_intValue(b['id']));
    });
    return riders;
  }

  void _showCommuterFullMap() {
    if (_commuterMapExpanded) return;
    setState(() {
      _commuterFullMapView = true;
      _commuterMapExpanded = true;
    });
  }

  void _returnFromCommuterFullMap() {
    if (!_commuterMapExpanded) return;
    setState(() {
      _commuterMapExpanded = false;
      _commuterFullMapView = true;
      _bookingPanelOpen = true;
      _sheetAtFull = true;
    });
    _animateSheetTo(_kSheetFull);
  }

  // ---------------------------------------------------------------------------
  // LOCATING STAGE
  // ---------------------------------------------------------------------------
  Widget _buildCommuterLocatingStage() {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      color: _surfaceOf(context),
      child: Stack(
        children: [
          Positioned(left: 16, top: top + 12, child: _commuterMenuButton()),
          Positioned(right: 14, top: top + 12, child: _dashboardTopupControl()),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 36),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RepaintBoundary(
                    child: Lottie.asset(
                      'assets/loading.lottie',
                      key: const ValueKey(
                        'commuter-finding-location-animation',
                      ),
                      width: 200,
                      height: 200,
                      fit: BoxFit.contain,
                      repeat: true,
                    ),
                  ),
                  const SizedBox(height: 26),
                  Text(
                    _tr(widget.locale, 'finding_location'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _inkOf(context),
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.6,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _tr(widget.locale, 'finding_location_commuter'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _mutedOf(context),
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    key: const ValueKey(
                      'commuter-search-pickup-without-location',
                    ),
                    onPressed: () {
                      setState(() {
                        _mapCenter ??= const LatLng(14.5995, 120.9842);
                        _mapZoom = 12;
                      });
                      _openBookingPanel();
                    },
                    icon: const Icon(Icons.search),
                    label: const Text('Search pickup instead'),
                  ),
                ],
              ),
            ),
          ),
          if (_error != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 20,
              child: _MobileErrorBanner(
                _error!,
                onDismiss: _dismissDashboardError,
              ),
            ),
        ],
      ),
    );
  }

  Widget _commuterMenuButton() {
    final initial = _displayName.isEmpty
        ? 'C'
        : _displayName.characters.first.toUpperCase();
    return Tooltip(
      message: 'Menu',
      child: _IoCard(
        radius: 26,
        onTap: _showCommuterMenu,
        child: SizedBox(
          width: 52,
          height: 52,
          child: Center(
            child: Text(
              initial,
              style: TextStyle(
                color: _inkOf(context),
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _riderMapFilterControl(double stageWidth) {
    final expanded = _riderMapFilterExpanded;
    final filterActive = _riderVehicleFilter != null;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final animationDuration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 220);
    final controlWidth = min(320.0, max(0.0, stageWidth - 28));

    return SizedBox(
      width: controlWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            color: filterActive
                ? _tintOf(context, _accentOf(context))
                : _raisedOf(context).withValues(alpha: 0.98),
            elevation: 4,
            shape: CircleBorder(
              side: BorderSide(
                color: _hairlineOf(context).withValues(alpha: 0.8),
              ),
            ),
            child: IconButton(
              key: const ValueKey('commuter-rider-map-filter-toggle'),
              tooltip: expanded ? 'Close rider filters' : 'Filter riders',
              onPressed: () => setState(
                () => _riderMapFilterExpanded = !_riderMapFilterExpanded,
              ),
              constraints: const BoxConstraints.tightFor(width: 52, height: 52),
              padding: EdgeInsets.zero,
              color: filterActive ? _accentOf(context) : _inkOf(context),
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.filter_list_rounded),
                  if (filterActive)
                    Positioned(
                      top: -4,
                      right: -5,
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: _accentOf(context),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _raisedOf(context),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          AnimatedSwitcher(
            duration: animationDuration,
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              final curved = CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              );
              return SizeTransition(
                sizeFactor: curved,
                axisAlignment: -1,
                child: FadeTransition(
                  opacity: curved,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, -0.08),
                      end: Offset.zero,
                    ).animate(curved),
                    child: child,
                  ),
                ),
              );
            },
            child: expanded
                ? Container(
                    key: const ValueKey('commuter-rider-map-filter-options'),
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _raisedOf(context).withValues(alpha: 0.98),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _hairlineOf(context).withValues(alpha: 0.9),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.16),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 184),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Vehicle type',
                              style: TextStyle(
                                color: _mutedOf(context),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _riderVehicleChoiceChip('All Riders', null),
                                for (final vehicleType
                                    in _nearbyRiderVehicleTypes) ...[
                                  const SizedBox(height: 6),
                                  _riderVehicleChoiceChip(
                                    vehicleType == 'Car/Taxi'
                                        ? 'Taxi / Car'
                                        : vehicleType,
                                    vehicleType,
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(
                    key: ValueKey('commuter-rider-map-filter-collapsed'),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _commuterFloatingMapSquareButton({
    Key? key,
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fill = isDark
        ? _raisedOf(context).withValues(alpha: 0.96)
        : Colors.white;
    final iconColor = isDark ? _inkOf(context) : const Color(0xFF111827);
    return Tooltip(
      message: tooltip,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.08),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            key: key,
            borderRadius: BorderRadius.circular(12),
            onTap: onPressed,
            child: Center(child: Icon(icon, size: 20, color: iconColor)),
          ),
        ),
      ),
    );
  }

  Widget _commuterBackHomeButton() => _commuterFloatingMapSquareButton(
    key: const ValueKey('commuter-back-home'),
    icon: Icons.arrow_back_rounded,
    tooltip: _commuterMapExpanded ? 'Back to booking' : 'Back to Home',
    onPressed: _commuterMapExpanded
        ? _returnFromCommuterFullMap
        : _returnToCommuterHome,
  );

  Marker _commuterPickupMarker(LatLng point) => Marker(
    point: point,
    width: 34,
    height: 34,
    alignment: Alignment.center,
    child: const CommuterPickupMarker(),
  );

  Marker _commuterYouMarker(LatLng point) => commuterYouMapMarker(
    point: point,
    dark: Theme.of(context).brightness == Brightness.dark,
  );

  // ---------------------------------------------------------------------------
  // MAP STAGE: map, floating controls, progress bar, draggable sheet
  // ---------------------------------------------------------------------------
  Widget _buildCommuterMapStage(
    ThemeData theme,
    Map<String, dynamic>? activeRide,
    List<Map<String, dynamic>> pendingRequests,
  ) {
    final riderPickedUp = activeRide?['status'] == 'In Progress';
    final firstPendingRequest = pendingRequests.firstOrNull;
    final waitingRequest = pendingRequests
        .where((request) => request['status'] == 'Requested')
        .firstOrNull;
    final requestToHighlight = activeRide == null
        ? waitingRequest ?? firstPendingRequest
        : null;
    final requestId = _intValue(requestToHighlight?['id']);
    final requestPickup = requestToHighlight == null
        ? null
        : _coordinatePoint(
            requestToHighlight['pickup_latitude'],
            requestToHighlight['pickup_longitude'],
          );
    final requestDestination = requestToHighlight == null
        ? null
        : _coordinatePoint(
            requestToHighlight['destination_latitude'],
            requestToHighlight['destination_longitude'],
          );
    final requestRoute = requestPickup != null && requestDestination != null
        ? _commuterPreviewRoute.length >= 2 &&
                  _commuterPreviewRoute.first == requestPickup &&
                  _commuterPreviewRoute.last == requestDestination
              ? _commuterPreviewRoute
              : [requestPickup, requestDestination]
        : _commuterPreviewRoute;
    if (requestId > 0 && requestPickup != null && requestDestination != null) {
      _focusCommuterRequestRoute(requestId, requestPickup, requestDestination);
    }
    final fixedActiveRideSheet =
        activeRide != null &&
        const {
          'Scheduled',
          'Accepted',
          'Arriving',
          'In Progress',
        }.contains(activeRide['status']);
    final activeRiderId = _intValue(
      activeRide?['rider_id'] ?? _activeRideDetails?['rider_id'],
    );
    final homeLocation = _commuterHomeLocation;
    final destinationIsHome = _sameSavedPlaceCoordinate(
      _destination,
      homeLocation,
    );
    final splitBookingLayout =
        _commuterFullMapView &&
        !_commuterMapExpanded &&
        _destination != null &&
        activeRide == null &&
        !_choosingRider;
    final bookingSheetOpen =
        activeRide == null &&
        !_choosingRider &&
        !_commuterMapExpanded &&
        (_bookingPanelOpen || splitBookingLayout);
    return LayoutBuilder(
      builder: (context, constraints) {
        final top = MediaQuery.of(context).padding.top;
        final stageHeight = constraints.maxHeight;
        final hasBookingExtras =
            _commuterPickupSuggestions.isNotEmpty ||
            _destinationSuggestions.isNotEmpty ||
            _selectedRider != null;
        final bottomInset = MediaQuery.of(context).padding.bottom;
        final desiredSheetHeight =
            (hasBookingExtras
                ? 468.0
                : _destination != null
                ? 390.0
                : 350.0) +
            bottomInset;
        final bookingSheetFraction = stageHeight <= 0
            ? 0.44
            : (desiredSheetHeight / stageHeight)
                  .clamp(hasBookingExtras ? 0.48 : 0.34, 0.80)
                  .toDouble();
        final bookingMapHeight = stageHeight * (1 - bookingSheetFraction);
        _commuterSheetOverlayPx =
            (splitBookingLayout ||
                (_bookingPanelOpen &&
                    !_choosingRider &&
                    !_commuterMapExpanded &&
                    activeRide == null))
            ? (stageHeight - bookingMapHeight)
            : fixedActiveRideSheet
            ? stageHeight * (1 - _kCommuterActiveTripMap)
            : 0.0;
        final mapRiders = _choosingRider
            ? _nearbyRidersForSelection()
            : _nearbyRiders;
        return Stack(
          key: const ValueKey('commuter-active-trip-stage'),
          children: [
            // ---- Map -------------------------------------------------------
            AnimatedPositioned(
              duration: const Duration(milliseconds: 380),
              curve: Curves.easeInOutCubic,
              top: 0,
              left: 0,
              right: 0,
              height: isMapLibrePlatformSupported
                  ? stageHeight
                  : splitBookingLayout
                  ? bookingMapHeight + 26
                  : fixedActiveRideSheet
                  ? stageHeight * _kCommuterActiveTripMap
                  : stageHeight,
              child: KeyedSubtree(
                key: const ValueKey('commuter-main-map'),
                child: _buildMap(
                  markers: [
                    if (requestPickup != null)
                      _commuterPickupMarker(requestPickup)
                    else if (_commuterBookingPickup case final ownPoint?)
                      if (riderPickedUp)
                        _navigationVehicleMarker(
                          ownPoint,
                          compact: true,
                          dark: Theme.of(context).brightness == Brightness.dark,
                          semanticLabel: 'Rider location',
                          semanticKey: const ValueKey(
                            'commuter-live-trip-marker',
                          ),
                          heading: _assignedRiderHeading,
                          riderArtworkAsset:
                              'assets/with-${_commuterRandomRiderGender(activeRiderId).toLowerCase()}.png',
                        )
                      else if (_choosingRider)
                        _commuterYouMarker(ownPoint)
                      else
                        _draggableCommuterPickupMarker(ownPoint),
                    if (requestDestination != null)
                      _destinationMarker(requestDestination)
                    else if (_destination case final dropoff?)
                      // Only a plan can be moved. Once the ride is accepted the
                      // drop-off belongs to the trip, and a drag-armed flag would
                      // eat the gestures meant for the map being tracked.
                      activeRide == null
                          ? destinationIsHome
                                ? _draggableDestinationMarker(
                                    artwork: const _AnimatedHomeMapMarker(),
                                    width: 46,
                                    height: 54,
                                    alignment: Alignment.bottomCenter,
                                  )
                                : _draggableDestinationMarker()
                          : _destinationMarker(
                              dropoff,
                              child: destinationIsHome
                                  ? const _AnimatedHomeMapMarker()
                                  : null,
                              width: destinationIsHome
                                  ? 46
                                  : _kDestinationMarkerWidth,
                              height: destinationIsHome
                                  ? 54
                                  : _kDestinationMarkerHeight,
                              alignment: Alignment.bottomCenter,
                            ),
                    if (homeLocation case final homePoint?)
                      if (!destinationIsHome)
                        Marker(
                          key: const ValueKey('commuter-saved-home-marker'),
                          point: homePoint,
                          width: 46,
                          height: 54,
                          alignment: Alignment.topCenter,
                          child: GestureDetector(
                            key: const ValueKey(
                              'commuter-saved-home-marker-tap',
                            ),
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _useCommuterSavedPlace(
                              _commuterHomePlace!,
                              showRoutePreview: true,
                            ),
                            child: const _AnimatedHomeMapMarker(),
                          ),
                        ),
                    if (_assignedRiderLocation != null)
                      if (riderPickedUp)
                        _navigationVehicleMarker(
                          _assignedRiderLocation!,
                          compact: true,
                          dark: Theme.of(context).brightness == Brightness.dark,
                          semanticLabel: 'Rider location',
                          semanticKey: const ValueKey('rider-live-trip-marker'),
                          heading: _assignedRiderHeading,
                          riderArtworkAsset:
                              'assets/with-${_commuterRandomRiderGender(activeRiderId).toLowerCase()}.png',
                        )
                      else
                        _navigationVehicleMarker(
                          _assignedRiderLocation!,
                          compact: true,
                          dark: Theme.of(context).brightness == Brightness.dark,
                          semanticLabel: 'Rider location',
                          semanticKey: const ValueKey('rider-live-trip-marker'),
                          heading: _assignedRiderHeading,
                          riderArtworkAsset: 'assets/motorider.png',
                        ),
                    // Nearby Riders stay off the stage until the Commuter asks
                    // for them at the "Choose a Rider" step.
                    if ((_choosingRider || activeRide != null) &&
                        mapRiders.isNotEmpty)
                      for (final (index, rider) in mapRiders.indexed)
                        if (activeRide == null ||
                            _intValue(rider['id']) != activeRiderId)
                          if (_coordinatePoint(
                                rider['latitude'],
                                rider['longitude'],
                              )
                              case final riderLocation?)
                            _photoMarker(
                              riderLocation,
                              _photoUrl(rider['photo_path']),
                              _riderVehicleIcon(rider),
                              _intValue(rider['id']) == _selectedRiderId
                                  ? _accentOf(context)
                                  : rider['available'] == false
                                  ? _kStateOffline
                                  : rider['position_fresh'] == false
                                  ? _kStateWaiting
                                  : _kStateVehicle,
                              onTap: () =>
                                  _openRiderDetails(_intValue(rider['id'])),
                              label: _formatDistance(rider['distance_meters']),
                              spread: index < _riderPinOffsets.length
                                  ? _riderPinOffsets[index]
                                  : Offset.zero,
                            ),
                  ],
                  polylines: [
                    if (activeRide == null && requestRoute.length >= 2)
                      commuterRoutePolyline(context, requestRoute),
                    ..._activeRoutePolylines,
                  ],
                  directionRoute: activeRide == null ? requestRoute : const [],
                  // Dragging the flag places the drop-off.
                  onTap: null,
                  height: isMapLibrePlatformSupported
                      ? stageHeight
                      : splitBookingLayout
                      ? bookingMapHeight + 26
                      : stageHeight,
                  flush: true,
                  onMapReady:
                      requestId > 0 &&
                          requestPickup != null &&
                          requestDestination != null
                      ? () => _focusCommuterRequestRoute(
                          requestId,
                          requestPickup,
                          requestDestination,
                        )
                      : null,
                ),
              ),
            ),

            if (bookingSheetOpen) ...[
              Positioned(
                left: 14,
                top: top + 12,
                child: _interceptMapPointers(_commuterBackHomeButton()),
              ),
            ],

            if (splitBookingLayout)
              AnimatedPositioned(
                duration: const Duration(milliseconds: 380),
                curve: Curves.easeInOutCubic,
                top: bookingMapHeight,
                left: 0,
                right: 0,
                bottom: 0,
                key: const ValueKey('commuter-route-split-sheet'),
                child: _buildBookingSheet(
                  theme,
                  _commuterSplitSheetScrollController,
                  activeRide,
                  pendingRequests,
                ),
              ),

            if (!bookingSheetOpen && !_commuterMapExpanded) ...[
              // ---- Top scrim for legibility --------------------------------
              _mobileMapTopScrim(context, top),

              // ---- Top-left: avatar menu -----------------------------------
              if (!_choosingRider && activeRide == null)
                Positioned(
                  left: 14,
                  top: top + 12,
                  child: _interceptMapPointers(_commuterBackHomeButton()),
                ),
              if (_choosingRider && activeRide == null)
                PositionedDirectional(
                  start: 14,
                  top: top + 12,
                  child: _interceptMapPointers(
                    _riderMapFilterControl(constraints.maxWidth),
                  ),
                )
              else if (activeRide == null)
                Positioned(
                  left: 14,
                  top: top + 68,
                  child: _interceptMapPointers(_commuterMenuButton()),
                ),

              // ---- Top-right: alerts ---------------------------------------
              if (!_choosingRider && activeRide == null)
                Positioned(
                  right: 14,
                  top: top + 12,
                  child: _interceptMapPointers(
                    _NotificationBell(
                      unreadCount: _unreadNotificationCount,
                      onTap: _openNotifications,
                    ),
                  ),
                ),

              // ---- Top-center: instruction pill ----------------------------
              Positioned(
                top: top + 18,
                left: 80,
                right: 80,
                child: Center(
                  child: _choosingRider
                      ? Tooltip(
                          message: 'Back to Book a ride',
                          child: _NeuSurface(
                            radius: 26,
                            depth: 8,
                            onTap: _returnToCommuterBooking,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.arrow_back_rounded,
                                  size: 18,
                                  color: _accentOf(context),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    'Back to Book a ride',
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
                          ),
                        )
                      : fixedActiveRideSheet
                      ? _buildCommuterTopTripPill(activeRide)
                      : _MobileTopPill(
                          icon: _commuterInstructionIcon,
                          text: _commuterInstruction,
                        ),
                ),
              ),
            ],

            if (activeRide != null && !_commuterMapExpanded)
              Positioned(
                right: 14,
                top: top + 124,
                child: KeyedSubtree(
                  key: const ValueKey('commuter-active-trip-recenter'),
                  child: _MobileRoundButton(
                    icon: Icons.my_location,
                    tooltip: 'Center on my location',
                    onPressed: () => unawaited(_relocate()),
                  ),
                ),
              ),

            if (_commuterMapExpanded && activeRide == null)
              Positioned(
                left: 14,
                top: top + 12,
                child: _interceptMapPointers(_commuterBackHomeButton()),
              ),

            if (_commuterMapExpanded &&
                activeRide == null &&
                _destination != null)
              Positioned(
                left: 14,
                right: 14,
                bottom: MediaQuery.of(context).padding.bottom + 12,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: _interceptMapPointers(
                    Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(maxWidth: 520),
                    decoration: BoxDecoration(
                      color: _surfaceOf(context).withValues(alpha: 0.97),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: _hairlineOf(context)),
                      boxShadow: [
                        BoxShadow(
                          color: _loOf(context).withValues(alpha: 0.12),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        InkWell(
                          key: const ValueKey('commuter-full-map-sheet-toggle'),
                          onTap: _toggleCommuterFullMapFields,
                          child: SizedBox(
                            height: 44,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Trip details',
                                      style: TextStyle(
                                        color: _inkOf(context),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    _commuterFullMapFieldsVisible
                                        ? Icons.expand_more_rounded
                                        : Icons.expand_less_rounded,
                                    color: _mutedOf(context),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (_commuterFullMapFieldsVisible)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                            child: _commuterFloatingJourneyCard(
                              showFields: true,
                              activeRide: activeRide,
                              pendingRequests: pendingRequests,
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                          child: CommuterFindRiderSwipe(
                            label: _tr(widget.locale, 'find_a_rider'),
                            instruction: _tr(
                              widget.locale,
                              'swipe_to_find_rider',
                            ),
                            completedLabel: _tr(
                              widget.locale,
                              'finding_riders',
                            ),
                            onSwiped: _commuterBookingAction.onPressed,
                            busy: _busy,
                            locked: pendingRequests.isNotEmpty,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ),
                ),
              ),

            if (_commuterMapExpanded &&
                activeRide == null &&
                _destination != null)
              Positioned(
                right: 14,
                top: top + 12,
                child: Material(
                  color: _surfaceOf(context).withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(22),
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: IconButton(
                      key: const ValueKey(
                        'commuter-collapse-full-map-map-control',
                      ),
                      tooltip: 'Back to split view',
                      onPressed: _returnFromCommuterFullMap,
                      color: _accentOf(context),
                      padding: EdgeInsets.zero,
                      iconSize: 20,
                      icon: const Icon(Icons.fullscreen_exit_rounded),
                    ),
                  ),
                ),
              ),

            // ---- Progress bar -------------------------------------------------
            // Held to the full stage so the tracker can sit dead centre on the
            // left edge; Align defers hit testing to its child, so the map
            // behind it still pans.
            if (!bookingSheetOpen &&
                !_commuterMapExpanded &&
                !_choosingRider &&
                activeRide == null)
              Positioned(
                key: const ValueKey('commuter-ride-progress'),
                left: 10,
                top: 0,
                bottom: 0,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _MobileProgressBar(
                    steps: _commuterRideProgressSteps(
                      activeRide: activeRide,
                      pendingRequests: pendingRequests,
                    ),
                  ),
                ),
              ),

            // ---- Right-side floating buttons --------------------------------
            if (!bookingSheetOpen &&
                !_commuterMapExpanded &&
                !_choosingRider &&
                activeRide == null)
              Positioned(
                right: 14,
                top: top + 124,
                child: Column(
                  children: [
                    _MobileRoundButton(
                      icon: Icons.my_location,
                      tooltip: 'Center on my location',
                      onPressed: () => unawaited(_relocate()),
                    ),
                    const SizedBox(height: 12),
                    _MobileRoundButton(
                      icon: Icons.two_wheeler,
                      tooltip: 'Rider list',
                      badgeCount: _nearbyRiders.length,
                      onPressed: _showRidersSheet,
                    ),
                  ],
                ),
              ),

            // Kept in the tree at a fixed position so the sheet below is never
            // re-created while a DraggableScrollableController is attached.
            Positioned(
              left: 14,
              right: 14,
              top: bookingSheetOpen ? top + 64 : top + 156,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (_error case final error?)
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 340),
                      child: _MobileErrorBanner(
                        error,
                        onDismiss: _dismissDashboardError,
                      ),
                    ),
                  if (_locationHealth case final health?)
                    Padding(
                      padding: EdgeInsets.only(top: _error == null ? 0 : 8),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 340),
                        child: _LocationHintBanner(health),
                      ),
                    ),
                ],
              ),
            ),

            if (fixedActiveRideSheet)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: stageHeight * _kCommuterActiveTripSheet,
                child: _interceptMapPointers(
                  _buildFixedCommuterActiveTripSheet(
                    activeRide,
                    stageHeight: stageHeight,
                    theme: theme,
                  ),
                ),
              ),

            // ---- Booking sheet: away until asked for -----------------------
            if (!_choosingRider &&
                !_commuterFullMapView &&
                !fixedActiveRideSheet)
              Positioned.fill(
                key: const ValueKey('commuter-booking-sheet'),
                child: NotificationListener<DraggableScrollableNotification>(
                  onNotification: (notification) {
                    _syncBookingPanelFromDrag(notification.extent);
                    return false;
                  },
                  child: Builder(
                    builder: (context) {
                      final commuterFixedSize = !_bookingPanelOpen
                          ? _kSheetHidden
                          : splitBookingLayout
                          ? bookingSheetFraction
                          : riderPickedUp
                          ? _kCommuterActiveTripSheet
                          : activeRide == null
                          ? bookingSheetFraction
                          : _sheetAtFull
                          ? _kSheetFull
                          : _kSheetHalf;
                      return DraggableScrollableSheet(
                        controller: _sheetController,
                        initialChildSize: commuterFixedSize,
                        minChildSize: _role == 'CLB'
                            ? commuterFixedSize
                            : splitBookingLayout && _bookingPanelOpen
                            ? bookingSheetFraction
                            : _kSheetHidden,
                        maxChildSize: _role == 'CLB'
                            ? commuterFixedSize
                            : splitBookingLayout
                            ? bookingSheetFraction
                            : _kSheetFull,
                        snap: _role != 'CLB' && !splitBookingLayout,
                        snapSizes: _role == 'CLB' || splitBookingLayout
                            ? null
                            : riderPickedUp
                            ? const [
                                _kSheetPeek,
                                _kSheetHalf,
                                _kCommuterActiveTripSheet,
                                _kSheetFull,
                              ]
                            : const [_kSheetPeek, _kSheetHalf, _kSheetFull],
                        builder: (context, scrollController) {
                          return _buildBookingSheet(
                            theme,
                            scrollController,
                            activeRide,
                            pendingRequests,
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            // ---- Ride chat head --------------------------------------------
            // Last so the thread sits over the sheet once it is opened.
            if (!splitBookingLayout && !_commuterMapExpanded)
              ?_mapChatStage(context, stageHeight: stageHeight),

            // ---- The panel, put away ---------------------------------------
            // Last so it never shifts the slots above it: while the sheet is
            // hidden this pill is the only way back to the booking form.
            if (!_bookingPanelOpen &&
                !_choosingRider &&
                !_commuterFullMapView &&
                !fixedActiveRideSheet)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: _MobileSheetGrabber(onOpen: _expandBookingSheet),
                ),
              ),
            if (_choosingRider && _riderSelectionSheetOpen)
              _buildRiderSelectionSheet(stageHeight),
            if (activeRide == null && waitingRequest != null)
              Positioned.fill(
                key: ValueKey(
                  'commuter-waiting-overlay-${_intValue(waitingRequest['id'])}',
                ),
                child: _CommuterRequestWaitingPopup(
                  requestId: _intValue(waitingRequest['id']),
                  expiresAt: _requestExpiryAt(waitingRequest),
                  onExpired: () => unawaited(_refresh(silent: true)),
                  onCancel: () => unawaited(_cancelRequest(waitingRequest)),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildRiderSelectionSheet(double stageHeight) {
    final riders = _nearbyRidersForSelection();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Positioned(
      key: const ValueKey('commuter-rider-selection-sheet'),
      left: 0,
      right: 0,
      top: 0,
      bottom: 0,
      child: TweenAnimationBuilder<double>(
        key: const ValueKey('commuter-rider-selection-enter'),
        tween: Tween(begin: 0, end: 1),
        duration: reduceMotion
            ? Duration.zero
            : const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
        builder: (context, progress, child) => Opacity(
          opacity: reduceMotion ? 1 : progress,
          child: Transform.translate(
            offset: reduceMotion
                ? Offset.zero
                : Offset(0, stageHeight * 0.035 * (1 - progress)),
            child: Transform.scale(
              scale: reduceMotion ? 1 : (0.985 + (0.015 * progress)),
              alignment: Alignment.bottomCenter,
              child: child,
            ),
          ),
        ),
        child: Container(
          key: const ValueKey('commuter-rider-selection-surface'),
          decoration: BoxDecoration(
            color: _surfaceOf(context),
            border: Border(
              top: BorderSide(
                color: _hairlineOf(context).withValues(alpha: 0.55),
              ),
            ),
          ),
          child: SafeArea(
            top: true,
            bottom: true,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Riders Nearby',
                              style: TextStyle(
                                color: _inkOf(context),
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Compare ratings, vehicles, and distance',
                              style: TextStyle(
                                color: _mutedOf(context),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _MobileCountChip(
                        icon: Icons.people_alt_outlined,
                        label: '${_nearbyRiders.length}',
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        key: const ValueKey('commuter-close-rider-selection'),
                        tooltip: 'Back to Book a ride',
                        onPressed: _returnToCommuterBooking,
                        icon: Icon(
                          Icons.close_rounded,
                          color: _mutedOf(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _riderVehicleChoiceChip('All Riders', null),
                        for (final vehicleType in _nearbyRiderVehicleTypes) ...[
                          const SizedBox(width: 8),
                          _riderVehicleChoiceChip(
                            vehicleType == 'Car/Taxi'
                                ? 'Taxi / Car'
                                : vehicleType,
                            vehicleType,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: _nearbyRiderLoadInProgress && _nearbyRiders.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircularProgressIndicator(
                                  color: _accentOf(context),
                                  strokeWidth: 2.5,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Finding nearby Riders…',
                                  style: TextStyle(color: _mutedOf(context)),
                                ),
                              ],
                            ),
                          )
                        : riders.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _nearbyRiders.isEmpty
                                      ? Icons.radar_rounded
                                      : Icons.filter_alt_off_rounded,
                                  size: 32,
                                  color: _accentOf(context),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _nearbyRiders.isEmpty
                                      ? 'No active Riders nearby yet.'
                                      : 'No Riders for this vehicle type.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: _inkOf(context),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (_nearbyRiders.isEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Available Riders will appear here.',
                                    style: TextStyle(
                                      color: _mutedOf(context),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          )
                        : ListView(
                            key: const ValueKey('commuter-nearby-rider-list'),
                            padding: const EdgeInsets.only(top: 2, bottom: 4),
                            children: [
                              for (final rider in riders)
                                _commuterRiderChoice(
                                  rider,
                                  styleContext: context,
                                ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    key: const ValueKey('commuter-view-riders-in-map'),
                    onPressed: _showRiderSelectionMap,
                    icon: const Icon(Icons.map_outlined),
                    label: const Text('View riders in Map'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _accentOf(context),
                      side: BorderSide(
                        color: _accentOf(context).withValues(alpha: 0.38),
                      ),
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _riderVehicleChoiceChip(String label, String? vehicleType) {
    final selected = _riderVehicleFilter == vehicleType;
    return ChoiceChip(
      key: ValueKey(
        'commuter-rider-filter-${vehicleType?.toLowerCase().replaceAll('/', '-') ?? 'all'}',
      ),
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _riderVehicleFilter = vehicleType),
      labelStyle: TextStyle(
        color: selected ? _onAccentOf(context) : _inkOf(context),
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
      selectedColor: _accentOf(context),
      backgroundColor: _raisedOf(context),
      side: BorderSide(
        color: selected
            ? _accentOf(context)
            : _hairlineOf(context).withValues(alpha: 0.8),
      ),
      showCheckmark: false,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
  }

  Widget _buildCommuterTopTripPill(Map<String, dynamic> ride) {
    final status = ride['status'] as String? ?? '';
    final etaMinutes = _routeMeters == null
        ? null
        : _legMinutes(_routeMeters!).round();
    final etaClock = etaMinutes == null
        ? null
        : TimeOfDay.fromDateTime(
            DateTime.now().add(Duration(minutes: etaMinutes)),
          ).format(context);
    final label = switch (status) {
      'In Progress' => 'On trip',
      'Arriving' => 'Arriving',
      'Accepted' => 'On the way',
      'Scheduled' => 'Scheduled',
      _ => status,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: _surfaceOf(context),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _hairlineOf(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Color(0xFF22C55E),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 7),
          Text(
            label,
            style: TextStyle(
              color: _inkOf(context),
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (etaClock != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Container(
                width: 1,
                height: 12,
                color: _hairlineOf(context),
              ),
            ),
            Text(
              'Arrive $etaClock',
              style: TextStyle(
                color: _mutedOf(context),
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFixedCommuterActiveTripSheet(
    Map<String, dynamic> ride, {
    required double stageHeight,
    required ThemeData theme,
  }) {
    final compact = stageHeight < 600;
    final bookingTheme = appThemeWithAccent(
      _accentOf(context),
      theme.brightness,
    );
    return Theme(
      data: bookingTheme,
      child: Container(
        key: const ValueKey('commuter-active-trip-sheet'),
        clipBehavior: Clip.hardEdge,
        decoration: _commuterSheetDecoration(
          context,
          full: false,
          roundedTop: true,
        ),
        child: SingleChildScrollView(
          key: const ValueKey('commuter-active-trip-cancel-scroll'),
          padding: EdgeInsets.fromLTRB(
            16,
            compact ? 4 : 8,
            16,
            10 + MediaQuery.of(context).padding.bottom,
          ),
          physics: const ClampingScrollPhysics(),
          child: _buildLiveCommuterActiveRide(ride),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // BOOKING SHEET
  // ---------------------------------------------------------------------------
  Widget _buildBookingSheet(
    ThemeData theme,
    ScrollController controller,
    Map<String, dynamic>? activeRide,
    List<Map<String, dynamic>> pendingRequests,
  ) {
    final splitLayout =
        _commuterFullMapView &&
        !_commuterMapExpanded &&
        _destination != null &&
        activeRide == null &&
        !_choosingRider;
    final topPad = _sheetAtFull ? MediaQuery.of(context).padding.top + 8 : 8.0;
    final bottomPad = 20 + MediaQuery.of(context).padding.bottom;
    final inProgressTrip = activeRide?['status'] == 'In Progress';
    final sheetExpanded =
        (activeRide != null && _bookingPanelOpen) ||
        _sheetAtFull ||
        (_sheetController.isAttached &&
            _sheetController.size >= _kSheetFull - 0.01);
    final bookingTheme = appThemeWithAccent(
      _accentOf(context),
      theme.brightness,
    );
    return Theme(
      data: bookingTheme,
      child: Builder(
        builder: (bookingContext) => _interceptMapPointers(
          Container(
            key: activeRide == null
                ? const ValueKey('commuter-booking-sheet-surface')
                : const ValueKey('commuter-active-trip-sheet'),
            decoration: _commuterSheetDecoration(
              bookingContext,
              full: activeRide != null && sheetExpanded,
              boxed: false,
              roundedTop: true,
              isBookingForm: activeRide == null,
            ),
            child: activeRide == null
                ? _buildCommuterRideBookingForm(
                    bookingContext,
                    controller,
                    pendingRequests,
                  )
                : ListView(
                    controller: controller,
                    padding: EdgeInsets.fromLTRB(16, topPad, 16, bottomPad),
                    children: [
                      _commuterBookingSheetHeader(
                        expanded: _bookingPanelOpen,
                        pendingRequestCount: pendingRequests.length,
                        showToggle: !splitLayout,
                        activeRide: activeRide,
                        minimalActiveTrip: inProgressTrip,
                      ),
                      // The strip cross-fades into the booking form instead of snapping.
                      if (!_commuterFullMapView || splitLayout)
                        _SheetBodySwitch(
                          expanded: _bookingPanelOpen,
                          collapsed: _commuterCollapsedSummary(
                            activeRide,
                            pendingRequests,
                          ),
                          body: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(height: 4),
                              KeyedSubtree(
                                key: const ValueKey(
                                  'commuter-active-trip-sheet-content',
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _buildActiveRide(
                                      activeRide,
                                      rider: false,
                                      showCancel: false,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildCommuterRideBookingForm(
    BuildContext sheetContext,
    ScrollController controller,
    List<Map<String, dynamic>> pendingRequests,
  ) {
    final selectedRider = _selectedRider;
    final bookingAction = _commuterBookingAction;
    final bottomPad = 10 + MediaQuery.of(sheetContext).padding.bottom;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _commuterBookingModeToggle(sheetContext),
                const SizedBox(height: 12),
                KeyedSubtree(
                  key: const ValueKey('commuter-journey-card'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _commuterPickupField(),
                      const SizedBox(height: 10),
                      _commuterDestinationField(),
                      const SizedBox(height: 8),
                      _commuterDateField(sheetContext),
                      const SizedBox(height: 10),
                      _commuterRideTypeToggle(sheetContext),
                    ],
                  ),
                ),
                if (selectedRider != null) ...[
                  const SizedBox(height: 10),
                  _selectedRiderCard(selectedRider),
                ],
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(18, 6, 18, bottomPad),
          child: _commuterPrimaryBookingButton(
            sheetContext,
            bookingAction: bookingAction,
            selectedRider: selectedRider,
            locked: pendingRequests.isNotEmpty && selectedRider == null,
          ),
        ),
      ],
    );
  }

  BoxDecoration _commuterSheetDecoration(
    BuildContext context, {
    required bool full,
    bool boxed = false,
    bool roundedTop = false,
    bool isBookingForm = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetColor = isBookingForm
        ? (isDark ? _surfaceOf(context) : Colors.white)
        : _surfaceOf(context);
    return BoxDecoration(
      color: sheetColor,
      borderRadius: full && !roundedTop
          ? BorderRadius.zero
          : const BorderRadius.vertical(top: Radius.circular(24)),
      border: isBookingForm
          ? null
          : boxed
          ? Border.all(color: _hairlineOf(context).withValues(alpha: 0.7))
          : Border(
              top: BorderSide(
                color: _hairlineOf(context).withValues(alpha: 0.7),
              ),
            ),
      boxShadow: full
          ? null
          : [
              BoxShadow(
                color: isBookingForm
                    ? Colors.black.withValues(alpha: isDark ? 0.28 : 0.08)
                    : _loOf(context).withValues(alpha: 0.08),
                blurRadius: isBookingForm ? 18 : 14,
                offset: Offset(0, isBookingForm ? -4 : -3),
              ),
            ],
    );
  }

  Widget _commuterBookingSheetHeader({
    required bool expanded,
    required int pendingRequestCount,
    required bool showToggle,
    bool minimalActiveTrip = false,
    bool compact = false,
    Map<String, dynamic>? activeRide,
    VoidCallback? onViewFullMap,
    VoidCallback? onReturnToBooking,
  }) => Column(
    key: activeRide != null
        ? ValueKey(
            expanded
                ? 'commuter-active-trip-sheet-expanded'
                : 'commuter-active-trip-sheet-collapsed',
          )
        : null,
    children: [
      Center(
        child: Container(
          width: 34,
          height: 4,
          decoration: BoxDecoration(
            color: _mutedOf(context).withValues(alpha: 0.42),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
      SizedBox(height: compact ? 2 : 4),
      Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: showToggle ? _toggleCommuterBookingHeight : null,
          child: SizedBox(
            height: minimalActiveTrip
                ? 44
                : compact
                ? 38
                : 48,
            child: Row(
              children: [
                if (!minimalActiveTrip)
                  Expanded(
                    child: Text(
                      _activeRides.isNotEmpty
                          ? 'Current ride'
                          : _tr(widget.locale, 'book_a_ride'),
                      style: TextStyle(
                        color: _inkOf(context),
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                if (minimalActiveTrip) const Spacer(),
                if (pendingRequestCount > 0) ...[
                  _MobileCountChip(
                    icon: Icons.hourglass_top,
                    label: '$pendingRequestCount',
                  ),
                  const SizedBox(width: 4),
                ],
                if (onViewFullMap != null)
                  Tooltip(
                    message: 'View full map',
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: IconButton(
                        key: const ValueKey('commuter-view-full-map'),
                        onPressed: onViewFullMap,
                        color: _accentOf(context),
                        padding: EdgeInsets.zero,
                        iconSize: 20,
                        icon: const Icon(Icons.fullscreen_rounded),
                      ),
                    ),
                  )
                else if (onReturnToBooking != null)
                  TextButton.icon(
                    key: const ValueKey('commuter-return-to-booking'),
                    onPressed: onReturnToBooking,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 20,
                    ),
                    label: const Text('Back to booking'),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                    ),
                  )
                else if (showToggle)
                  Tooltip(
                    message: expanded ? 'Hide panel' : 'Show panel',
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Center(
                        child: AnimatedRotation(
                          turns: expanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          child: Icon(
                            Icons.keyboard_arrow_up_rounded,
                            color: _mutedOf(context),
                            size: 25,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ],
  );

  Widget _commuterRiderMetadata(Map<String, dynamic> rider) {
    final vehicle = rider['vehicle'];
    final vehicleType = vehicle is Map<String, dynamic>
        ? vehicle['type'] as String?
        : null;
    final distance = rider['distance_meters'];
    final pickupEta = _commuterPickupEta(rider);
    final labels = <String>[
      if (vehicleType != null && vehicleType.isNotEmpty) vehicleType,
      if (distance != null) '${_formatDistance(distance)} away',
      if (pickupEta != null) 'About $pickupEta away',
    ];
    if (labels.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(5, 6, 5, 0),
      child: Row(
        children: [
          Icon(
            vehicleType == null
                ? Icons.near_me_outlined
                : _riderVehicleIcon(rider),
            size: 15,
            color: _accentOf(context),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              labels.join('  ·  '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _mutedOf(context),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String? _commuterPickupEta(Map<String, dynamic> rider) {
    final distance = _doubleValue(rider['distance_meters']);
    if (distance <= 0) return null;
    final vehicle = rider['vehicle'];
    final vehicleType = vehicle is Map<String, dynamic>
        ? vehicle['type'] as String?
        : null;
    return _etaTextForLeg(distance * _kRoadFactor, vehicleType);
  }

  String? _commuterRiderRating(Map<String, dynamic> rider) {
    return _commuterRiderRatingValue(rider)?.toStringAsFixed(1);
  }

  double? _commuterRiderRatingValue(Map<String, dynamic> rider) {
    final cached = _nearbyRiderRatings[_intValue(rider['id'])];
    final rating = double.tryParse(
      '${rider['rating_average'] ?? rider['average_rating'] ?? cached?['rating_average'] ?? cached?['average_rating'] ?? ''}',
    );
    if (rating == null || !rating.isFinite || rating < 0 || rating > 5) {
      return null;
    }
    return rating;
  }

  /// One line under the collapsed header so the map view still answers
  /// "what happens if I tap this?" without a second gesture.
  Widget _commuterCollapsedSummary(
    Map<String, dynamic>? activeRide,
    List<Map<String, dynamic>> pendingRequests,
  ) {
    final String text;
    final IconData icon;
    if (activeRide != null) {
      text = _commuterInstruction;
      icon = Icons.local_taxi;
    } else if (_destination != null && _selectedRiderId != null) {
      text = 'Drop-off set · Rider selected';
      icon = Icons.check_circle_outline;
    } else if (_destination != null) {
      text = 'Choose a Rider, then request';
      icon = Icons.two_wheeler;
    } else if (pendingRequests.isNotEmpty) {
      text = '${pendingRequests.length} request open';
      icon = Icons.hourglass_top;
    } else {
      text = 'Search a drop-off to start';
      icon = Icons.search;
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 2, 2, 0),
      child: Row(
        children: [
          Icon(icon, size: 16, color: _accentOf(context)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                color: _mutedOf(context),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveCommuterActiveRide(Map<String, dynamic> ride) {
    final details = _activeRideDetails ?? const <String, dynamic>{};
    final status = ride['status'] as String? ?? '';
    final inTrip = status == 'In Progress';
    final canCancel = const {
      'Scheduled',
      'Accepted',
      'Arriving',
      'In Progress',
    }.contains(status);
    final scheduledPickup = _parseUtcTimestamp(
      ride['scheduled_pickup_at'] ?? details['scheduled_pickup_at'],
    );
    final pickupLabel = details['pickup_label'] is String
        ? details['pickup_label'] as String
        : _tr(widget.locale, 'your_current_location');
    final destinationLabel = details['destination_label'] is String
        ? details['destination_label'] as String
        : _tr(widget.locale, 'where_are_you_going');
    final destinationShort = destinationLabel.split(',').first.trim();
    final name = [details['rider_first_name'], details['rider_last_name']]
        .whereType<String>()
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .join(' ');
    final riderName = name.isEmpty
        ? _tr(widget.locale, 'assigned_rider')
        : name;
    final vehicleSummary =
        [
              details['color'],
              details['make'],
              details['model'],
              details['plate_number'],
            ]
            .whereType<String>()
            .map((part) => part.trim())
            .where((part) => part.isNotEmpty)
            .join(' · ');
    final etaMinutes = _routeMeters == null ? null : _legMinutes(_routeMeters!);
    final etaClock = etaMinutes == null
        ? null
        : TimeOfDay.fromDateTime(
            DateTime.now().add(Duration(minutes: etaMinutes.round())),
          ).format(context);
    final distanceKm = _routeMeters == null
        ? null
        : '${(_routeMeters! / 1000.0).toStringAsFixed(1)} km left';

    String? riderPhone;
    for (final source in <Object?>[details, details['rider']]) {
      if (source is! Map) continue;
      for (final field in const [
        'phone',
        'phone_number',
        'mobile',
        'mobile_number',
        'rider_phone',
      ]) {
        final value = source[field];
        if (value is String &&
            value.trim().replaceAll(RegExp(r'[^0-9]'), '').length >= 7) {
          riderPhone = value.trim();
          break;
        }
      }
      if (riderPhone != null) break;
    }

    final statusLabel = switch (status) {
      'Scheduled' =>
        'Scheduled · ${scheduledPickup == null ? 'soon' : _formatScheduledPickup(scheduledPickup)}',
      'Accepted' => _tr(widget.locale, 'rider_on_the_way'),
      'Arriving' => _tr(widget.locale, 'rider_nearby'),
      'In Progress' => _tr(widget.locale, 'trip_in_progress'),
      _ => status,
    };
    final heading = switch (status) {
      'In Progress' => 'Heading to $destinationShort',
      'Arriving' => 'Rider arriving soon',
      'Accepted' => 'Rider on the way',
      'Scheduled' => 'Scheduled trip',
      _ => statusLabel,
    };
    final photo = _photoUrl(details['rider_photo_path']);
    final ink = _inkOf(context);
    final muted = _mutedOf(context);
    final hairline = _hairlineOf(context);

    return Column(
      key: const ValueKey('commuter-trip-progress-card'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 38,
            height: 4,
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: muted.withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    heading,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ink,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    distanceKm ?? statusLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: muted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (etaClock != null || etaMinutes != null) ...[
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF111315),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      etaClock ?? '$etaMinutes min',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      inTrip ? 'Arrival' : 'ETA',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.68),
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: _raisedOf(context),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: hairline),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: _tintOf(context, _accentOf(context)),
                foregroundImage: photo == null ? null : NetworkImage(photo),
                onForegroundImageError: photo == null ? null : (_, _) {},
                child: Icon(
                  Icons.person_outline_rounded,
                  size: 20,
                  color: _accentOf(context),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      riderName,
                      key: const ValueKey('commuter-trip-rider-name'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (vehicleSummary.isNotEmpty)
                      Text(
                        vehicleSummary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: muted,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                key: const ValueKey('commuter-trip-call'),
                tooltip: _tr(
                  widget.locale,
                  riderPhone == null ? 'call_unavailable' : 'call_rider',
                ),
                onPressed: riderPhone == null
                    ? null
                    : () => unawaited(_callCommuterRider(riderPhone!)),
                constraints: const BoxConstraints.tightFor(
                  width: 38,
                  height: 38,
                ),
                padding: EdgeInsets.zero,
                style: IconButton.styleFrom(
                  foregroundColor: _accentOf(context),
                  backgroundColor: _tintOf(context, _accentOf(context)),
                ),
                icon: const Icon(Icons.call_rounded, size: 18),
              ),
              const SizedBox(width: 6),
              IconButton.filledTonal(
                key: const ValueKey('commuter-trip-chat'),
                tooltip: _tr(widget.locale, 'chat'),
                onPressed: () => _selectTab(_kNavMessages),
                constraints: const BoxConstraints.tightFor(
                  width: 38,
                  height: 38,
                ),
                padding: EdgeInsets.zero,
                style: IconButton.styleFrom(
                  foregroundColor: _accentOf(context),
                  backgroundColor: _tintOf(context, _accentOf(context)),
                ),
                icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: ink, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                pickupLabel,
                key: const ValueKey('commuter-active-trip-pickup'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: ink,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(
              Icons.location_on_rounded,
              size: 12,
              color: Color(0xFF22C55E),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                destinationLabel,
                key: const ValueKey('commuter-active-trip-destination'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: ink,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const ValueKey('commuter-share-trip-status'),
                onPressed: () => _shareCommuterTripStatus(
                  ride: ride,
                  statusLabel: statusLabel,
                  pickupLabel: pickupLabel,
                  destinationLabel: destinationLabel,
                  etaMinutes: etaMinutes == null ? null : '$etaMinutes',
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(40),
                  foregroundColor: ink,
                  side: BorderSide(color: hairline),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.ios_share_rounded, size: 16),
                label: Text(
                  _tr(widget.locale, 'share_trip_status'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                key: const ValueKey('commuter-trip-safety'),
                onPressed: _showCommuterSafetyOptions,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(40),
                  foregroundColor: Theme.of(context).colorScheme.error,
                  side: BorderSide(
                    color: Theme.of(context).colorScheme.error
                        .withValues(alpha: 0.45),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.shield_outlined, size: 16),
                label: Text(
                  _tr(widget.locale, 'safety'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
        if (canCancel) ...[
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 42,
            child: OutlinedButton.icon(
              key: const ValueKey('commuter-active-trip-cancel'),
              onPressed: _busy ? null : () => _confirmRideCancel(ride),
              style: OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
                side: BorderSide(
                  color: Theme.of(context).colorScheme.error
                      .withValues(alpha: 0.55),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                backgroundColor: Theme.of(context).colorScheme.error
                    .withValues(alpha: 0.08),
              ),
              icon: const Icon(Icons.close, size: 17),
              label: const Text(
                'Cancel ride',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCommuterActiveRide(Map<String, dynamic> ride) {
    final details = _activeRideDetails ?? const <String, dynamic>{};
    final status = ride['status'] as String? ?? '';
    final inTrip = status == 'In Progress';
    final canCancel =
        status == 'Scheduled' ||
        status == 'Accepted' ||
        status == 'Arriving' ||
        status == 'In Progress';
    final pickupLabel = details['pickup_label'] is String
        ? details['pickup_label'] as String
        : _tr(widget.locale, 'your_current_location');
    final destinationLabel = details['destination_label'] is String
        ? details['destination_label'] as String
        : _tr(widget.locale, 'where_are_you_going');
    final riderName = [details['rider_first_name'], details['rider_last_name']]
        .whereType<String>()
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .join(' ');
    final name = riderName.isEmpty
        ? _tr(widget.locale, 'assigned_rider')
        : riderName;
    final vehicleSummary =
        [
              details['vehicle_type'],
              details['color'],
              details['make'],
              details['model'],
              details['plate_number'],
            ]
            .whereType<String>()
            .map((part) => part.trim())
            .where((part) => part.isNotEmpty)
            .join(' · ');
    final etaMinutes = _routeMeters == null
        ? null
        : _etaText(_legMinutes(_routeMeters!));
    String? riderPhone;
    for (final source in <Object?>[details, details['rider']]) {
      if (source is! Map) continue;
      for (final field in const [
        'phone',
        'phone_number',
        'mobile',
        'mobile_number',
        'rider_phone',
      ]) {
        final candidate = source[field];
        if (candidate is String && candidate.trim().isNotEmpty) {
          final normalized = candidate.trim();
          if (normalized.replaceAll(RegExp(r'[^0-9]'), '').length >= 7) {
            riderPhone = normalized;
            break;
          }
        }
      }
      if (riderPhone != null) break;
    }
    DateTime? pickedUpAt;
    for (final value in <Object?>[
      details['picked_up_at'],
      details['pickup_time'],
      details['started_at'],
      ride['picked_up_at'],
      ride['pickup_time'],
      ride['started_at'],
    ]) {
      if (value is String) {
        pickedUpAt = DateTime.tryParse(value);
        if (pickedUpAt != null) break;
      }
    }
    final pickupTimeLabel = pickedUpAt == null
        ? null
        : TimeOfDay.fromDateTime(pickedUpAt.toLocal()).format(context);
    final statusLabel = switch (status) {
      'Accepted' => _tr(widget.locale, 'rider_on_the_way'),
      'Arriving' => _tr(widget.locale, 'rider_nearby'),
      'In Progress' => _tr(widget.locale, 'trip_in_progress'),
      _ => status,
    };
    final arrivalCaption = inTrip
        ? _tr(widget.locale, 'arrival')
        : _tr(widget.locale, 'pickup');
    final dropoffCaption = inTrip
        ? [
            _tr(widget.locale, 'on_the_way'),
            if (etaMinutes != null)
              _tr(widget.locale, 'eta_minutes', {'minutes': etaMinutes}),
          ].join(' · ')
        : _tr(widget.locale, 'destination');
    final photo = _photoUrl(details['rider_photo_path']);

    return Column(
      key: const ValueKey('commuter-trip-progress-card'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (inTrip) ...[
          Semantics(
            key: const ValueKey('commuter-trip-step-progress'),
            label:
                '${_tr(widget.locale, 'picked_up')} · '
                '${_tr(widget.locale, 'on_the_way')} · '
                '${_tr(widget.locale, 'destination')}',
            child: Row(
              children: [
                for (var index = 0; index < 3; index++) ...[
                  if (index > 0) const SizedBox(width: 5),
                  Expanded(
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: index < 2
                            ? _accentOf(context)
                            : _hairlineOf(context),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    inTrip ? _tr(widget.locale, 'almost_there') : statusLabel,
                    key: const ValueKey('commuter-trip-headline'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _inkOf(context),
                      fontSize: 21,
                      height: 1.15,
                      letterSpacing: -0.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${_tr(widget.locale, 'destination')}: $destinationLabel',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _mutedOf(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              constraints: const BoxConstraints(minWidth: 76),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: _inkOf(context),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    arrivalCaption,
                    style: TextStyle(
                      color: _surfaceOf(context).withValues(alpha: 0.72),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    etaMinutes == null
                        ? '—'
                        : _tr(widget.locale, 'eta_minutes', {
                            'minutes': etaMinutes,
                          }),
                    key: const ValueKey('commuter-trip-eta'),
                    style: TextStyle(
                      color: _surfaceOf(context),
                      fontSize: 17,
                      height: 1.1,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: _tintOf(context, _accentOf(context)),
              foregroundImage: photo == null ? null : NetworkImage(photo),
              onForegroundImageError: photo == null ? null : (_, _) {},
              child: Icon(
                Icons.person_outline_rounded,
                color: _accentOf(context),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    key: const ValueKey('commuter-trip-rider-name'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _inkOf(context),
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (vehicleSummary.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      vehicleSummary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _mutedOf(context),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 5),
            IconButton.filledTonal(
              key: const ValueKey('commuter-trip-call'),
              tooltip: _tr(
                widget.locale,
                riderPhone == null ? 'call_unavailable' : 'call_rider',
              ),
              onPressed: riderPhone == null
                  ? null
                  : () => unawaited(_callCommuterRider(riderPhone!)),
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.standard,
              style: IconButton.styleFrom(
                minimumSize: const Size.square(44),
                fixedSize: const Size.square(44),
                foregroundColor: _accentOf(context),
                backgroundColor: _tintOf(context, _accentOf(context)),
                disabledForegroundColor: _mutedOf(context),
                disabledBackgroundColor: _raisedOf(context),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(Icons.call_rounded, size: 19),
            ),
            const SizedBox(width: 3),
            IconButton.filledTonal(
              key: const ValueKey('commuter-trip-chat'),
              tooltip: _tr(widget.locale, 'chat'),
              onPressed: () => _selectTab(_kNavMessages),
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.standard,
              style: IconButton.styleFrom(
                minimumSize: const Size.square(44),
                fixedSize: const Size.square(44),
                foregroundColor: _accentOf(context),
                backgroundColor: _tintOf(context, _accentOf(context)),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(Icons.chat_bubble_outline_rounded, size: 19),
            ),
          ],
        ),
        const SizedBox(height: 9),
        _commuterTripTimelinePoint(
          icon: inTrip ? Icons.check_rounded : Icons.trip_origin_rounded,
          label: pickupLabel,
          caption: inTrip
              ? [
                  _tr(widget.locale, 'picked_up'),
                  if (pickupTimeLabel != null) pickupTimeLabel,
                ].join(' · ')
              : _tr(widget.locale, 'pickup_point'),
          complete: inTrip,
          current: !inTrip,
        ),
        Padding(
          padding: const EdgeInsets.only(left: 10, top: 2, bottom: 2),
          child: Container(
            width: 2,
            height: 12,
            color: inTrip
                ? _accentOf(context).withValues(alpha: 0.48)
                : _hairlineOf(context),
          ),
        ),
        _commuterTripTimelinePoint(
          icon: Icons.flag_rounded,
          label: destinationLabel,
          caption: dropoffCaption,
          complete: false,
          current: inTrip,
        ),
        const SizedBox(height: 9),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const ValueKey('commuter-share-trip-status'),
                onPressed: () => _shareCommuterTripStatus(
                  ride: ride,
                  statusLabel: statusLabel,
                  pickupLabel: pickupLabel,
                  destinationLabel: destinationLabel,
                  etaMinutes: etaMinutes,
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                  foregroundColor: _inkOf(context),
                  side: BorderSide(color: _hairlineOf(context)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                icon: const Icon(Icons.ios_share_rounded, size: 18),
                label: Text(
                  _tr(widget.locale, 'share_trip_status'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                key: const ValueKey('commuter-trip-safety'),
                onPressed: _showCommuterSafetyOptions,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                  foregroundColor: Theme.of(context).colorScheme.error,
                  side: BorderSide(
                    color: Theme.of(context).colorScheme.error
                        .withValues(alpha: 0.45),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                icon: const Icon(Icons.shield_outlined, size: 18),
                label: Text(
                  _tr(widget.locale, 'safety'),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
        if (canCancel) ...[
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              key: const ValueKey('commuter-active-trip-cancel'),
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
              label: const Text(
                'Cancel ride',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _callCommuterRider(String phone) async {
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

  Widget _commuterTripTimelinePoint({
    required IconData icon,
    required String label,
    required String caption,
    required bool complete,
    required bool current,
  }) {
    final color = complete || current ? _accentOf(context) : _mutedOf(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: complete ? _accentOf(context) : Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(
              color: complete || current
                  ? _accentOf(context)
                  : _hairlineOf(context),
              width: current ? 2 : 1.5,
            ),
          ),
          child: Icon(
            complete ? Icons.check_rounded : icon,
            size: complete ? 14 : 12,
            color: complete ? _onAccentOf(context) : color,
          ),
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
                  color: _inkOf(context),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                caption,
                style: TextStyle(
                  color: current ? _accentOf(context) : _mutedOf(context),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _shareCommuterTripStatus({
    required Map<String, dynamic> ride,
    required String statusLabel,
    required String pickupLabel,
    required String destinationLabel,
    required String? etaMinutes,
  }) async {
    final summary = [
      _tr(widget.locale, 'ride_number', {'id': '${ride['id'] ?? ''}'}),
      statusLabel,
      '${_tr(widget.locale, 'pickup')}: $pickupLabel',
      '${_tr(widget.locale, 'destination')}: $destinationLabel',
      if (etaMinutes != null)
        '${_tr(widget.locale, 'arrival')}: ${_tr(widget.locale, 'eta_minutes', {'minutes': etaMinutes})}',
    ].join('\n');
    await Clipboard.setData(ClipboardData(text: summary));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_tr(widget.locale, 'trip_status_copied'))),
    );
  }

  void _showCommuterSafetyOptions() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: Container(
          decoration: BoxDecoration(
            color: _surfaceOf(sheetContext),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          ),
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: _mutedOf(sheetContext).withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                _tr(widget.locale, 'safety_title'),
                style: TextStyle(
                  color: _inkOf(sheetContext),
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _tr(widget.locale, 'safety_support_body'),
                style: TextStyle(color: _mutedOf(sheetContext), height: 1.4),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () async {
                    Navigator.of(sheetContext).pop();
                    final opened = await launchUrl(
                      Uri(scheme: 'tel', path: '911'),
                    );
                    if (!opened && mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            _tr(widget.locale, 'emergency_call_unavailable'),
                          ),
                        ),
                      );
                    }
                  },
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    backgroundColor: Theme.of(sheetContext).colorScheme.error,
                    foregroundColor: Theme.of(sheetContext).colorScheme.onError,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  icon: const Icon(Icons.call_rounded),
                  label: Text(
                    _tr(widget.locale, 'call_emergency_services'),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  ({
    bool isDark,
    Color fieldFill,
    Color primaryInk,
    Color hintInk,
    Color primaryBlue,
    Color activePillFill,
    Color activePillInk,
  })
  _commuterBookingPalette(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return (
      isDark: isDark,
      fieldFill: isDark ? _raisedOf(context) : const Color(0xFFF3F4F6),
      primaryInk: isDark ? _inkOf(context) : const Color(0xFF111827),
      hintInk: isDark ? _mutedOf(context) : const Color(0xFF6B7280),
      primaryBlue: isDark ? const Color(0xFF2835E8) : const Color(0xFF1D24CA),
      activePillFill: isDark ? Colors.white : const Color(0xFF0B0B0D),
      activePillInk: isDark ? const Color(0xFF111827) : Colors.white,
    );
  }

  Widget _commuterBookingModeToggle(BuildContext context) {
    final palette = _commuterBookingPalette(context);
    final isScheduled = _commuterScheduleModeSelected;
    Widget modePill({
      required Key key,
      required String label,
      required bool active,
      required VoidCallback? onTap,
    }) {
      return Expanded(
        child: Material(
          color: active ? palette.activePillFill : palette.fieldFill,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            key: key,
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: SizedBox(
              height: 42,
              child: Center(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: active ? palette.activePillInk : palette.primaryInk,
                    fontSize: 14.5,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        modePill(
          key: const ValueKey('commuter-mode-go-now'),
          label: 'Go now',
          active: !isScheduled,
          onTap: _busy
              ? null
              : () => setState(() => _commuterScheduleModeSelected = false),
        ),
        const SizedBox(width: 12),
        modePill(
          key: const ValueKey('commuter-mode-schedule'),
          label: 'Schedule',
          active: isScheduled,
          onTap: _busy
              ? null
              : () {
                  if (_scheduledPickupAt != null) {
                    setState(() => _commuterScheduleModeSelected = true);
                  } else {
                    unawaited(_openSchedulePicker());
                  }
                },
        ),
      ],
    );
  }

  Widget _commuterRideTypeToggle(BuildContext context) {
    final palette = _commuterBookingPalette(context);
    final isGroupRide = _commuterGroupRideSelected;
    final activeFill = palette.isDark
        ? const Color(0xFF2835E8).withValues(alpha: 0.28)
        : const Color(0xFFCED2FF);
    final activeBorder = palette.isDark
        ? const Color(0xFF7C83FF)
        : const Color(0xFF5356E0);
    final activeInk = palette.isDark ? Colors.white : const Color(0xFF1E1B4B);

    Widget typePill({
      required Key key,
      required IconData icon,
      required String label,
      required bool active,
      required VoidCallback? onTap,
    }) {
      return Expanded(
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            key: key,
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: active ? activeFill : palette.fieldFill,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: active ? activeBorder : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 19,
                    color: active ? activeInk : palette.primaryInk,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: active ? activeInk : palette.primaryInk,
                        fontSize: 14,
                        fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                        letterSpacing: -0.1,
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

    return Row(
      key: const ValueKey('commuter-ride-type-toggle'),
      children: [
        typePill(
          key: const ValueKey('commuter-ride-type-group'),
          icon: Icons.groups_outlined,
          label: 'Group Ride',
          active: isGroupRide,
          onTap: _busy
              ? null
              : () => setState(() => _commuterGroupRideSelected = true),
        ),
        const SizedBox(width: 12),
        typePill(
          key: const ValueKey('commuter-ride-type-single'),
          icon: Icons.person_outline_rounded,
          label: 'Single Ride',
          active: !isGroupRide,
          onTap: _busy
              ? null
              : () => setState(() => _commuterGroupRideSelected = false),
        ),
      ],
    );
  }

  Widget _commuterPickupField() {
    final palette = _commuterBookingPalette(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ListenableBuilder(
          listenable: _commuterPickupFocusNode,
          builder: (context, child) => Container(
            constraints: const BoxConstraints(minHeight: 45),
            padding: const EdgeInsets.only(left: 14, right: 6),
            decoration: BoxDecoration(
              color: palette.fieldFill,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _commuterPickupFocusNode.hasFocus
                    ? palette.primaryBlue
                    : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: child,
          ),
          child: Row(
            children: [
              Icon(
                Icons.near_me_outlined,
                size: 20,
                color: palette.primaryInk,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  key: const ValueKey('commuter-pickup-search'),
                  controller: _commuterPickupController,
                  focusNode: _commuterPickupFocusNode,
                  onChanged: _onCommuterPickupQueryChanged,
                  textAlignVertical: TextAlignVertical.center,
                  textInputAction: TextInputAction.search,
                  style: TextStyle(
                    color: palette.primaryInk,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  cursorColor: palette.primaryBlue,
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    hintText: _currentLocation == null
                        ? 'Search pickup location'
                        : _tr(widget.locale, 'your_current_location'),
                    hintStyle: TextStyle(
                      color: _currentLocation == null
                          ? palette.hintInk
                          : palette.primaryInk,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              if (_commuterPickupController.text.isNotEmpty &&
                  _commuterPickupFocusNode.hasFocus)
                IconButton(
                  key: const ValueKey('commuter-clear-pickup'),
                  tooltip: 'Clear pickup',
                  visualDensity: VisualDensity.compact,
                  onPressed: _clearCommuterPickup,
                  icon: Icon(Icons.close, color: palette.hintInk, size: 18),
                ),
              IconButton(
                tooltip: 'Update pickup location',
                visualDensity: VisualDensity.compact,
                onPressed: () => unawaited(_relocate()),
                icon: Icon(
                  Icons.gps_fixed_rounded,
                  size: 20,
                  color: palette.primaryInk,
                ),
              ),
            ],
          ),
        ),
        if (_searchingCommuterPickup) ...[
          const SizedBox(height: 6),
          LinearProgressIndicator(
            minHeight: 2,
            color: palette.primaryBlue,
            backgroundColor: palette.fieldFill,
          ),
        ],
        for (final place in _commuterPickupSuggestions.take(3))
          InkWell(
            key: ValueKey('commuter-pickup-suggestion-${place['label']}'),
            onTap: () => _chooseCommuterPickup(place),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Row(
                children: [
                  Icon(
                    Icons.place_outlined,
                    size: 18,
                    color: palette.primaryBlue,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      place['label'] as String? ?? 'Pickup location',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.primaryInk,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _commuterFloatingJourneyCard({
    required bool showFields,
    required Map<String, dynamic>? activeRide,
    required List<Map<String, dynamic>> pendingRequests,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showFields) ...[
          Row(
            children: [
              Expanded(
                child: Container(
                  key: const ValueKey('commuter-floating-pickup-field-frame'),
                  height: 48,
                  decoration: BoxDecoration(
                    color: _recessOf(context),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: _commuterPickupFocusNode.hasFocus
                          ? _accentOf(context)
                          : _hairlineOf(context),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        Icon(
                          Icons.near_me_outlined,
                          size: 18,
                          color: _accentOf(context),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            key: const ValueKey('commuter-pickup-search'),
                            controller: _commuterPickupController,
                            focusNode: _commuterPickupFocusNode,
                            onChanged: _onCommuterPickupQueryChanged,
                            textAlignVertical: TextAlignVertical.center,
                            textInputAction: TextInputAction.search,
                            style: TextStyle(
                              color: _inkOf(context),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                            cursorColor: _accentOf(context),
                            decoration: InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              filled: false,
                              hintText: _currentLocation == null
                                  ? 'Search pickup location'
                                  : _tr(widget.locale, 'your_current_location'),
                              hintStyle: TextStyle(
                                color: _currentLocation == null
                                    ? _mutedOf(context)
                                    : _inkOf(context),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                        if (_commuterPickupController.text.isNotEmpty)
                          IconButton(
                            key: const ValueKey('commuter-clear-pickup'),
                            tooltip: 'Clear pickup',
                            visualDensity: VisualDensity.compact,
                            onPressed: _clearCommuterPickup,
                            icon: Icon(
                              Icons.close,
                              color: _mutedOf(context),
                              size: 18,
                            ),
                          ),
                        IconButton(
                          tooltip: 'Update pickup location',
                          visualDensity: VisualDensity.compact,
                          onPressed: () => unawaited(_relocate()),
                          icon: Icon(
                            Icons.gps_fixed_rounded,
                            size: 17,
                            color: _mutedOf(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_searchingCommuterPickup)
            LinearProgressIndicator(
              minHeight: 2,
              color: _accentOf(context),
              backgroundColor: _raisedOf(context),
            ),
          for (final place in _commuterPickupSuggestions.take(3))
            InkWell(
              key: ValueKey('commuter-pickup-suggestion-${place['label']}'),
              onTap: () => _chooseCommuterPickup(place),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
                child: Row(
                  children: [
                    Icon(
                      Icons.place_outlined,
                      size: 16,
                      color: _accentOf(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        place['label'] as String? ?? 'Pickup location',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: _inkOf(context), fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                margin: const EdgeInsets.only(left: 9),
                width: 2,
                height: 8,
                decoration: BoxDecoration(
                  color: _hairlineOf(context),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Container(
                  key: const ValueKey(
                    'commuter-floating-destination-field-frame',
                  ),
                  height: 48,
                  decoration: BoxDecoration(
                    color: _recessOf(context),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: _destinationFocusNode.hasFocus
                          ? _accentOf(context)
                          : _hairlineOf(context),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        Icon(
                          Icons.search_rounded,
                          size: 19,
                          color: _mutedOf(context),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            key: const ValueKey('commuter-destination-search'),
                            controller: _destinationController,
                            focusNode: _destinationFocusNode,
                            onChanged: _onDestinationQueryChanged,
                            textAlignVertical: TextAlignVertical.center,
                            style: TextStyle(
                              color: _inkOf(context),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                            cursorColor: _accentOf(context),
                            textInputAction: TextInputAction.search,
                            decoration: InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              filled: false,
                              hintText: _tr(
                                widget.locale,
                                'search_destination',
                              ),
                              hintStyle: TextStyle(
                                color: _mutedOf(context),
                                fontSize: 13,
                              ),
                              contentPadding: EdgeInsets.zero,
                              suffixIcon: _destinationController.text.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: _tr(
                                        widget.locale,
                                        'clear_destination',
                                      ),
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () => _clearDestination(
                                        returnToBooking: true,
                                      ),
                                      icon: Icon(
                                        Icons.close,
                                        color: _mutedOf(context),
                                        size: 18,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Center on my location',
                          visualDensity: VisualDensity.compact,
                          onPressed: () => unawaited(_relocate()),
                          icon: Icon(
                            Icons.my_location_rounded,
                            size: 17,
                            color: _mutedOf(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_searchingDestination)
            LinearProgressIndicator(
              minHeight: 2,
              color: _accentOf(context),
              backgroundColor: _raisedOf(context),
            ),
        ],
        Padding(
          padding: EdgeInsets.only(top: showFields ? 8 : 0),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 280),
                  child: IgnorePointer(
                    child: KeyedSubtree(
                      key: const ValueKey('commuter-ride-progress'),
                      child: _MobileProgressBar(
                        horizontal: true,
                        compact: true,
                        footer: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 240),
                          child: KeyedSubtree(
                            key: const ValueKey(
                              'commuter-full-map-route-summary',
                            ),
                            child: _commuterRouteSummary(compact: true),
                          ),
                        ),
                        steps: _commuterRideProgressSteps(
                          activeRide: activeRide,
                          pendingRequests: pendingRequests,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _commuterDestinationField() {
    final palette = _commuterBookingPalette(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListenableBuilder(
          listenable: _destinationFocusNode,
          builder: (context, child) => Container(
            constraints: const BoxConstraints(minHeight: 45),
            padding: const EdgeInsets.only(left: 14, right: 6),
            decoration: BoxDecoration(
              color: palette.fieldFill,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _destinationFocusNode.hasFocus
                    ? palette.primaryBlue
                    : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: child,
          ),
          child: Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                color: palette.primaryInk,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  key: const ValueKey('commuter-destination-search'),
                  controller: _destinationController,
                  focusNode: _destinationFocusNode,
                  onChanged: _onDestinationQueryChanged,
                  textAlignVertical: TextAlignVertical.center,
                  style: TextStyle(
                    color: palette.primaryInk,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  cursorColor: palette.primaryBlue,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    hintText: 'To location',
                    hintStyle: TextStyle(
                      color: palette.hintInk,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    contentPadding: EdgeInsets.zero,
                    suffixIcon: _destinationController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: _tr(widget.locale, 'clear_destination'),
                            visualDensity: VisualDensity.compact,
                            onPressed: () =>
                                _clearDestination(returnToBooking: true),
                            icon: Icon(
                              Icons.close,
                              color: palette.hintInk,
                              size: 18,
                            ),
                          ),
                  ),
                ),
              ),
              IconButton(
                tooltip: _destination != null
                    ? 'View full map'
                    : 'Choose on map',
                visualDensity: VisualDensity.compact,
                onPressed: _destination != null
                    ? _showCommuterFullMap
                    : _closeBookingPanel,
                icon: Icon(
                  Icons.map_outlined,
                  size: 20,
                  color: palette.primaryInk,
                ),
              ),
            ],
          ),
        ),
        if (_searchingDestination) ...[
          const SizedBox(height: 8),
          LinearProgressIndicator(
            minHeight: 2,
            color: palette.primaryBlue,
            backgroundColor: palette.fieldFill,
          ),
        ],
        if (_destinationSuggestions.isNotEmpty) ...[
          const SizedBox(height: 8),
          _IoCard(
            radius: 12,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (index, place)
                    in _destinationSuggestions.indexed) ...[
                  if (index > 0) const _IoSeparator(indent: 44),
                  ListTile(
                    dense: true,
                    visualDensity: const VisualDensity(vertical: -1),
                    leading: Icon(
                      Icons.place_outlined,
                      color: palette.primaryBlue,
                      size: 20,
                    ),
                    title: Text(
                      place['label'] as String? ?? 'Suggested place',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.primaryInk,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: place['category_label'] is String
                        ? Text(
                            place['category_label'] as String,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: palette.hintInk,
                              fontSize: 11.5,
                            ),
                          )
                        : null,
                    trailing: _ioChevron(context, tone: palette.hintInk),
                    onTap: () => _chooseDestinationSuggestion(place),
                  ),
                ],
              ],
            ),
          ),
        ],
        if (_destination != null) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: _commuterSaveLocationButton()),
              const SizedBox(width: 8),
              _commuterRouteSummary(compact: true),
            ],
          ),
        ],
      ],
    );
  }

  Align _commuterSaveLocationButton() => Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(
      key: const ValueKey('commuter-save-location'),
      onPressed: _destination == null || _busy
          ? null
          : _saveCurrentCommuterPlace,
      icon: const Icon(Icons.bookmark_add_outlined, size: 17),
      label: const Text('Save location'),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        visualDensity: VisualDensity.compact,
      ),
    ),
  );

  Future<void> _saveCurrentCommuterPlace() async {
    final destination = _destination;
    if (destination == null) return;
    final label = _destinationLabel?.trim().isNotEmpty == true
        ? _destinationLabel!.trim()
        : _destinationController.text.trim();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _SaveCommuterPlaceDialog(),
    );
    final trimmedName = name?.trim();
    if (trimmedName == null || trimmedName.isEmpty || !mounted) return;

    final updated = [..._commuterSavedPlaces];
    final existingIndex = updated.indexWhere(
      (place) =>
          (place['name'] as String).toLowerCase() == trimmedName.toLowerCase(),
    );
    final place = <String, dynamic>{
      'name': trimmedName,
      'label': label.isEmpty ? trimmedName : label,
      'latitude': destination.latitude,
      'longitude': destination.longitude,
    };
    if (existingIndex < 0) {
      updated.add(place);
    } else {
      updated[existingIndex] = place;
    }
    await _writeCommuterSavedPlaces(updated);
  }

  Map<String, dynamic>? get _commuterHomePlace {
    for (final place in _commuterSavedPlaces) {
      final name = place['name'];
      if (name is String && name.trim().toLowerCase() == 'home') {
        return place;
      }
    }
    return null;
  }

  LatLng? get _commuterHomeLocation {
    final home = _commuterHomePlace;
    return home == null
        ? null
        : _coordinatePoint(home['latitude'], home['longitude']);
  }

  double? get _commuterHomeDistanceMeters {
    final home = _commuterHomeLocation;
    final current = _currentLocation;
    if (home == null || current == null) return null;
    return Geolocator.distanceBetween(
      home.latitude,
      home.longitude,
      current.latitude,
      current.longitude,
    );
  }

  void _moveSavedCommuterHomeTo(LatLng point) {
    final home = _commuterHomePlace;
    if (home == null) return;
    _commuterSavedPlaces = [
      for (final place in _commuterSavedPlaces)
        if (identical(place, home))
          {...place, 'latitude': point.latitude, 'longitude': point.longitude}
        else
          place,
    ];
  }

  Widget _commuterRouteSummary({bool compact = false}) {
    final eta = _commuterPreviewEta;
    final meters = _commuterPreviewRouteMeters;
    return Align(
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: compact ? 154 : 300),
        child: _IoCard(
          radius: compact ? 10 : 12,
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 7 : 11,
            vertical: compact ? 3 : 7,
          ),
          child: Row(
            children: [
              Icon(
                Icons.schedule,
                size: compact ? 12 : 17,
                color: _kCommuterBookingAccent,
              ),
              SizedBox(width: compact ? 4 : 7),
              Expanded(
                child: Text(
                  eta ?? 'Calculating route',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _inkOf(context),
                    fontSize: compact ? 10 : 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (meters != null)
                Text(
                  _formatDistance(meters),
                  style: TextStyle(
                    color: _mutedOf(context),
                    fontSize: compact ? 9 : 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              if (_commuterPreviewRouteLoading) ...[
                SizedBox(width: compact ? 4 : 8),
                SizedBox(
                  width: compact ? 14 : 18,
                  height: compact ? 14 : 18,
                  child: Lottie.asset(
                    'assets/loading.lottie',
                    key: const ValueKey('commuter-route-loading-lottie'),
                    fit: BoxFit.contain,
                    repeat: true,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _restoreCommuterSavedPlaces() async {
    final savedKey = _commuterSavedPlacesKey;
    List<Map<String, dynamic>> localPlaces = [];
    var localCacheAvailable = true;
    try {
      final persistentSaved = await widget.storage.readPersistent(savedKey);
      final saved = persistentSaved ?? await widget.storage.read(savedKey);
      if (saved != null) localPlaces = _decodeCommuterSavedPlaces(saved);
    } on PlatformException {
      localCacheAvailable = false;
      if (mounted) {
        setState(() => _error = 'Saved places could not be loaded locally.');
      }
    } on FormatException {
      if (mounted) {
        setState(() => _error = 'Saved places data is invalid.');
      }
    }

    String? pending;
    try {
      pending = await widget.storage.readPersistent(
        _commuterSavedPlacesPendingKey,
      );
    } on PlatformException {
      localCacheAvailable = false;
    }

    late final List<Map<String, dynamic>> serverPlaces;
    try {
      serverPlaces = await widget.api.commuterSavedPlaces();
    } on ApiException {
      if (mounted) {
        setState(() {
          _commuterSavedPlaces = localPlaces;
          _error = 'Saved places could not sync with your account.';
        });
      }
      return;
    }

    late final List<Map<String, dynamic>> places;
    try {
      places =
          localCacheAvailable &&
              (pending == 'true' ||
                  (serverPlaces.isEmpty && localPlaces.isNotEmpty))
          ? await widget.api.saveCommuterSavedPlaces(localPlaces)
          : serverPlaces;
    } on ApiException {
      if (mounted) {
        setState(() {
          _commuterSavedPlaces = localPlaces;
          _error = 'Saved places could not sync with your account.';
        });
      }
      return;
    }
    if (mounted) setState(() => _commuterSavedPlaces = places);
    try {
      await widget.storage.writePersistent(savedKey, jsonEncode(places));
      await widget.storage.writePersistent(_commuterSavedPlacesPendingKey, '');
      if (mounted && _error?.startsWith('Saved places could not') == true) {
        setState(() => _error = null);
      }
    } on PlatformException {
      if (mounted) {
        setState(() => _error = 'Saved places could not be saved locally.');
      }
    }
  }

  List<Map<String, dynamic>> _decodeCommuterSavedPlaces(String saved) {
    final decoded = jsonDecode(saved);
    if (decoded is! List) {
      throw const FormatException('Saved places are not a list.');
    }
    final places = <Map<String, dynamic>>[];
    for (final value in decoded) {
      if (value is! Map) {
        throw const FormatException('A saved place is invalid.');
      }
      final name = value['name'];
      final label = value['label'];
      final point = _coordinatePoint(value['latitude'], value['longitude']);
      if (name is! String || name.trim().isEmpty || point == null) {
        throw const FormatException('A saved place is missing its location.');
      }
      places.add({
        'name': name.trim(),
        'label': label is String ? label : name.trim(),
        'latitude': point.latitude,
        'longitude': point.longitude,
      });
    }
    return places;
  }

  void _useCommuterSavedPlace(
    Map<String, dynamic> place, {
    bool showRoutePreview = false,
  }) {
    final point = _coordinatePoint(place['latitude'], place['longitude']);
    if (point == null) {
      setState(() => _error = 'That saved place has invalid coordinates.');
      return;
    }
    final label = place['label'] as String? ?? place['name'] as String;
    _destinationController.text = label;
    _setDestination(point, label: label, showRoutePreview: showRoutePreview);
  }

  Future<bool> _removeCommuterSavedPlace(Map<String, dynamic> place) async {
    final updated = _commuterSavedPlaces
        .where((saved) => !identical(saved, place))
        .toList(growable: false);
    if (updated.length == _commuterSavedPlaces.length) return false;
    return _writeCommuterSavedPlaces(updated);
  }

  Future<bool> _writeCommuterSavedPlaces(
    List<Map<String, dynamic>> places,
  ) async {
    var savedToServer = false;
    var localSaveFailed = false;
    try {
      await widget.storage.writePersistent(
        _commuterSavedPlacesKey,
        jsonEncode(places),
      );
    } on PlatformException {
      localSaveFailed = true;
    }
    try {
      await widget.api.saveCommuterSavedPlaces(places);
      savedToServer = true;
      await widget.storage.writePersistent(_commuterSavedPlacesPendingKey, '');
    } on ApiException {
      try {
        await widget.storage.writePersistent(
          _commuterSavedPlacesPendingKey,
          'true',
        );
      } on PlatformException {
        localSaveFailed = true;
      }
    } on PlatformException {
      localSaveFailed = true;
    }
    if (mounted) {
      setState(() {
        _commuterSavedPlaces = places;
        _error = !savedToServer
            ? 'Saved places could not sync with your account.'
            : localSaveFailed
            ? 'Saved places could not be saved locally.'
            : null;
      });
    }
    return savedToServer;
  }

  Widget _commuterDateField(BuildContext sheetContext) {
    final palette = _commuterBookingPalette(sheetContext);
    final scheduled = _scheduledPickupAt;
    final local = scheduled?.toLocal();
    final dateText = local == null
        ? 'Date'
        : '${_scheduleDatePillLabel(local, DateTime.now())} · ${_scheduleClockLabel(local)}';
    return Material(
      color: palette.fieldFill,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: const ValueKey('commuter-schedule-ride-calendar'),
        borderRadius: BorderRadius.circular(12),
        onTap: _busy ? null : _openSchedulePicker,
        child: Container(
          constraints: const BoxConstraints(minHeight: 45),
          padding: const EdgeInsets.only(left: 14, right: 6),
          child: Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 19,
                color: palette.primaryInk,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  dateText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: local == null ? palette.hintInk : palette.primaryInk,
                    fontSize: 14,
                    fontWeight: local == null
                        ? FontWeight.w500
                        : FontWeight.w600,
                  ),
                ),
              ),
              if (local != null)
                IconButton(
                  tooltip: 'Clear scheduled pickup',
                  visualDensity: VisualDensity.compact,
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                          _scheduledPickupAt = null;
                          _commuterScheduleModeSelected = false;
                        }),
                  icon: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: palette.hintInk,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _commuterPrimaryBookingButton(
    BuildContext sheetContext, {
    required ({String label, IconData icon, VoidCallback? onPressed})
    bookingAction,
    required Map<String, dynamic>? selectedRider,
    bool locked = false,
  }) {
    final palette = _commuterBookingPalette(sheetContext);
    final label = selectedRider != null ? bookingAction.label : 'Find Now';
    final enabled = !_busy && !locked && bookingAction.onPressed != null;
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton(
        key: const ValueKey('commuter-find-now-button'),
        onPressed: enabled ? bookingAction.onPressed : null,
        style: FilledButton.styleFrom(
          backgroundColor: palette.primaryBlue,
          disabledBackgroundColor: palette.primaryBlue.withValues(alpha: 0.45),
          foregroundColor: Colors.white,
          disabledForegroundColor: Colors.white.withValues(alpha: 0.78),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _busy
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white,
                ),
              )
            : Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.1,
                ),
              ),
      ),
    );
  }

  Future<void> _openSchedulePicker() async {
    final now = DateTime.now();
    final initial =
        _scheduledPickupAt?.toLocal() ?? _roundedScheduledPickup(now);
    final pickup = await showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: _surfaceOf(context),
      shape: _kModalSheetShape,
      builder: (sheetContext) => CommuterSchedulePickerSheet(
        initialPickup: initial,
        isEditing: _scheduledPickupAt != null,
        onConfirm: (pickup) => Navigator.of(sheetContext).pop(pickup),
      ),
    );
    if (pickup == null || !mounted) return;
    final utcPickup = pickup.toUtc();
    final utcNow = DateTime.now().toUtc();
    if (utcPickup.isBefore(utcNow.add(const Duration(minutes: 2)))) {
      setState(
        () => _error =
            'Scheduled pickup must be at least 2 minutes in the future.',
      );
      return;
    }
    if (utcPickup.isAfter(utcNow.add(const Duration(days: 30)))) {
      setState(
        () => _error =
            'Scheduled pickup cannot be more than 30 days in the future.',
      );
      return;
    }
    setState(() {
      _scheduledPickupAt = utcPickup;
      _commuterScheduleModeSelected = true;
    });
  }

  String _formatScheduledPickup(DateTime pickup) {
    final local = pickup.toLocal();
    final date = MaterialLocalizations.of(context).formatMediumDate(local);
    final time = TimeOfDay.fromDateTime(local).format(context);
    return '$date · $time';
  }

  Widget _selectedRiderCard(Map<String, dynamic> rider) {
    final vehicle = rider['vehicle'];
    final vehicleName = vehicle is Map<String, dynamic>
        ? '${vehicle['color'] ?? ''} ${vehicle['make'] ?? ''} ${vehicle['model'] ?? ''}'
              .trim()
        : '';
    final distance = rider['distance_meters'];
    final ageLabel = _riderPositionAgeLabel(rider);
    final rating = _commuterRiderRating(rider);
    final pickupEta = _commuterPickupEta(rider);
    final profileName = rider['name'] as String?;
    final riderName = profileName?.trim().isNotEmpty == true
        ? profileName!
        : rider['first_name'] as String? ?? 'Rider';
    final subtitle = [
      if (vehicleName.isNotEmpty) vehicleName,
      if (distance != null) '${_formatDistance(distance)} away',
    ].join(' · ');
    return _IoCard(
      radius: 16,
      fill: _tintOf(context, _kCommuterBookingAccent),
      edge: _kCommuterBookingAccent.withValues(alpha: 0.28),
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _IoKey(icon: _riderVehicleIcon(rider), size: 40),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$riderName selected',
                  style: TextStyle(
                    color: _inkOf(context),
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: _mutedOf(context), fontSize: 12),
                  ),
                if (ageLabel case final age?)
                  Text(
                    age,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: _accentOf(context), fontSize: 12),
                  ),
                if (rating != null || pickupEta != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 2,
                      children: [
                        if (rating != null)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 14,
                                color: Color(0xFFFFC857),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                rating,
                                style: TextStyle(
                                  color: _inkOf(context),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        if (pickupEta != null)
                          Text(
                            'About $pickupEta away',
                            style: TextStyle(
                              color: _mutedOf(context),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            width: 44,
            height: 44,
            child: IconButton(
              tooltip: 'Change Rider',
              onPressed: _busy ? null : _startChoosingRider,
              icon: Icon(
                Icons.swap_horiz_rounded,
                color: _mutedOf(context),
                size: 21,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SHEETS
  // ---------------------------------------------------------------------------
  void _showCommuterMenu() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: _surfaceOf(context),
      elevation: 0,
      shape: _kModalSheetShape,
      builder: (sheetContext) {
        return _MobileAccountSheet(
          name: _displayName,
          roleLabel: 'Commuter account',
          darkMode: widget.darkMode,
          onToggleTheme: widget.onToggleTheme,
          onRefresh: () => unawaited(_refresh()),
          onNotifications: _openNotifications,
          onSignOut: () => unawaited(_signOut()),
        );
      },
    );
  }

  Future<void> _showRidersSheet() async {
    final searchController = TextEditingController();
    var query = '';
    final selectedRiderId = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: _surfaceOf(context),
      elevation: 0,
      shape: _kModalSheetShape,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.78,
      ),
      builder: (sheetContext) {
        return Theme(
          data: Theme.of(sheetContext).copyWith(
            colorScheme: Theme.of(sheetContext).colorScheme.copyWith(
              primary: _accentOf(context),
              onPrimary: _onAccentOf(context),
            ),
            extensions: [_Pal.of(context)],
          ),
          child: SafeArea(
            child: StatefulBuilder(
              builder: (sheetContext, setSheetState) {
                final normalizedQuery = query.trim().toLowerCase();
                final filteredRiders = _nearbyRiders
                    .where((rider) {
                      final vehicle = rider['vehicle'];
                      final searchableFields = <Object?>[
                        rider['first_name'],
                        rider['last_name'],
                        if (vehicle is Map<String, dynamic>) ...[
                          vehicle['color'],
                          vehicle['make'],
                          vehicle['model'],
                          vehicle['plate_number'],
                          vehicle['license_plate'],
                        ],
                        _formatDistance(rider['distance_meters']),
                        _riderPositionAgeLabel(rider),
                      ];
                      return searchableFields
                          .whereType<String>()
                          .join(' ')
                          .toLowerCase()
                          .contains(normalizedQuery);
                    })
                    .toList(growable: false);

                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _MobileSheetHeading(
                        title: 'Choose an active Rider',
                        subtitle: 'Available Riders near your pickup.',
                        trailing: _MobileCountChip(
                          icon: Icons.two_wheeler,
                          label: '${_nearbyRiders.length}',
                        ),
                      ),
                      if (_nearbyRiders.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        _IoCard(
                          radius: 16,
                          fill: _raisedOf(context),
                          edge: _loOf(context).withValues(alpha: 0.3),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 2,
                          ),
                          child: TextField(
                            controller: searchController,
                            onChanged: (value) {
                              setSheetState(() => query = value);
                            },
                            style: TextStyle(
                              color: _inkOf(context),
                              fontSize: 14,
                            ),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Search name or vehicle',
                              hintStyle: TextStyle(color: _mutedOf(context)),
                              prefixIcon: Icon(
                                Icons.search_rounded,
                                color: _mutedOf(context),
                              ),
                              suffixIcon: query.isEmpty
                                  ? null
                                  : IconButton(
                                      tooltip: 'Clear search',
                                      onPressed: () {
                                        searchController.clear();
                                        setSheetState(() => query = '');
                                      },
                                      icon: Icon(
                                        Icons.close_rounded,
                                        color: _mutedOf(context),
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      if (_nearbyRiders.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Row(
                            children: [
                              Icon(Icons.search, color: _accentOf(context)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'No active Riders nearby yet. They appear here as soon as they go online.',
                                  style: TextStyle(color: _mutedOf(context)),
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (filteredRiders.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(
                                  Icons.person_search_rounded,
                                  size: 30,
                                  color: _accentOf(context),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'No Riders match “${query.trim()}”.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: _inkOf(context),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Try another name or vehicle detail.',
                                  style: TextStyle(
                                    color: _mutedOf(context),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        Flexible(
                          child: ListView(
                            shrinkWrap: true,
                            children: [
                              for (final rider in filteredRiders)
                                _commuterRiderChoice(
                                  rider,
                                  styleContext: sheetContext,
                                  onPicked: (riderId) =>
                                      Navigator.of(sheetContext).pop(riderId),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
    searchController.dispose();
    if (selectedRiderId != null && mounted) {
      await _openRiderDetails(selectedRiderId);
    }
  }

  Widget _commuterRiderChoice(
    Map<String, dynamic> rider, {
    BuildContext? styleContext,
    ValueChanged<int>? onPicked,
  }) {
    final colors = styleContext ?? context;
    final riderId = _intValue(rider['id']);
    final selected = _selectedRiderId == riderId;
    final vehicle = rider['vehicle'];
    final vehicleMap = vehicle is Map<String, dynamic> ? vehicle : null;
    final vehicleName = vehicleMap != null
        ? '${vehicleMap['color'] ?? ''} ${vehicleMap['make'] ?? ''} ${vehicleMap['model'] ?? ''}'
              .trim()
        : 'Vehicle details unavailable';
    final vehicleType =
        ((vehicleMap?['type'] ?? vehicleMap?['vehicle_type']) as String? ?? '')
            .trim();
    final vehiclePhoto = _photoUrl(vehicleMap?['photo_path']);
    final name =
        rider['name'] as String? ??
        rider['first_name'] as String? ??
        'Nearby Rider';
    final rating = _commuterRiderRating(rider);
    final ratingCount = _intValue(
      rider['rating_count'] ?? _nearbyRiderRatings[riderId]?['rating_count'],
    );
    final ratingUnavailableLabel = _nearbyRiderRatingLoads.contains(riderId)
        ? 'Loading rating…'
        : 'No ratings yet';
    final photo = _photoUrl(rider['photo_path']);
    final distance = _formatDistance(rider['distance_meters']);
    final ageLabel = _riderPositionAgeLabel(rider);
    final passengerCount = _riderPassengerCount(rider);
    final groupRideIncompatible = !_isRiderApplicableForRideType(rider);
    final capacityLabel = passengerCount != null && passengerCount > 0
        ? (passengerCount == 1
              ? '1 passenger'
              : '$passengerCount passengers')
        : null;
    final metaLine = [
      if (distance.isNotEmpty) '$distance away',
      ?capacityLabel,
      ?ageLabel,
    ].join(' · ');

    void selectRider() {
      if (onPicked != null) {
        onPicked(riderId);
        return;
      }
      unawaited(_openRiderDetails(riderId));
    }

    Widget vehiclePhotoFallback() => Container(
      height: 152,
      width: double.infinity,
      decoration: BoxDecoration(
        color: _raisedOf(colors),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _hairlineOf(colors)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _riderVehicleIcon(rider),
            size: 38,
            color: _accentOf(colors),
          ),
          if (vehicleType.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              vehicleType,
              style: TextStyle(
                color: _mutedOf(colors),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );

    return Padding(
      key: ValueKey('commuter-rider-choice-$riderId'),
      padding: const EdgeInsets.only(bottom: 14),
      child: _IoCard(
        radius: 20,
        fill: selected ? _tintOf(colors) : _surfaceOf(colors),
        edge: selected
            ? _accentOf(colors).withValues(alpha: 0.55)
            : _hairlineOf(colors),
        padding: const EdgeInsets.all(14),
        onTap: selectRider,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 44,
                    height: 44,
                    color: selected ? _accentOf(colors) : _raisedOf(colors),
                    child: photo != null
                        ? Image.network(
                            photo,
                            width: 44,
                            height: 44,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Icon(
                              _riderVehicleIcon(rider),
                              color: selected
                                  ? _onAccentOf(colors)
                                  : _accentOf(colors),
                            ),
                          )
                        : Icon(
                            _riderVehicleIcon(rider),
                            color: selected
                                ? _onAccentOf(colors)
                                : _accentOf(colors),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15.5,
                          color: _inkOf(colors),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            rating == null
                                ? Icons.star_outline_rounded
                                : Icons.star_rounded,
                            color: rating == null
                                ? _mutedOf(colors)
                                : const Color(0xFFFFC857),
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              rating == null
                                  ? ratingUnavailableLabel
                                  : '$rating${ratingCount > 0 ? ' · $ratingCount reviews' : ''}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: _mutedOf(colors),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (vehicleType.isNotEmpty || distance.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: _raisedOf(colors),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _hairlineOf(colors)),
                    ),
                    child: Text(
                      distance.isNotEmpty ? distance : vehicleType,
                      style: TextStyle(
                        color: _inkOf(colors),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            if (vehiclePhoto != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(
                  vehiclePhoto,
                  height: 152,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (_, _, _) => vehiclePhotoFallback(),
                ),
              )
            else
              vehiclePhotoFallback(),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
              decoration: BoxDecoration(
                color: _raisedOf(colors),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          vehicleName.isEmpty
                              ? 'Vehicle details unavailable'
                              : vehicleName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _inkOf(colors),
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              size: 14,
                              color: _mutedOf(colors),
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                rider['available'] == false
                                    ? (rider['on_trip'] == true
                                          ? 'On trip · message to negotiate'
                                          : 'Unavailable · message to negotiate')
                                    : (metaLine.isEmpty
                                          ? 'Available nearby'
                                          : metaLine),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _mutedOf(colors),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (groupRideIncompatible) ...[
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                size: 14,
                                color: _kStateAlert,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  _RoleHomeState._kGroupRideNotApplicableMessage,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: _kStateAlert,
                                    fontSize: 11.5,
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
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: selectRider,
                    style: FilledButton.styleFrom(
                      backgroundColor: _accentOf(colors),
                      foregroundColor: _onAccentOf(colors),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      minimumSize: const Size(0, 40),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      selected ? 'Selected' : 'Book Now',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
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
}

// ---------------------------------------------------------------------------
// COMMUTER DESTINATION ROUTE PREVIEW
// ---------------------------------------------------------------------------

class _SaveCommuterPlaceDialog extends StatefulWidget {
  const _SaveCommuterPlaceDialog();

  @override
  State<_SaveCommuterPlaceDialog> createState() =>
      _SaveCommuterPlaceDialogState();
}

class _SaveCommuterPlaceDialogState extends State<_SaveCommuterPlaceDialog> {
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    Navigator.pop(context, name);
  }

  void _selectPreset(String preset) {
    setState(() {
      _nameController
        ..text = preset
        ..selection = TextSelection.collapsed(offset: preset.length);
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Save this place'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _nameController,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Name',
            hintText: 'Home, Work, or another name',
          ),
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: [
            for (final preset in const ['Home', 'Work'])
              ActionChip(
                label: Text(preset),
                onPressed: () => _selectPreset(preset),
              ),
          ],
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: _nameController.text.trim().isEmpty ? null : _save,
        child: const Text('Save'),
      ),
    ],
  );
}

class CommuterRoutePreviewCard extends StatefulWidget {
  const CommuterRoutePreviewCard({
    super.key,
    required this.pickup,
    required this.destination,
    this.homeLocation,
    required this.route,
    required this.loading,
    required this.destinationMovable,
    required this.onDestinationMoved,
    required this.onDestinationMoveEnd,
    required this.pickupMovable,
    required this.onPickupMoved,
    required this.onPickupMoveEnd,
    required this.onMapControllerReady,
    this.onSavedPlaceTap,
    this.pickupLabel,
    this.destinationLabel,
    this.locale = 'en',
    this.routeMeters,
    this.etaText,
    this.compact = false,
    this.flush = false,
    this.interactive = false,
    this.mapHeight = 200,
    this.mapBottomOverlay = 0,
  });

  /// The commuter's current GPS location; used as the pickup pin. May be null
  /// while the first fix is still being obtained.
  final LatLng? pickup;

  /// The drop-off point the commuter selected.
  final LatLng destination;

  /// The commuter's saved Home pin, when one has been set.
  final LatLng? homeLocation;

  /// The driving-route polyline points (or an empty list while loading).
  final List<LatLng> route;

  /// True while the route is being fetched from the server.
  final bool loading;

  /// Prevents destination changes after a ride request has started.
  final bool destinationMovable;

  /// Updates the Commuter's selected drop-off as its preview pin moves.
  final ValueChanged<LatLng> onDestinationMoved;

  /// Saves the selected drop-off and refreshes its route when dragging ends.
  final VoidCallback onDestinationMoveEnd;

  final bool pickupMovable;
  final ValueChanged<LatLng> onPickupMoved;
  final VoidCallback onPickupMoveEnd;

  /// Hands the [MapController] back to the parent so it can re-fit the camera
  /// whenever the route updates.
  final ValueChanged<MapController> onMapControllerReady;
  final VoidCallback? onSavedPlaceTap;

  /// Human-readable label for the pickup point (falls back to a coordinate).
  final String? pickupLabel;

  /// Human-readable label for the destination (falls back to a coordinate).
  final String? destinationLabel;

  /// Active locale, forwarded to [_tr] for the pickup fallback string.
  final String locale;

  /// Pre-computed road distance in metres. When non-null an info row is shown
  /// below the point rows with the distance and an ETA.
  final double? routeMeters;

  /// Pre-computed ETA string (e.g. "12 min"). Shown alongside [routeMeters].
  final String? etaText;

  /// Omits point details for a compact draggable map inset.
  final bool compact;

  /// Draws the route map flush to the edge of its available area.
  final bool flush;

  /// Allows map pan and zoom interactions in the full-map view.
  final bool interactive;

  /// Height of the map surface, in logical pixels.
  final double mapHeight;

  /// Height of a foreground panel that obscures the bottom of the map.
  final double mapBottomOverlay;

  @override
  State<CommuterRoutePreviewCard> createState() =>
      _CommuterRoutePreviewCardState();
}

class _CommuterRoutePreviewCardState extends State<CommuterRoutePreviewCard>
    with TickerProviderStateMixin {
  late final _DashboardMapController _mapController;
  late final AnimationController _directionProgress;
  AnimationController? _cameraAnimController;
  final GlobalKey _mapKey = GlobalKey();
  List<double> _routeSegmentLengths = const [];
  double _routeLength = 0;
  Timer? _destinationEdgePanTimer;
  Offset? _destinationDragPosition;
  Offset _destinationDragAnchorOffset = Offset.zero;
  int _tileSourceIndex = 0;
  String? _tileSourceSequenceKey;
  bool _mapReady = false;
  bool _draggingDestination = false;
  bool _draggingPickup = false;
  bool _keepCameraAfterDestinationDrag = false;
  int _mapPointerCount = 0;

  List<LatLng> get _routeEndingAtDestination {
    if (_draggingDestination) {
      return [?widget.pickup, widget.destination];
    }
    final route = widget.route;
    if (route.length < 2 || route.last == widget.destination) return route;
    return [...route, widget.destination];
  }

  void _advanceTileSource(int failedSourceIndex) {
    if (!mounted || failedSourceIndex != _tileSourceIndex) {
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
    setState(() => _tileSourceIndex = failedSourceIndex + 1);
  }

  @override
  void initState() {
    super.initState();
    _mapController = _DashboardMapController();
    _directionProgress = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    );
    _measureRoute();
    if (widget.route.length >= 2) _directionProgress.repeat();
    widget.onMapControllerReady(_mapController.flutterMapController);
  }

  @override
  void didUpdateWidget(CommuterRoutePreviewCard old) {
    super.didUpdateWidget(old);
    final destinationChanged = old.destination != widget.destination;
    final pickupChanged = old.pickup != widget.pickup;
    final routeChanged = old.route != widget.route;
    final overlayChanged = old.mapBottomOverlay != widget.mapBottomOverlay;
    if (routeChanged || destinationChanged) {
      _measureRoute();
    }
    if (routeChanged) {
      if (widget.route.length >= 2) {
        _directionProgress
          ..stop()
          ..repeat();
      } else {
        _directionProgress.stop();
      }
    }
    if (destinationChanged || pickupChanged) {
      widget.onMapControllerReady(_mapController.flutterMapController);
      if (!_draggingDestination &&
          !_draggingPickup &&
          !_keepCameraAfterDestinationDrag) {
        _fitBounds();
      }
    } else if (routeChanged) {
      widget.onMapControllerReady(_mapController.flutterMapController);
      if (_keepCameraAfterDestinationDrag) {
        _keepCameraAfterDestinationDrag = false;
      } else {
        _fitBounds();
      }
    } else if (overlayChanged) {
      _fitBounds();
    }
  }

  @override
  void dispose() {
    _destinationEdgePanTimer?.cancel();
    _cameraAnimController?.dispose();
    _directionProgress.dispose();
    super.dispose();
  }

  void _moveActivePinTo(Offset globalPosition) {
    final renderObject = _mapKey.currentContext?.findRenderObject();
    if (renderObject is! RenderBox || !_mapReady) return;
    if (_mapPointerCount > 1) {
      _cancelPinDragForZoom();
      return;
    }
    final point = _mapController.camera.screenOffsetToLatLng(
      renderObject.globalToLocal(globalPosition) + _destinationDragAnchorOffset,
    );
    if (_draggingPickup) {
      widget.onPickupMoved(point);
    } else if (_draggingDestination) {
      widget.onDestinationMoved(point);
    }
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
    final renderObject = _mapKey.currentContext?.findRenderObject();
    if ((!_draggingDestination && !_draggingPickup) ||
        globalPosition == null ||
        renderObject is! RenderBox ||
        !_mapReady) {
      return;
    }

    const edgeSize = 48.0;
    final local = renderObject.globalToLocal(globalPosition);
    final size = renderObject.size;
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

    final camera = _mapController.camera;
    final nextCenter = camera.screenOffsetToLatLng(
      Offset(size.width / 2, size.height / 2) +
          Offset(horizontal * 3, vertical * 3),
    );
    _mapController.move(nextCenter, camera.zoom);
    _moveActivePinTo(globalPosition);
  }

  void _endDestinationDrag() {
    _destinationEdgePanTimer?.cancel();
    _destinationEdgePanTimer = null;
    _destinationDragPosition = null;
    _destinationDragAnchorOffset = Offset.zero;
    if (!_draggingDestination && !_draggingPickup) return;
    final wasPickup = _draggingPickup;
    _keepCameraAfterDestinationDrag = true;
    setState(() {
      _draggingDestination = false;
      _draggingPickup = false;
    });
    if (wasPickup) {
      widget.onPickupMoveEnd();
    } else {
      widget.onDestinationMoveEnd();
    }
  }

  void _startPinDrag(DragStartDetails details, {required bool pickup}) {
    final renderObject = _mapKey.currentContext?.findRenderObject();
    if (_mapPointerCount > 1 || !_mapReady || renderObject is! RenderBox) {
      return;
    }
    setState(() {
      _draggingPickup = pickup;
      _draggingDestination = !pickup;
    });
    final fingerOffset = renderObject.globalToLocal(details.globalPosition);
    _destinationDragAnchorOffset =
        _mapController.camera.latLngToScreenOffset(
          pickup ? widget.pickup! : widget.destination,
        ) -
        fingerOffset;
    _startDestinationEdgePan(details.globalPosition);
    _moveActivePinTo(details.globalPosition);
  }

  void _updateDestinationPinDrag(DragUpdateDetails details) {
    if ((_draggingDestination || _draggingPickup) && _mapPointerCount > 1) {
      _cancelPinDragForZoom();
      return;
    }
    if (!_draggingDestination && !_draggingPickup) return;
    _destinationDragPosition = details.globalPosition;
    _moveActivePinTo(details.globalPosition);
  }

  void _cancelPinDragForZoom() {
    if (!_draggingDestination && !_draggingPickup) return;
    _destinationEdgePanTimer?.cancel();
    _destinationEdgePanTimer = null;
    _destinationDragPosition = null;
    _destinationDragAnchorOffset = Offset.zero;
    setState(() {
      _draggingDestination = false;
      _draggingPickup = false;
    });
  }

  void _onMapPointerDown(PointerDownEvent event) {
    _mapPointerCount++;
    if (_mapPointerCount > 1) _cancelPinDragForZoom();
  }

  void _onMapPointerUp(PointerEvent event) {
    _mapPointerCount = max(0, _mapPointerCount - 1);
  }

  void _animateCameraToBounds(LatLngBounds bounds) {
    if (!mounted || !_mapReady) return;
    final padding = EdgeInsets.fromLTRB(
      46,
      46,
      46,
      46 + widget.mapBottomOverlay,
    );
    if (isMapLibrePlatformSupported) {
      _mapController.fitBounds(
        bounds,
        padding: padding,
        maxZoom: 16,
        duration: const Duration(milliseconds: 550),
      );
      return;
    }
    final targetCamera = CameraFit.bounds(
      bounds: bounds,
      padding: padding,
      maxZoom: 16,
    ).fit(_mapController.flutterMapController.camera);
    _cameraAnimController?.stop();
    _cameraAnimController?.dispose();
    final startCenter = _mapController.camera.center;
    final startZoom = _mapController.camera.zoom;
    final controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _cameraAnimController = controller;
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
              (targetCamera.center.latitude - startCenter.latitude) * t,
          startCenter.longitude +
              (targetCamera.center.longitude - startCenter.longitude) * t,
        ),
        startZoom + (targetCamera.zoom - startZoom) * t,
      );
    });
    controller.addStatusListener((status) {
      if (status == AnimationStatus.completed ||
          status == AnimationStatus.dismissed) {
        if (_cameraAnimController == controller) {
          _cameraAnimController = null;
        }
        controller.dispose();
      }
    });
    controller.forward();
  }

  void _fitBounds() {
    final pickup = widget.pickup;
    final allPoints = [?pickup, widget.destination, ...widget.route];
    if (allPoints.length < 2) return;
    final bounds = LatLngBounds.fromPoints(allPoints);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        _animateCameraToBounds(bounds);
      } on Object {
        // Controller may not be attached yet — the onMapReady handler below
        // will fit the camera as soon as the map widget is laid out.
      }
    });
  }

  void _measureRoute() {
    final route = _routeEndingAtDestination;
    _routeSegmentLengths = [
      for (var i = 0; i < route.length - 1; i++)
        Geolocator.distanceBetween(
          route[i].latitude,
          route[i].longitude,
          route[i + 1].latitude,
          route[i + 1].longitude,
        ),
    ];
    _routeLength = _routeSegmentLengths.fold<double>(
      0,
      (sum, length) => sum + length,
    );
  }

  /// The point at fraction [f] of the road distance, not the vertex count.
  LatLng _pointAt(double f) {
    final route = _routeEndingAtDestination;
    if (route.isEmpty) return widget.pickup ?? widget.destination;
    if (route.length == 1) return route.first;
    if (_routeLength == 0) return route.first;
    var remaining = f.clamp(0.0, 1.0) * _routeLength;
    for (var i = 0; i < _routeSegmentLengths.length; i++) {
      final length = _routeSegmentLengths[i];
      if (length == 0) continue;
      if (remaining > length && i < _routeSegmentLengths.length - 1) {
        remaining -= length;
        continue;
      }
      final fraction = length == 0 ? 0.0 : remaining / length;
      final a = route[i];
      final b = route[i + 1];
      return LatLng(
        a.latitude + (b.latitude - a.latitude) * fraction,
        a.longitude + (b.longitude - a.longitude) * fraction,
      );
    }
    return route.last;
  }

  double _bearingAt(double f) {
    final route = _routeEndingAtDestination;
    if (route.length < 2 || _routeLength == 0) return 0;
    var remaining = f.clamp(0.0, 1.0) * _routeLength;
    for (var i = 0; i < _routeSegmentLengths.length; i++) {
      final length = _routeSegmentLengths[i];
      if (length == 0) continue;
      if (remaining > length && i < _routeSegmentLengths.length - 1) {
        remaining -= length;
        continue;
      }
      final a = route[i];
      final b = route[i + 1];
      return Geolocator.bearingBetween(
        a.latitude,
        a.longitude,
        b.latitude,
        b.longitude,
      );
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accentOf(context);
    final darkMap = Theme.of(context).brightness == Brightness.dark;
    final pickup = widget.pickup;
    final destination = widget.destination;
    final route = _routeEndingAtDestination;
    final destinationIsHome = _sameSavedPlaceCoordinate(
      destination,
      widget.homeLocation,
    );
    final carto = cartoBasemapUrl(dark: darkMap);
    final mapbox = mapboxBasemapUrl(dark: darkMap);
    final tileSources = _mapTileSources(dark: darkMap);
    final sequenceKey = mapTileSourceSequenceKey(dark: darkMap);
    _tileSourceIndex = resetMapTileSourceIndexForSequence(
      sequenceKey: sequenceKey,
      previousSequenceKey: _tileSourceSequenceKey,
      currentIndex: _tileSourceIndex,
    );
    _tileSourceSequenceKey = sequenceKey;
    final tileSourceIndex = _tileSourceIndex.clamp(0, tileSources.length - 1);
    final tileUrl = tileSources[tileSourceIndex];
    final usesCarto = tileUrl == carto;
    final usesMapbox = mapbox != null && tileUrl == mapbox;
    final usesStyledTiles = usesCarto || usesMapbox;
    final retina = !usesStyledTiles && RetinaMode.isHighDensity(context);

    final hasRoute = route.length >= 2;

    // Determine the initial camera center: midpoint of pickup and destination,
    // or just the destination when the pickup is not yet known.
    final centerPoints = [?pickup, destination, ...route];
    final bounds = centerPoints.length >= 2
        ? LatLngBounds.fromPoints(centerPoints)
        : null;
    final initialCenter = bounds?.center ?? destination;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // ---- Route map ----------------------------------------------------
        Container(
          height: widget.mapHeight,
          decoration: BoxDecoration(
            color: _mapOf(context),
            borderRadius: BorderRadius.circular(widget.flush ? 0 : 14),
            border: widget.flush
                ? null
                : Border.all(color: _loOf(context).withValues(alpha: 0.18)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Builder(
            builder: (context) {
              final previewMarkers = <Marker>[
                if (pickup != null)
                  _commuterPreviewPin(
                    pickup,
                    Icons.trip_origin,
                    accent,
                    draggable: widget.pickupMovable,
                    pickup: true,
                  ),
                _commuterPreviewPin(
                  destination,
                  Icons.flag_rounded,
                  _kStateAlert,
                  draggable: widget.destinationMovable,
                  dropoff: true,
                  homeDestination: destinationIsHome,
                ),
                if (widget.homeLocation case final homePoint?)
                  if (!destinationIsHome)
                    Marker(
                      key: const ValueKey(
                        'commuter-saved-home-preview-marker',
                      ),
                      point: homePoint,
                      width: 46,
                      height: 54,
                      alignment: Alignment.topCenter,
                      child: GestureDetector(
                        key: const ValueKey(
                          'commuter-saved-home-preview-marker-tap',
                        ),
                        behavior: HitTestBehavior.opaque,
                        onTap: widget.onSavedPlaceTap,
                        child: const _AnimatedHomeMapMarker(),
                      ),
                    ),
              ];
              final interactiveMap =
                  widget.interactive &&
                  !_draggingPickup &&
                  !_draggingDestination;
              return KeyedSubtree(
                key: const ValueKey('commuter-route-preview-map'),
                child: Listener(
                  onPointerDown: _onMapPointerDown,
                  onPointerUp: _onMapPointerUp,
                  onPointerCancel: _onMapPointerUp,
                  child: isMapLibrePlatformSupported
                      ? _MapLibreDashboardCanvas(
                          mapKey: _mapKey,
                          controller: _mapController,
                          center: pickup ?? initialCenter,
                          initialZoom: 15,
                          darkMap: darkMap,
                          miniature: false,
                          interactive: interactiveMap,
                          perspectiveMap: false,
                          chromeInset: 12,
                          polylines: hasRoute
                              ? [commuterRoutePolyline(context, route)]
                              : const [],
                          markers: previewMarkers,
                          onMapReady: () {
                            _mapReady = true;
                            if (bounds != null) {
                              _animateCameraToBounds(bounds);
                            }
                          },
                        )
                      : FlutterMap(
                          key: _mapKey,
                          mapController: _mapController.flutterMapController,
                          options: MapOptions(
                            initialCenter: pickup ?? initialCenter,
                            initialZoom: 15,
                            maxZoom: 18,
                            onMapReady: () {
                              _mapReady = true;
                              if (bounds != null) {
                                _animateCameraToBounds(bounds);
                              }
                            },
                            interactionOptions: InteractionOptions(
                              flags: interactiveMap
                                  ? InteractiveFlag.all
                                  : InteractiveFlag.none,
                            ),
                          ),
                    children: [
                      TileLayer(
                        key: ValueKey(
                          'commuter-basemap-$darkMap-$tileSourceIndex',
                        ),
                        urlTemplate: tileUrl,
                        retinaMode: retina,
                        keepBuffer: 4,
                        panBuffer: 2,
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
                            _advanceTileSource(tileSourceIndex),
                      ),
                      if (usesCarto && darkMap)
                        TileLayer(
                          key: const ValueKey('commuter-dark-place-labels'),
                          urlTemplate: cartoDarkLabelsUrl(),
                          keepBuffer: 4,
                          panBuffer: 2,
                          userAgentPackageName: 'com.example.frontend',
                          tileBuilder: _cartoWhiteLabelTiles,
                        ),
                      if (hasRoute)
                        PolylineLayer(
                          polylines: [commuterRoutePolyline(context, route)],
                        ),
                      MarkerLayer(
                        markers: [
                          if (pickup != null)
                            _commuterPreviewPin(
                              pickup,
                              Icons.trip_origin,
                              accent,
                              draggable: widget.pickupMovable,
                              pickup: true,
                            ),
                          _commuterPreviewPin(
                            destination,
                            Icons.flag_rounded,
                            _kStateAlert,
                            draggable: widget.destinationMovable,
                            dropoff: true,
                            homeDestination: destinationIsHome,
                          ),
                          if (widget.homeLocation case final homePoint?)
                            if (!destinationIsHome)
                              Marker(
                                key: const ValueKey(
                                  'commuter-saved-home-preview-marker',
                                ),
                                point: homePoint,
                                width: 46,
                                height: 54,
                                alignment: Alignment.topCenter,
                                child: GestureDetector(
                                  key: const ValueKey(
                                    'commuter-saved-home-preview-marker-tap',
                                  ),
                                  behavior: HitTestBehavior.opaque,
                                  onTap: widget.onSavedPlaceTap,
                                  child: const _AnimatedHomeMapMarker(),
                                ),
                              ),
                        ],
                      ),
                      if (hasRoute)
                        AnimatedBuilder(
                          animation: _directionProgress,
                          builder: (context, _) {
                            final progress = _directionProgress.value;
                            final routeFraction = 0.04 + progress * 0.92;
                            final opacity = progress < 0.04
                                ? progress / 0.04
                                : progress > 0.96
                                ? (1 - progress) / 0.04
                                : 1.0;
                            return MarkerLayer(
                              markers: [
                                Marker(
                                  point: _pointAt(routeFraction),
                                  width: 18,
                                  height: 18,
                                  child: IgnorePointer(
                                    child: Opacity(
                                      opacity: opacity
                                          .clamp(0.0, 1.0)
                                          .toDouble(),
                                      child: Container(
                                        key: const ValueKey(
                                          'commuter-route-direction-arrow',
                                        ),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: accent,
                                          border: Border.all(
                                            color: _mapPillOf(context),
                                            width: 2.5,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: accent.withValues(
                                                alpha: 0.28,
                                              ),
                                              blurRadius: 6,
                                            ),
                                          ],
                                        ),
                                        child: Transform.rotate(
                                          key: const ValueKey(
                                            'commuter-route-arrow-heading',
                                          ),
                                          angle:
                                              _bearingAt(routeFraction) *
                                              pi /
                                              180,
                                          child: Icon(
                                            Icons.navigation_rounded,
                                            size: 9,
                                            color:
                                                Theme.of(context).brightness ==
                                                    Brightness.dark
                                                ? Colors.white
                                                : Colors.black,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      // Loading spinner top-right while the route is fetching.
                      if (widget.loading)
                        const Align(
                          alignment: Alignment.topRight,
                          child: Padding(
                            padding: EdgeInsets.all(10),
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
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

        if (!widget.compact) ...[
          // ---- Pickup → destination point rows (matches request-sheet style)
          const SizedBox(height: 12),
          _previewPointRow(
            icon: Icons.trip_origin,
            color: accent,
            label:
                widget.pickupLabel ??
                _tr(widget.locale, 'your_current_location'),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 8, top: 3, bottom: 3),
            child: Container(width: 2, height: 12, color: _raisedOf(context)),
          ),
          _previewPointRow(
            icon: Icons.flag_outlined,
            color: _kStateAlert,
            label:
                widget.destinationLabel ?? _coordinateText(widget.destination),
          ),
        ],

        // Keep route estimates visible even when the map is shown compactly
        // below the grouped pickup and destination controls.
        if (widget.routeMeters != null || widget.etaText != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: _raisedOf(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _hairlineOf(context).withValues(alpha: 0.8),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.schedule_rounded,
                  size: 15,
                  color: _accentOf(context),
                ),
                const SizedBox(width: 6),
                if (widget.etaText != null)
                  Text(
                    widget.etaText!,
                    style: TextStyle(
                      color: _inkOf(context),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                if (widget.etaText != null && widget.routeMeters != null)
                  Text(
                    '  ·  ',
                    style: TextStyle(color: _mutedOf(context), fontSize: 13),
                  ),
                if (widget.routeMeters != null)
                  Text(
                    _formatDistance(widget.routeMeters),
                    style: TextStyle(
                      color: _mutedOf(context),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                const Spacer(),
                Icon(Icons.two_wheeler, size: 15, color: _mutedOf(context)),
              ],
            ),
          ),
        ],
      ],
    );
  }

  /// A labeled point row identical to `_pointRow` in [_IncomingRequestSheet].
  Widget _previewPointRow({
    required IconData icon,
    required Color color,
    required String label,
  }) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 18, color: color),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          label,
          style: TextStyle(color: _inkOf(context), fontSize: 13),
        ),
      ),
    ],
  );

  /// A circular pin consistent with the ones in [_IncomingRequestSheet].
  Marker _commuterPreviewPin(
    LatLng point,
    IconData icon,
    Color color, {
    bool draggable = false,
    bool dropoff = false,
    bool pickup = false,
    bool homeDestination = false,
  }) => Marker(
    point: point,
    width: dropoff ? (homeDestination ? 46 : commuterDropoffHitSize) : 34,
    height: dropoff ? (homeDestination ? 54 : commuterDropoffHitSize) : 34,
    alignment: dropoff
        ? (homeDestination ? Alignment.topCenter : Alignment.center)
        : Alignment.center,
    child: draggable
        ? RawGestureDetector(
            key: dropoff
                ? const ValueKey('commuter-dropoff-marker')
                : pickup
                ? const ValueKey('commuter-pickup-marker')
                : null,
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
                          _startPinDrag(details, pickup: pickup);
                        }
                        ..onUpdate = _updateDestinationPinDrag
                        ..onEnd = (_) {
                          _endDestinationDrag();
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
            child: dropoff
                ? (homeDestination
                      ? const _AnimatedHomeMapMarker()
                      : SizedBox(
                          width: commuterDropoffHitSize,
                          height: commuterDropoffHitSize,
                          child: const Center(child: CommuterDropoffMarker()),
                        ))
                : _commuterPreviewPinArtwork(icon, color),
          )
        : dropoff
        ? KeyedSubtree(
            key: const ValueKey('commuter-dropoff-marker'),
            child: homeDestination
                ? const _AnimatedHomeMapMarker()
                : const SizedBox(
                    width: commuterDropoffHitSize,
                    height: commuterDropoffHitSize,
                    child: Center(child: CommuterDropoffMarker()),
                  ),
          )
        : _commuterPreviewPinArtwork(icon, color),
  );

  Widget _commuterPreviewPinArtwork(IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _raisedOf(context),
        border: Border.all(color: color, width: 2),
        boxShadow: [
          BoxShadow(
            color: _loOf(context).withValues(alpha: 0.4),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(icon, size: 17, color: color),
    );
  }
}

class _AnimatedHomeMapMarker extends StatelessWidget {
  const _AnimatedHomeMapMarker();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Saved Home location',
    image: true,
    child: SizedBox(
      width: 46,
      height: 54,
      child: Stack(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              key: const ValueKey('commuter-saved-home-marker-artwork'),
              size: const Size(46, 54),
              painter: _AnimatedHomePinPainter(accent: _accentOf(context)),
            ),
          ),
          Positioned(
            top: 7,
            child: SizedBox(
              key: const ValueKey('commuter-saved-home-marker-animation'),
              width: 24,
              height: 24,
              child: Lottie.asset(
                'assets/saved-home-marker.lottie',
                fit: BoxFit.contain,
                repeat: true,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _AnimatedHomePinPainter extends CustomPainter {
  const _AnimatedHomePinPainter({required this.accent});

  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final pin = ui.Path()
      ..moveTo(23, 52)
      ..cubicTo(19, 44, 2, 30, 2, 19)
      ..cubicTo(2, 8.5, 11, 2, 23, 2)
      ..cubicTo(35, 2, 44, 8.5, 44, 19)
      ..cubicTo(44, 30, 27, 44, 23, 52)
      ..close();
    canvas.drawShadow(pin, Colors.black.withValues(alpha: 0.38), 3, true);
    canvas.drawPath(
      pin,
      Paint()
        ..color = accent
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      pin,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_AnimatedHomePinPainter oldDelegate) =>
      oldDelegate.accent != accent;
}

class CommuterDropoffMarker extends StatelessWidget {
  const CommuterDropoffMarker({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      label: 'Drop-off marker. Drag to move.',
      image: true,
      child: Container(
        width: commuterDropoffVisualSize,
        height: commuterDropoffVisualSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: dark ? Colors.white : Colors.black,
          border: dark
              ? Border.all(color: const Color(0xFF26313C), width: 2)
              : null,
          boxShadow: const [
            BoxShadow(
              color: Color(0x66000000),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          Icons.location_on_rounded,
          key: const ValueKey('commuter-dropoff-location-glyph'),
          size: 17,
          color: dark ? const Color(0xFF1C2732) : Colors.white,
        ),
      ),
    );
  }
}

class CommuterPickupMarker extends StatelessWidget {
  const CommuterPickupMarker({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      label: 'Pickup location. Drag to move.',
      image: true,
      child: Container(
        key: const ValueKey('commuter-pickup-location-marker-artwork'),
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: dark ? Colors.white : Colors.black,
          border: Border.all(
            color: dark
                ? const Color(0xFF26313C)
                : Colors.white.withValues(alpha: 0.22),
            width: 2,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x66000000),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          Icons.location_on_rounded,
          key: const ValueKey('commuter-pickup-location-glyph'),
          size: 17,
          color: dark ? const Color(0xFF1C2732) : Colors.white,
        ),
      ),
    );
  }
}

class _CartoonDropoffMarkerPainter extends CustomPainter {
  const _CartoonDropoffMarkerPainter({
    required this.fill,
    required this.outline,
  });

  final Color fill;
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 46;
    final scaleY = size.height / 54;
    canvas.save();
    canvas.scale(scaleX, scaleY);
    final pin = ui.Path()
      ..moveTo(23, 52)
      ..cubicTo(19, 45, 2, 30, 2, 19)
      ..cubicTo(2, 8, 11, 2, 23, 2)
      ..cubicTo(35, 2, 44, 8, 44, 19)
      ..cubicTo(44, 30, 27, 45, 23, 52)
      ..close();
    canvas.drawShadow(pin, Colors.black.withValues(alpha: 0.35), 3, true);
    canvas.drawPath(
      pin,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF766A), Color(0xFFE4483E), Color(0xFFBD302D)],
        ).createShader(const Rect.fromLTWH(0, 0, 46, 54)),
    );
    canvas.drawPath(
      pin,
      Paint()
        ..color = outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2,
    );

    canvas.drawCircle(
      const Offset(23, 19),
      12,
      Paint()..color = const Color(0xFFFFFDFC),
    );
    canvas.drawCircle(
      const Offset(23, 19),
      12,
      Paint()
        ..color = const Color(0xFFB92E2A).withValues(alpha: 0.32)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    final pole = Paint()
      ..color = const Color(0xFFC52F2B)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(20, 26), const Offset(20, 12), pole);
    final flag = ui.Path()
      ..moveTo(21.5, 13)
      ..lineTo(29.5, 14.5)
      ..lineTo(26.5, 18)
      ..lineTo(21.5, 17)
      ..close();
    canvas.drawPath(
      flag,
      Paint()
        ..color = fill
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      const Offset(20, 26),
      1.8,
      Paint()..color = const Color(0xFFC52F2B),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CartoonDropoffMarkerPainter oldDelegate) =>
      fill != oldDelegate.fill || outline != oldDelegate.outline;
}
