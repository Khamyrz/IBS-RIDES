part of '../main.dart';

/// The screen a sign-in lands on, for both roles: who is using the app, whether
/// a ride is running or has just closed, the one tap that reaches the map, and
/// the trips behind them.
///
/// The map is deliberately not the opening screen. A Commuter reaches it by
/// booking and a Rider by going online, which is what [_openMapStage] does; the
/// map tab itself keeps every behaviour it had, including the ride chat head and
/// the sheet that collapses when a request is accepted.
///
/// Fares, earnings and online hours are absent because this backend records
/// none of them. Every figure here is read out of the ride history, the
/// availability state, the points balance, or the inbox the refresh already
/// fetched.
enum _BookingsFilterMode { date, month, year }

enum _CommuterBookingsTab { upcoming, completed, cancelled }

extension _RideOverviewView on _RoleHomeState {
  Widget buildCommuterOverview() => _overviewBody(
    status: const SizedBox.shrink(),
    showCommuterSearch: true,
    tiles: [
      _OverviewTile(
        icon: Icons.add_road,
        label: 'Ride',
        imageAsset: 'assets/ride.png',
        accent: true,
        enabled: !_hasImminentScheduledRide,
        onTap: _openCommuterBooking,
      ),
      _OverviewTile(
        icon: Icons.shopping_bag_outlined,
        label: 'Errands',
        imageAsset: 'assets/errands.png',
        onTap: _openCommuterBooking,
      ),
      _OverviewTile(
        icon: Icons.calendar_month_rounded,
        label: 'Reserve',
        imageAsset: 'assets/reserve.png',
        onTap: _showCommuterBookingsSheet,
        accent: true,
      ),
      _OverviewTile(
        icon: Icons.vpn_key_outlined,
        label: 'Rent',
        imageAsset: 'assets/rent.png',
        onTap: _openCommuterBooking,
      ),
    ],
  );

  Widget buildRiderOverview() => _overviewBody(
    status: _riderOverviewStatus(),
    riderOfflineControl: _RiderGoOfflineControl(
      online: _online,
      onGoOnline: () {
        _permissionPromptUsed = false;
        unawaited(_changeAvailability());
      },
      onGoOffline: () => unawaited(_goOfflineFromMenu()),
    ),
    tiles: [
      _OverviewTile(
        icon: Icons.sensors,
        label: 'Find a Passenger',
        tone: _online ? _kStateVehicle : null,
        enabled: _online,
        onTap: _openMapStage,
      ),
      _OverviewTile(
        icon: Icons.calendar_month_rounded,
        label: 'Reserve',
        imageAsset: 'assets/reserve.png',
        onTap: _showBookingsCalendar,
      ),
    ],
  );

  // ---------------------------------------------------------------------------
  // SHELL
  // ---------------------------------------------------------------------------
  Widget _overviewBody({
    required Widget status,
    required List<_OverviewTile> tiles,
    Widget? riderOfflineControl,
    bool showCommuterServices = false,
    bool showCommuterSearch = false,
  }) {
    return Container(
      key: const ValueKey('role-overview-page'),
      color: _surfaceOf(context),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final contentWidth = min(constraints.maxWidth, 640.0);
            final horizontalPadding = contentWidth >= 600 ? 24.0 : 16.0;
            return Center(
              child: SizedBox(
                width: contentWidth,
                height: constraints.maxHeight,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    SingleChildScrollView(
                      key: const ValueKey('role-overview-scroll'),
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        12,
                        horizontalPadding,
                        8,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: max(0.0, constraints.maxHeight - 20),
                        ),
                        child: IntrinsicHeight(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _overviewHeader(),
                              const SizedBox(height: 14),
                              _overviewPointsCard(),
                                if (showCommuterSearch) ...[
                                  const SizedBox(height: 12),
                                  _commuterOverviewSearch(),
                                  const SizedBox(height: 14),
                                  _commuterOverviewPreviousPlaces(),
                                  const SizedBox(height: 18),
                                ] else ...[
                                const SizedBox(height: 16),
                                status,
                                const SizedBox(height: 20),
                              ],
                              if (!showCommuterSearch) const Spacer(),
                              _overviewSection('Quick actions'),
                              _overviewTileRow(tiles),
                              if (riderOfflineControl != null) ...[
                                const SizedBox(height: 14),
                                riderOfflineControl,
                              ],
                              if (showCommuterServices) ...[
                                const SizedBox(height: 22),
                                _overviewSection('Services'),
                                _commuterServiceGrid(),
                              ],
                              if (_error case final error?) ...[
                                const SizedBox(height: 12),
                                _MobileErrorBanner(
                                  error,
                                  onDismiss: _dismissDashboardError,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (_canSwitchAccountRoles)
                      Positioned(
                        right: 16,
                        bottom: 10,
                        child: _AccountSwitchControl(
                          currentRole: _role == 'CLP' ? 'Rider' : 'Commuter',
                          targetRole: _role == 'CLP' ? 'Commuter' : 'Rider',
                          onSwitched: (role) => unawaited(
                            _switchAccountRole(role == 'Rider' ? 'CLP' : 'CLB'),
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
    );
  }

  Widget _scheduledRideCard(Map<String, dynamic> ride) {
    final scheduledPickup = _parseUtcTimestamp(ride['scheduled_pickup_at']);
    final otherName = _role == 'CLP'
        ? [ride['commuter_first_name'], ride['commuter_last_name']]
        : [ride['rider_first_name'], ride['rider_last_name']];
    final name = otherName
        .whereType<String>()
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .join(' ');
    final pickup = ride['pickup_label'] as String? ?? 'Pickup location';
    final destination = ride['destination_label'] as String? ?? 'Destination';

    return KeyedSubtree(
      key: ValueKey('overview-scheduled-ride-${_intValue(ride['id'])}'),
      child: _IoCard(
        radius: 16,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.schedule_rounded,
                  color: _accentOf(context),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Scheduled ride',
                    style: TextStyle(
                      color: _inkOf(context),
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              scheduledPickup == null
                  ? 'Pickup time pending'
                  : _formatScheduledPickup(scheduledPickup),
              key: const ValueKey('overview-scheduled-ride-pickup-time'),
              style: TextStyle(
                color: _accentOf(context),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (name.isNotEmpty) ...[
              const SizedBox(height: 3),
              Text(
                'With $name',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: _mutedOf(context), fontSize: 12),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              '$pickup  →  $destination',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: _inkOf(context), fontSize: 12),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                key: ValueKey(
                  'overview-cancel-scheduled-ride-${_intValue(ride['id'])}',
                ),
                onPressed: _busy ? null : () => _confirmRideCancel(ride),
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                  visualDensity: VisualDensity.compact,
                ),
                icon: const Icon(Icons.close, size: 17),
                label: const Text('Cancel scheduled ride'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _overviewHeader() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
    child: Row(
      children: [
        // The drawer's other half. The swipe gesture is the intended way in and
        // stays invisible until it is known, so the screen a person lands on
        // says where Messages, Notifications and Ride History went.
        Tooltip(
          message: 'Messages, Notifications, Ride History',
          child: _IoCard(
            radius: 14,
            fill: _surfaceOf(context),
            onTap: () => _scaffoldKey.currentState?.openDrawer(),
            child: SizedBox(
              width: 40,
              height: 40,
              child: Center(
                child: Icon(
                  Icons.menu_open,
                  size: 20,
                  color: _accentOf(context),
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
                _overviewGreeting,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _inkOf(context),
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  Icon(
                    Icons.location_on_rounded,
                    size: 13,
                    color: _accentOf(context),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      _overviewLocationLine,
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
            ],
          ),
        ),
      ],
    ),
  );

  /// A plain circle with a hairline edge. iOS puts no plate under an avatar, so
  /// the photo sits directly on the card.
  Widget _overviewAvatar() {
    final photoUrl = _photoUrl(_photoPath);
    final fallback = Icon(
      _role == 'CLP' ? Icons.two_wheeler : Icons.person,
      size: 22,
      color: _accentOf(context),
    );
    final face = photoUrl == null
        ? fallback
        : Image.network(
            photoUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => fallback,
          );
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _tintOf(context),
        border: Border.all(color: _hairlineOf(context)),
      ),
      child: ClipOval(child: Center(child: face)),
    );
  }

  Widget _commuterOverviewSearch() => Container(
    key: const ValueKey('commuter-home-search-card'),
    height: 64,
    decoration: BoxDecoration(
      color: _surfaceOf(context),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: _hairlineOf(context)),
    ),
    child: Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: _openCommuterBooking,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: _accentOf(context).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(Icons.search_rounded, color: _accentOf(context)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Where to?',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _inkOf(context),
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _destinationLabel?.isNotEmpty == true
                          ? _destinationLabel!
                          : 'Search a destination',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: _mutedOf(context), fontSize: 11),
                    ),
                  ],
                ),
              ),
              InkWell(
                key: const ValueKey('commuter-home-search-schedule'),
                onTap: _busy ? null : _openSchedulePicker,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  height: 38,
                  constraints: const BoxConstraints(minWidth: 64),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _recessOf(context),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 16,
                        color: _mutedOf(context),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _scheduledPickupAt == null
                            ? 'Now'
                            : _scheduleClockLabel(
                                _scheduledPickupAt!.toLocal(),
                              ),
                        style: TextStyle(
                          color: _inkOf(context),
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              _CommuterSearchMiniMap(
                center: _destination ?? _currentLocation ?? _mapCenter,
                dark: Theme.of(context).brightness == Brightness.dark,
                onTap: _openMapStage,
              ),
            ],
          ),
        ),
      ),
    ),
  );

  List<Map<String, dynamic>> _commuterPreviousDestinations() {
    final places = <Map<String, dynamic>>[];
    final labelsSeen = <String>{};

    for (final ride in _rides.reversed) {
      if (normalizeRideStatus(ride['status']) != 'Completed') continue;

      final label = ride['destination_label'];
      if (label is! String || label.trim().isEmpty) continue;
      if (!labelsSeen.add(label.trim().toLowerCase())) continue;

      final point = _coordinatePoint(
        ride['destination_latitude'],
        ride['destination_longitude'],
      );
      if (point == null) continue;

      final pickupLabel = (ride['pickup_label'] as String? ?? '').trim();

      places.add({
        'ride_id': _intValue(ride['id']),
        'pickup_label': pickupLabel,
        'label': label.trim(),
        'latitude': point.latitude,
        'longitude': point.longitude,
      });
      if (places.length == 5) break;
    }

    return places;
  }

  Widget _commuterOverviewPreviousPlaces() {
    final places = _commuterPreviousDestinations();
    return Column(
      key: const ValueKey('commuter-home-previous-places'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Places I went',
          style: TextStyle(
            color: _mutedOf(context),
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        if (places.isEmpty)
          InkWell(
            onTap: _openCommuterBooking,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              height: 98,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: _surfaceOf(context),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _hairlineOf(context)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _accentOf(context).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.route_rounded,
                      size: 20,
                      color: _accentOf(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'No recent places yet',
                          style: TextStyle(
                            color: _inkOf(context),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Your completed rides will appear here. Tap to book.',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: _mutedOf(context),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: _mutedOf(context),
                  ),
                ],
              ),
            ),
          )
        else
          SizedBox(
            height: 98,
            child: LayoutBuilder(
            builder: (context, constraints) {
              final itemWidth = places.length > 1
                  ? max(260.0, constraints.maxWidth - 28)
                  : constraints.maxWidth;
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: places.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final place = places[index];
                  final destinationLabel = place['label'] as String;
                  final pickupLabel =
                      (place['pickup_label'] as String? ?? '').trim();
                  return SizedBox(
                    width: itemWidth,
                    child: _FromToRouteCard(
                      pickupLabel: pickupLabel,
                      destinationLabel: destinationLabel,
                      onTap: () => _chooseDestinationSuggestion(place),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _overviewSection(String label, {VoidCallback? onTap}) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            color: _mutedOf(context),
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
          ),
        ),
        const Spacer(),
        if (onTap != null)
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Text(
                'See all',
                style: TextStyle(
                  color: _accentOf(context),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _overviewTileRow(List<_OverviewTile> tiles) => SizedBox(
    key: const ValueKey('overview-quick-actions'),
    height: 118,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(right: 2),
      itemCount: tiles.length,
      separatorBuilder: (_, _) => const SizedBox(width: 10),
      itemBuilder: (context, index) =>
          SizedBox(width: 138, child: _OverviewTileView(tile: tiles[index])),
    ),
  );

  Widget _commuterServiceGrid() {
    const services = <({IconData icon, String label})>[
      (icon: Icons.directions_car_filled_outlined, label: 'Ride Service'),
      (icon: Icons.shopping_bag_outlined, label: 'Errand Service'),
      (icon: Icons.local_shipping_outlined, label: 'Moving Service'),
      (icon: Icons.key_outlined, label: 'Rent Service'),
    ];

    return Column(
      children: [
        for (var row = 0; row < services.length; row += 2) ...[
          if (row > 0) const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _CommuterServiceCard(
                  icon: services[row].icon,
                  label: services[row].label,
                  onTap: row == 0 ? _openCommuterBooking : null,
                  key: row == 0
                      ? const ValueKey('commuter-ride-service-card')
                      : null,
                ),
              ),
              const SizedBox(width: 10),
              if (row + 1 < services.length)
                Expanded(
                  child: _CommuterServiceCard(
                    icon: services[row + 1].icon,
                    label: services[row + 1].label,
                  ),
                ),
              if (row + 1 >= services.length) const Spacer(),
            ],
          ),
        ],
      ],
    );
  }

  String _overviewPointsStamp(Object? value) {
    final at = _parseUtcTimestamp(value)?.toLocal();
    if (at == null) return '';

    return '${at.day} ${_kMonthNames[at.month - 1]} · ${_chatTimeLabel(at)}';
  }

  bool get _canSwitchAccountRoles {
    if (_role == 'CLB') return true;
    final roles = widget.user['available_roles'];
    return roles is List && roles.contains('CLB');
  }

  Future<void> _switchAccountRole(String role) async {
    try {
      if (role == 'CLP' && _role == 'CLB') {
        final application = await widget.api.riderRegistration();
        if (!mounted) return;
        final status = application?['status'];
        if (status == 'Approved') {
          final noticeKey =
              'ibs-rider-approval-success-shown-${widget.user['id']}';
          var approvalNoticeShown = false;
          try {
            approvalNoticeShown =
                await widget.storage.readPersistent(noticeKey) == 'true';
          } on PlatformException {
            _showRoleSwitchMessage(
              'The approval notice preference could not be read.',
            );
          }
          if (!approvalNoticeShown) {
            await _showRiderApplicationStatusDialog(
              context,
              title: 'Rider Application Approved!',
              subtitle: 'Your Rider application has been approved.',
              status: 'APPROVED',
              icon: Icons.check_rounded,
              tone: _kStateVehicle,
            );
            try {
              await widget.storage.writePersistent(noticeKey, 'true');
            } on PlatformException {
              _showRoleSwitchMessage(
                'The approval notice may appear again because its preference could not be saved.',
              );
            }
          }
          if (!mounted) return;
          final user = await widget.api.switchAccountRole('CLP');
          if (!mounted) return;
          await widget.onRoleChanged?.call(user);
          return;
        }
        if (status == 'Pending') {
          await _showRiderApplicationStatusDialog(
            context,
            title: 'Approval Pending',
            subtitle: 'Your Rider application is awaiting NAV approval.',
            status: 'PENDING REVIEW',
            icon: Icons.schedule_rounded,
            tone: const Color(0xFF946200),
          );
          return;
        }
        final onRegistrationRequested = widget.onRiderRegistrationRequested;
        if (onRegistrationRequested != null) {
          onRegistrationRequested(widget.user);
        } else {
          _showRoleSwitchMessage(
            'Rider registration is unavailable. Please try again later.',
          );
        }
        return;
      }

      final user = await widget.api.switchAccountRole(role);
      await widget.onRoleChanged?.call(user);
    } on ApiException catch (error) {
      if (mounted) _showRoleSwitchMessage(error.message);
    } on FormatException catch (error) {
      if (mounted) _showRoleSwitchMessage(error.message);
    } on TimeoutException {
      if (mounted) {
        _showRoleSwitchMessage('The account switch request timed out.');
      }
    }
  }

  void _showRoleSwitchMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// The balance a ride is charged to, and the loudest thing on this screen: a
  /// filled card in the wallet idiom, the figure at 34 pt, the newest movement
  /// tagged in the corner. Negative means the account owes, and the card wears
  /// the alert tone instead of blue to say so. Tapping opens the ledger.
  Widget _overviewPointsCard() {
    if (_role == 'CLB' || _role == 'CLP') {
      const heroTag = 'overview-wallet-card';
      return _CommuterWalletCard(
        month: _kMonthNames[DateTime.now().month - 1],
        balance: '₱$_pointsBalance',
        accountLabel: _role == 'CLP' ? 'RIDER' : 'PASSENGER',
        showBalanceVisibilityToggle: true,
        config: _walletCardConfig,
        heroTag: heroTag,
        onTap: () => _openWalletCardDetail(heroTag: heroTag),
      );
    }

    final owing = _pointsValue < 0;
    final tone = owing ? _kStateAlert : _accentOf(context);
    final movement = _pointsTransactions.isEmpty
        ? null
        : _pointsTransactions.first;
    final hint = owing
        ? 'Each ride is still charged while the balance is negative.'
        : movement == null
        ? 'An administrator has to add points to this account.'
        : 'Last movement ${_overviewPointsStamp(movement['created_at'])} · tap for the '
              'ledger';
    final last = movement == null
        ? null
        : '${movement['entry_type'] == 'Credit' ? '+' : '-'}'
              '${movement['amount'] ?? '0.00'}';

    return _IoCard(
      radius: 24,
      fill: tone,
      edge: Colors.white.withValues(alpha: 0.16),
      onTap: () => _selectTab(_kNavProfile),
      padding: const EdgeInsets.fromLTRB(18, 15, 12, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                owing ? Icons.trending_down : Icons.co_present_rounded,
                size: 17,
                color: Colors.white,
              ),
              const SizedBox(width: 7),
              Text(
                owing ? 'POINTS IN DEBT' : 'POINTS',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                ),
              ),
              const Spacer(),
              if (last != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.20),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(
                    '$last pts',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  _pointsBalance,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1.2,
                    height: 1.05,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(left: 5, bottom: 6),
                child: Text(
                  'pts',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: _topupAddButton(onFilled: true),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  hint,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 12.5,
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.arrow_forward_ios,
                size: 12,
                color: Colors.white.withValues(alpha: 0.88),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // STATUS CARDS
  // ---------------------------------------------------------------------------
  Widget _bookingCalendarGrid({
    required List<Map<String, dynamic>> scheduled,
    required DateTime selected,
    required DateTime today,
    required DateTime latest,
    required ValueChanged<DateTime> onSelected,
  }) {
    final month = DateTime(selected.year, selected.month);
    final firstWeekdayOffset = month.weekday - 1;
    final gridStart = month.subtract(Duration(days: firstWeekdayOffset));
    final canPrevious = month.isAfter(DateTime(today.year, today.month));
    final canNext = month.isBefore(DateTime(latest.year, latest.month));

    List<Map<String, dynamic>> ridesOn(DateTime date) =>
        scheduled.where((ride) {
          final pickup = _parseUtcTimestamp(ride['scheduled_pickup_at'])
              ?.toLocal();
          return pickup != null &&
              DateUtils.isSameDay(DateUtils.dateOnly(pickup), date);
        }).toList();

    return Column(
      key: const ValueKey('commuter-rider-bookings-calendar-grid'),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              IconButton(
                key: const ValueKey('bookings-calendar-previous-month'),
                tooltip: 'Previous month',
                onPressed: canPrevious
                    ? () {
                        final previous = DateTime(month.year, month.month - 1);
                        onSelected(DateTime(previous.year, previous.month, 1));
                      }
                    : null,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${month.year} ${_kMonthNames[month.month - 1]}',
                      key: const ValueKey('bookings-calendar-month-name'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _inkOf(context),
                        fontSize: 19,
                        height: 1,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _kMonthNames[month.month - 1],
                      key: const ValueKey('bookings-calendar-year'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _mutedOf(context),
                        fontSize: 12,
                        height: 1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const ValueKey('bookings-calendar-next-month'),
                tooltip: 'Next month',
                onPressed: canNext
                    ? () {
                        final next = DateTime(month.year, month.month + 1);
                        onSelected(DateTime(next.year, next.month, 1));
                      }
                    : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          key: const ValueKey('bookings-calendar-weekdays'),
          children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
              .map(
                (label) => Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _mutedOf(context),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 6),
        GridView.builder(
          key: ValueKey('bookings-grid-${month.year}-${month.month}-6week'),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 2,
            crossAxisSpacing: 2,
            mainAxisExtent: 42,
          ),
          itemCount: 42,
          itemBuilder: (context, index) {
            final date = DateUtils.dateOnly(
              gridStart.add(Duration(days: index)),
            );
            final outsideMonth = date.month != month.month;
            final rides = outsideMonth
                ? const <Map<String, dynamic>>[]
                : ridesOn(date);
            final booked = rides.isNotEmpty;
            final isSelected = DateUtils.isSameDay(date, selected);
            final isPast = date.isBefore(today);
            final enabled = booked && !isPast && !outsideMonth;
            final amber = const Color(0xFFF59E0B);

            return Semantics(
              key: ValueKey(
                'booking-date-${date.year}-${date.month}-${date.day}',
              ),
              label: '${date.day}${booked ? ', scheduled ride' : ''}',
              button: enabled,
              selected: isSelected,
              child: InkWell(
                key: ValueKey(
                  'booking-date-tap-${date.year}-${date.month}-${date.day}',
                ),
                onTap: enabled ? () => onSelected(date) : null,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected && booked
                        ? amber
                        : isSelected
                        ? amber.withValues(alpha: 0.16)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${date.day}',
                        style: TextStyle(
                          color: isSelected && booked
                              ? Colors.white
                              : outsideMonth
                              ? _mutedOf(context).withValues(alpha: 0.38)
                              : isPast
                              ? _mutedOf(context).withValues(alpha: 0.52)
                              : _inkOf(context),
                          fontSize: 13,
                          fontWeight: booked || isSelected
                              ? FontWeight.w900
                              : FontWeight.w600,
                        ),
                      ),
                      if (booked) ...[
                        const SizedBox(height: 3),
                        Row(
                          key: ValueKey(
                            'booking-bars-${date.year}-${date.month}-${date.day}',
                          ),
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (isSelected)
                              Container(
                                width: 5,
                                height: 5,
                                margin: const EdgeInsets.only(right: 3),
                                decoration: const BoxDecoration(
                                  color: Color(0xFF22C55E),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            for (var i = 0; i < rides.length && i < 3; i++)
                              Container(
                                width: 12,
                                height: 3,
                                margin: EdgeInsets.only(left: i == 0 ? 0 : 2),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white
                                      : _accentOf(context),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Future<void> _showCommuterBookingsSheet() async {
    var activeTab = _CommuterBookingsTab.upcoming;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: _surfaceOf(context),
      shape: _kModalSheetShape,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          final upcoming = <Map<String, dynamic>>[];
          final completed = <Map<String, dynamic>>[];
          final cancelled = <Map<String, dynamic>>[];

          for (final ride in _rides) {
            final status = normalizeRideStatus(ride['status']);
            if (status == 'Completed') {
              completed.add(ride);
            } else if (status == 'Cancelled') {
              cancelled.add(ride);
            } else if (status == 'Scheduled' ||
                status == 'Pending' ||
                status == 'Accepted' ||
                status == 'In Progress') {
              upcoming.add(ride);
            }
          }

          upcoming.sort((a, b) {
            final aa = _parseUtcTimestamp(a['scheduled_pickup_at']);
            final bb = _parseUtcTimestamp(b['scheduled_pickup_at']);
            return (aa ?? DateTime(2100)).compareTo(bb ?? DateTime(2100));
          });

          final visibleRides = switch (activeTab) {
            _CommuterBookingsTab.upcoming => upcoming,
            _CommuterBookingsTab.completed => completed,
            _CommuterBookingsTab.cancelled => cancelled,
          };

          Widget tabPill({
            required String label,
            required int count,
            required _CommuterBookingsTab tab,
          }) {
            final selected = activeTab == tab;
            final ink = _inkOf(context);
            final surface = _surfaceOf(context);
            final muted = _mutedOf(context);
            return InkWell(
              key: ValueKey('commuter-bookings-tab-${tab.name}'),
              onTap: () => setSheetState(() => activeTab = tab),
              borderRadius: BorderRadius.circular(999),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: selected ? ink : surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: selected ? ink : _hairlineOf(context),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: selected ? surface : ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$count',
                      style: TextStyle(
                        color: selected
                            ? surface.withValues(alpha: 0.72)
                            : muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return FractionallySizedBox(
            heightFactor: 0.92,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: _mutedOf(context).withValues(alpha: 0.28),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Bookings',
                          key: const ValueKey('commuter-bookings-sheet-title'),
                          style: TextStyle(
                            color: _inkOf(context),
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.6,
                            height: 1.1,
                          ),
                        ),
                      ),
                      InkWell(
                        key: const ValueKey('commuter-bookings-add-button'),
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          _openCommuterBooking();
                        },
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _surfaceOf(context),
                            border: Border.all(color: _hairlineOf(context)),
                          ),
                          child: Icon(
                            Icons.add_rounded,
                            size: 20,
                            color: _inkOf(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      tabPill(
                        label: 'Upcoming',
                        count: upcoming.length,
                        tab: _CommuterBookingsTab.upcoming,
                      ),
                      const SizedBox(width: 8),
                      tabPill(
                        label: 'Completed',
                        count: completed.length,
                        tab: _CommuterBookingsTab.completed,
                      ),
                      const SizedBox(width: 8),
                      tabPill(
                        label: 'Cancelled',
                        count: cancelled.length,
                        tab: _CommuterBookingsTab.cancelled,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                  child: Text(
                    '${visibleRides.length} ${visibleRides.length == 1 ? 'ride' : 'rides'}',
                    style: TextStyle(
                      color: _mutedOf(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: visibleRides.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.calendar_today_rounded,
                                  size: 36,
                                  color: _mutedOf(context),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  switch (activeTab) {
                                    _CommuterBookingsTab.upcoming =>
                                      'No upcoming bookings',
                                    _CommuterBookingsTab.completed =>
                                      'No completed bookings',
                                    _CommuterBookingsTab.cancelled =>
                                      'No cancelled bookings',
                                  },
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: _inkOf(context),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  activeTab == _CommuterBookingsTab.upcoming
                                      ? 'Tap + to schedule or book a ride.'
                                      : 'Your ${activeTab.name} rides will appear here.',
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
                          padding: const EdgeInsets.fromLTRB(20, 2, 20, 24),
                          itemCount: visibleRides.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final ride = visibleRides[index];
                            return _CommuterBookingCard(
                              ride: ride,
                              riderPhotoUrl: _photoUrl(
                                ride['rider_photo_path'],
                              ),
                              vehiclePhotoUrl: _photoUrl(
                                ride['vehicle_photo_path'],
                              ),
                              scheduledLabel: () {
                                final pickup = _parseUtcTimestamp(
                                  ride['scheduled_pickup_at'],
                                );
                                if (pickup != null) {
                                  return _formatScheduledPickup(pickup);
                                }
                                final created = _parseUtcTimestamp(
                                  ride['created_at'],
                                );
                                return created == null
                                    ? normalizeRideStatus(ride['status'])
                                    : _formatScheduledPickup(created);
                              }(),
                              canCancel:
                                  activeTab == _CommuterBookingsTab.upcoming &&
                                  !_busy,
                              onCancel: () async {
                                Navigator.of(sheetContext).pop();
                                await _confirmRideCancel(ride);
                              },
                              onViewDetails: () {
                                Navigator.of(sheetContext).pop();
                                final status = normalizeRideStatus(
                                  ride['status'],
                                );
                                if (status == 'Accepted' ||
                                    status == 'In Progress' ||
                                    status == 'Pending') {
                                  _openMapStage();
                                } else {
                                  unawaited(_showCommuterBookingDetails(ride));
                                }
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _showCommuterBookingDetails(Map<String, dynamic> ride) async {
    final status = normalizeRideStatus(ride['status']);
    final scheduledPickup = _parseUtcTimestamp(ride['scheduled_pickup_at']);
    final riderName = [ride['rider_first_name'], ride['rider_last_name']]
        .whereType<String>()
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .join(' ');
    final pickup = (ride['pickup_label'] as String? ?? '').trim();
    final destination = (ride['destination_label'] as String? ?? '').trim();

    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      backgroundColor: _surfaceOf(context),
      shape: _kModalSheetShape,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Trip details',
                    style: TextStyle(
                      color: _inkOf(context),
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Status: $status',
              style: TextStyle(
                color: _accentOf(context),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (scheduledPickup != null) ...[
              const SizedBox(height: 4),
              Text(
                _formatScheduledPickup(scheduledPickup),
                style: TextStyle(color: _mutedOf(context), fontSize: 13),
              ),
            ],
            const SizedBox(height: 10),
            Text(
              riderName.isEmpty ? 'Rider assigned soon' : 'Rider: $riderName',
              style: TextStyle(
                color: _inkOf(context),
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'From: ${pickup.isEmpty ? 'Pickup location' : pickup}',
              style: TextStyle(color: _inkOf(context), fontSize: 13),
            ),
            const SizedBox(height: 6),
            Text(
              'To: ${destination.isEmpty ? 'Destination' : destination}',
              style: TextStyle(color: _inkOf(context), fontSize: 13),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                Navigator.of(sheetContext).pop();
                _selectTab(_kNavHistory);
              },
              style: FilledButton.styleFrom(
                backgroundColor: _inkOf(context),
                foregroundColor: _surfaceOf(context),
                minimumSize: const Size.fromHeight(46),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Open Trip History'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showBookingsCalendar() async {
    final now = DateTime.now();
    final today = DateUtils.dateOnly(now);
    final scheduled =
        _rides.where((ride) {
          if (normalizeRideStatus(ride['status']) != 'Scheduled') return false;
          return _parseUtcTimestamp(ride['scheduled_pickup_at']) != null;
        }).toList()..sort((a, b) {
          final aa = _parseUtcTimestamp(a['scheduled_pickup_at']);
          final bb = _parseUtcTimestamp(b['scheduled_pickup_at']);
          return (aa ?? DateTime(2100)).compareTo(bb ?? DateTime(2100));
        });

    var selected = today;
    for (final ride in scheduled) {
      final pickup = _parseUtcTimestamp(ride['scheduled_pickup_at'])?.toLocal();
      if (pickup != null && !DateUtils.dateOnly(pickup).isBefore(today)) {
        selected = DateUtils.dateOnly(pickup);
        break;
      }
    }

    DateTime latest = today.add(const Duration(days: 30));
    for (final ride in scheduled) {
      final pickup = _parseUtcTimestamp(ride['scheduled_pickup_at'])?.toLocal();
      if (pickup != null && DateUtils.dateOnly(pickup).isAfter(latest)) {
        latest = DateUtils.dateOnly(pickup);
      }
    }

    var filterMode = _BookingsFilterMode.date;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: _surfaceOf(context),
      shape: _kModalSheetShape,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          final ridesInSelection = scheduled.where((ride) {
            final pickup = _parseUtcTimestamp(ride['scheduled_pickup_at'])
                ?.toLocal();
            if (pickup == null) return false;
            final date = DateUtils.dateOnly(pickup);
            return switch (filterMode) {
              _BookingsFilterMode.date => DateUtils.isSameDay(date, selected),
              _BookingsFilterMode.month =>
                date.year == selected.year && date.month == selected.month,
              _BookingsFilterMode.year => date.year == selected.year,
            };
          }).toList();

          Widget filterChip(String label, _BookingsFilterMode mode) {
            final active = filterMode == mode;
            return Expanded(
              child: Semantics(
                key: ValueKey('bookings-filter-${mode.name}'),
                button: true,
                selected: active,
                label: label,
                child: InkWell(
                  onTap: () => setSheetState(() => filterMode = mode),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    height: 42,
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
              ),
            );
          }

          String selectionLabel() => switch (filterMode) {
            _BookingsFilterMode.date => _scheduleDatePillLabel(selected, now),
            _BookingsFilterMode.month =>
              '${_kMonthNames[selected.month - 1]} ${selected.year}',
            _BookingsFilterMode.year => '${selected.year}',
          };

          return FractionallySizedBox(
            heightFactor: 0.82,
            child: Stack(
              children: [
                Column(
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
                      padding: const EdgeInsets.fromLTRB(20, 10, 12, 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Bookings',
                              key: const ValueKey(
                                'commuter-rider-bookings-sheet',
                              ),
                              style: TextStyle(
                                color: _inkOf(context),
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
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
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                        children: [
                          Container(
                            key: const ValueKey('bookings-filter-bar'),
                            width: double.infinity,
                            height: 52,
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: _raisedOf(context),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: _hairlineOf(context)),
                            ),
                            child: Row(
                              children: [
                                filterChip('Date', _BookingsFilterMode.date),
                                filterChip('Month', _BookingsFilterMode.month),
                                filterChip('Year', _BookingsFilterMode.year),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          KeyedSubtree(
                            key: const ValueKey('bookings-calendar-panel'),
                            child: _IoCard(
                              radius: 14,
                              padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
                              child: switch (filterMode) {
                                _BookingsFilterMode.date =>
                                  _bookingCalendarGrid(
                                    scheduled: scheduled,
                                    selected: selected,
                                    today: today,
                                    latest: latest,
                                    onSelected: (date) => setSheetState(
                                      () => selected = DateUtils.dateOnly(date),
                                    ),
                                  ),
                                _BookingsFilterMode.month => GridView.builder(
                                  key: const ValueKey('bookings-month-grid'),
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 3,
                                        mainAxisSpacing: 6,
                                        crossAxisSpacing: 6,
                                        mainAxisExtent: 64,
                                      ),
                                  itemCount: 12,
                                  itemBuilder: (context, index) {
                                    final month = index + 1;
                                    final active = selected.month == month;
                                    final booked = scheduled.any((ride) {
                                      final pickup = _parseUtcTimestamp(
                                        ride['scheduled_pickup_at'],
                                      )?.toLocal();
                                      return pickup != null &&
                                          pickup.year == selected.year &&
                                          pickup.month == month;
                                    });
                                    return Semantics(
                                      key: ValueKey('bookings-month-$month'),
                                      button: true,
                                      selected: active,
                                      child: InkWell(
                                        onTap: () => setSheetState(() {
                                          selected = DateTime(
                                            selected.year,
                                            month,
                                            1,
                                          );
                                        }),
                                        borderRadius: BorderRadius.circular(10),
                                        child: Container(
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: active
                                                ? _accentOf(context)
                                                : _surfaceOf(context),
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            border: Border.all(
                                              color: active
                                                  ? _accentOf(context)
                                                  : _hairlineOf(context),
                                            ),
                                          ),
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                _kMonthNames[index],
                                                style: TextStyle(
                                                  color: active
                                                      ? Colors.white
                                                      : _inkOf(context),
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                              if (booked) ...[
                                                const SizedBox(height: 5),
                                                Container(
                                                  width: 18,
                                                  height: 3,
                                                  decoration: BoxDecoration(
                                                    color: active
                                                        ? Colors.white
                                                        : _accentOf(context),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          2,
                                                        ),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                _BookingsFilterMode.year => SizedBox(
                                  height: 220,
                                  child: GridView.builder(
                                    key: const ValueKey('bookings-year-grid'),
                                    shrinkWrap: true,
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 3,
                                          mainAxisSpacing: 6,
                                          crossAxisSpacing: 6,
                                          mainAxisExtent: 48,
                                        ),
                                    itemCount: today.year + 5 - 2000 + 1,
                                    itemBuilder: (context, index) {
                                      final year = today.year + 5 - index;
                                      final active = selected.year == year;
                                      return Semantics(
                                        key: ValueKey('bookings-year-$year'),
                                        button: true,
                                        selected: active,
                                        child: InkWell(
                                          onTap: () => setSheetState(() {
                                            selected = DateTime(
                                              year,
                                              selected.month,
                                              1,
                                            );
                                          }),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          child: Container(
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: active
                                                  ? _accentOf(context)
                                                  : _surfaceOf(context),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                color: active
                                                    ? _accentOf(context)
                                                    : _hairlineOf(context),
                                              ),
                                            ),
                                            child: Text(
                                              '$year',
                                              style: TextStyle(
                                                color: active
                                                    ? Colors.white
                                                    : _inkOf(context),
                                                fontSize: 13,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              },
                            ),
                          ),
                          const SizedBox(height: 8),
                          KeyedSubtree(
                            key: ValueKey(
                              'bookings-selected-summary-${selected.year}-${selected.month}-${selected.day}',
                            ),
                            child: _IoCard(
                              radius: 12,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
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
                                      switch (filterMode) {
                                        _BookingsFilterMode.date =>
                                          Icons.calendar_today_rounded,
                                        _BookingsFilterMode.month =>
                                          Icons.calendar_month_rounded,
                                        _BookingsFilterMode.year =>
                                          Icons.event_available_rounded,
                                      },
                                      size: 20,
                                      color: _accentOf(context),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          selectionLabel(),
                                          style: TextStyle(
                                            color: _inkOf(context),
                                            fontSize: 14,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          ridesInSelection.isEmpty
                                              ? 'No scheduled rides'
                                              : '${ridesInSelection.length} scheduled ride${ridesInSelection.length == 1 ? '' : 's'}',
                                          key: ValueKey(
                                            'bookings-selected-date-summary-${selected.year}-${selected.month}-${selected.day}',
                                          ),
                                          style: TextStyle(
                                            color: _mutedOf(context),
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    key: ValueKey(
                                      'bookings-ride-count-${ridesInSelection.length}',
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _raisedOf(context),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '${ridesInSelection.length} ride${ridesInSelection.length == 1 ? '' : 's'}',
                                      style: TextStyle(
                                        color: _mutedOf(context),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          for (final ride in ridesInSelection)
                            Padding(
                              key: ValueKey(
                                'bookings-detail-${_intValue(ride['id'])}-${selected.year}-${selected.month}-${selected.day}',
                              ),
                              padding: const EdgeInsets.only(bottom: 8),
                              child: SizedBox(
                                width: double.infinity,
                                child: _scheduledRideCard(ride),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: Tooltip(
                    message: _role == 'CLB' ? 'Book a ride' : 'Open map',
                    child: FloatingActionButton(
                      key: const ValueKey('bookings-calendar-action'),
                      heroTag: 'bookings-calendar-action',
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        if (_role == 'CLB') {
                          _openCommuterBooking();
                        } else {
                          _openMapStage();
                        }
                      },
                      backgroundColor: const Color(0xFF38BDF8),
                      foregroundColor: Colors.white,
                      elevation: 4,
                      child: Icon(
                        _role == 'CLB'
                            ? Icons.add_road_rounded
                            : Icons.near_me_rounded,
                        size: 24,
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

  void _openCommuterBooking() {
    _selectTab(_kNavHome);
    // Let the map tab mount (and attach its draggable-sheet controller) before
    // expanding it. Expanding in the same frame can leave a hidden sheet when
    // returning from an outcome/review modal.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _openFullCommuterBooking();
    });
  }

  void _openCommuterFavorites() {
    _showCommuterFavoritesPage();
  }

  Widget _commuterOverviewStatus() {
    final active = _activeRides.isEmpty ? null : _activeRides.first;
    if (active != null) {
      return _OverviewNotice(
        icon: Icons.two_wheeler,
        tone: _kStateWaiting,
        title: _commuterInstruction,
        subtitle: _overviewRouteText(active),
        action: 'Track on map',
        onTap: _openMapStage,
      );
    }
    final cancelled = _cancelledRide;
    if (cancelled != null) {
      return _OverviewNotice(
        icon: Icons.cancel,
        tone: _kStateAlert,
        title: 'Last ride cancelled',
        subtitle: _overviewRouteText(cancelled),
        action: 'Book another ride',
        onTap: _openCommuterBooking,
      );
    }
    final finished = _finishedRide;
    if (finished != null) {
      return _OverviewNotice(
        icon: Icons.check_circle_outline,
        tone: _kStateVehicle,
        title: 'Ride complete',
        subtitle: _overviewRouteText(finished),
        action: 'Book another ride',
        onTap: _openCommuterBooking,
      );
    }
    final pending = _rideRequests
        .where((request) => request['status'] == 'Requested')
        .firstOrNull;
    if (pending != null) {
      return _OverviewNotice(
        icon: Icons.hourglass_empty,
        tone: _kStateWaiting,
        title: 'Waiting for a Rider',
        subtitle: _overviewRouteText(pending),
        action: 'Open the map',
        onTap: _openMapStage,
      );
    }
    return _commuterOverviewDestinationSearch();
  }

  Widget _commuterOverviewDestinationSearch() {
    return Column(
      key: const ValueKey('commuter-overview-destination-search-frame'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          constraints: const BoxConstraints(minHeight: 48),
          decoration: BoxDecoration(
            color: _recessOf(context),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: _destinationFocusNode.hasFocus
                  ? _accentOf(context)
                  : _hairlineOf(context),
            ),
          ),
          child: Row(
            children: [
              const SizedBox(width: 12),
              Icon(Icons.search_rounded, color: _mutedOf(context), size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  key: const ValueKey('commuter-overview-destination-search'),
                  controller: _destinationController,
                  focusNode: _overviewDestinationFocusNode,
                  onChanged: _onDestinationQueryChanged,
                  textAlign: TextAlign.center,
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
                    hintText: _tr(widget.locale, 'search_destination'),
                    hintStyle: TextStyle(
                      color: _mutedOf(context),
                      fontSize: 13,
                    ),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              IconButton(
                key: const ValueKey('commuter-overview-destination-schedule'),
                tooltip: 'Schedule ride',
                visualDensity: VisualDensity.compact,
                onPressed: _busy ? null : _openSchedulePicker,
                icon: Icon(
                  _scheduledPickupAt == null
                      ? Icons.calendar_month_rounded
                      : Icons.event_available_rounded,
                  size: 18,
                  color: _scheduledPickupAt == null
                      ? _mutedOf(context)
                      : _accentOf(context),
                ),
              ),
              IconButton(
                tooltip: 'Center on my location',
                visualDensity: VisualDensity.compact,
                onPressed: () => unawaited(_relocate()),
                icon: Icon(
                  Icons.my_location_rounded,
                  size: 18,
                  color: _mutedOf(context),
                ),
              ),
            ],
          ),
        ),
        if (_searchingDestination) ...[
          const SizedBox(height: 8),
          LinearProgressIndicator(
            minHeight: 2,
            color: _accentOf(context),
            backgroundColor: _raisedOf(context),
          ),
        ],
        if (_destinationSuggestions.isNotEmpty) ...[
          const SizedBox(height: 8),
          KeyedSubtree(
            key: const ValueKey('commuter-overview-destination-suggestions'),
            child: _IoCard(
              radius: 14,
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
                        color: _accentOf(context),
                        size: 20,
                      ),
                      title: Text(
                        place['label'] as String? ?? 'Suggested place',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _inkOf(context),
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
                                color: _mutedOf(context),
                                fontSize: 11.5,
                              ),
                            )
                          : null,
                      trailing: _ioChevron(context, tone: _mutedOf(context)),
                      onTap: () => _chooseDestinationSuggestion(place),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  List<Map<String, dynamic>> _riderRecentDestinations() {
    final places = <Map<String, dynamic>>[];
    final labelsSeen = <String>{};

    for (final ride in _rides.reversed) {
      if (normalizeRideStatus(ride['status']) != 'Completed') continue;

      final label = ride['destination_label'];
      if (label is! String || label.trim().isEmpty) continue;
      if (!labelsSeen.add(label.trim().toLowerCase())) continue;

      places.add({
        'ride_id': _intValue(ride['id']),
        'label': label.trim(),
        'pickup_label': ride['pickup_label'] is String
            ? (ride['pickup_label'] as String).trim()
            : 'Pickup',
      });
      if (places.length == 8) break;
    }

    return places;
  }

  Widget _riderOverviewStatus() {
    final active = _activeRides.isEmpty ? null : _activeRides.first;
    if (active != null) {
      return _OverviewNotice(
        icon: Icons.timelapse,
        tone: _kStateWaiting,
        title: 'A trip is running',
        subtitle: _overviewRouteText(active),
        action: 'Track on map',
        onTap: _openMapStage,
      );
    }
    final cancelled = _cancelledRide;
    if (cancelled != null) {
      return _OverviewNotice(
        icon: Icons.cancel,
        tone: _kStateAlert,
        title: 'Last ride cancelled',
        subtitle: _overviewRouteText(cancelled),
        action: 'See your trips',
        onTap: () => _selectTab(_kNavHistory),
      );
    }
    final finished = _latestFinishedRide;
    if (finished != null) {
      return _RiderRideOverviewCard(
        ride: finished,
        title: 'Ride complete',
        icon: Icons.check_circle_outline,
        tone: _kStateVehicle,
        action: 'See your trips',
        onTap: () => _selectTab(_kNavHistory),
      );
    }
    if (_online) {
      final waiting = _nearbyRequests.length;
      return _RiderStatusBanner(
        key: const ValueKey('rider-status-banner-online'),
        online: true,
        icon: Icons.sensors,
        tone: _kStateVehicle,
        title: 'You are online',
        subtitle: waiting == 0
            ? 'Keep the map open to catch nearby requests.'
            : '$waiting ride request${waiting == 1 ? '' : 's'} nearby.',
        action: 'Open map',
        onTap: _openMapStage,
      );
    }
    return _RiderStatusBanner(
      key: const ValueKey('rider-status-banner-offline'),
      online: false,
      icon: Icons.location_off_rounded,
      tone: _kStateOffline,
      title: 'You are offline',
      subtitle: 'Go online to receive nearby ride requests.',
      action: 'Online',
      onTap: () {
        _permissionPromptUsed = false;
        unawaited(_changeAvailability());
      },
    );
  }

  // ---------------------------------------------------------------------------
  // WORDING
  // ---------------------------------------------------------------------------
  String get _overviewGreeting {
    final hour = DateTime.now().hour;
    final part = hour < 12
        ? 'Good morning'
        : hour < 18
        ? 'Good afternoon'
        : 'Good evening';
    return _displayName.isEmpty ? part : '$part, $_displayName';
  }

  String get _overviewLocationLine {
    if (_role == 'CLP') {
      final riderLabel = _riderCurrentLocationLabel?.trim() ?? '';
      if (riderLabel.isNotEmpty) return riderLabel;
    }
    final label = _commuterPickupLabel?.trim() ?? '';
    if (label.isNotEmpty) return label;
    if (_currentLocation != null) {
      return '${_currentLocation!.latitude.toStringAsFixed(5)}, '
          '${_currentLocation!.longitude.toStringAsFixed(5)}';
    }
    if (_role == 'CLP') return 'Finding place…';
    final email = widget.user['email'];
    if (email is String && email.isNotEmpty) return '$email';
    return _role == 'CLP' ? 'Rider location' : 'Current location';
  }

  String get _overviewAccountLine {
    final email = widget.user['email'];
    final role = _role == 'CLP' ? 'Rider' : 'Commuter';
    return email is String && email.isNotEmpty ? '$role · $email' : role;
  }

  /// Where the trip was going, in the words the request itself recorded.
  String _overviewRouteText(Map<String, dynamic> ride) =>
      '${ride['pickup_label'] ?? 'Pickup'} → '
      '${ride['destination_label'] ?? 'Destination'}';
}

Future<void> _showRiderApplicationStatusDialog(
  BuildContext context, {
  required String title,
  required String subtitle,
  required String status,
  required IconData icon,
  required Color tone,
}) {
  return showDialog<void>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: false,
    builder: (_) => _RiderApplicationStatusDialog(
      title: title,
      subtitle: subtitle,
      status: status,
      icon: icon,
      tone: tone,
    ),
  );
}

class _RiderApplicationStatusDialog extends StatelessWidget {
  const _RiderApplicationStatusDialog({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.icon,
    required this.tone,
  });

  final String title;
  final String subtitle;
  final String status;
  final IconData icon;
  final Color tone;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 520),
    curve: Curves.easeOutCubic,
    builder: (context, progress, _) => Opacity(
      opacity: progress,
      child: Transform.scale(
        scale: 0.94 + 0.06 * progress,
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 32,
          ),
          child: Container(
            width: min(360, MediaQuery.sizeOf(context).width - 56),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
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
                  child: Center(
                    child: Transform.scale(
                      scale:
                          0.68 +
                          0.32 *
                              Curves.easeOutBack.transform(
                                progress.clamp(0, 1),
                              ),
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
                              stops: const [0, 0.72],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: tone.withValues(alpha: 0.4),
                                blurRadius: 24,
                                offset: const Offset(0, 9),
                              ),
                            ],
                          ),
                          child: Icon(icon, size: 44, color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  title,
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
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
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
                  child: Text(
                    status,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.7,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const ValueKey('rider-application-status-done'),
                    onPressed: () => Navigator.pop(context),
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
        ),
      ),
    ),
  );
}

class RiderApplicationForm extends StatefulWidget {
  const RiderApplicationForm({
    required this.api,
    required this.user,
    required this.onBack,
    required this.onSubmitted,
    this.photoPicker,
    super.key,
  });

  final IbsRideApi api;
  final Map<String, dynamic> user;
  final VoidCallback onBack;
  final VoidCallback onSubmitted;
  final Future<Uint8List?> Function(BuildContext context)? photoPicker;

  @override
  State<RiderApplicationForm> createState() => _RiderApplicationFormState();
}

class _RiderApplicationFormState extends State<RiderApplicationForm> {
  static const _services = [
    'Motor Taxi',
    'Car Taxi',
    'Delivery',
    'Errand',
    'Moving',
  ];
  static const _photoLabels = {
    'front': 'Front',
    'left': 'Sides',
    'right': 'Sides',
    'back': 'Back',
  };

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _address;
  late final TextEditingController _age;
  late final TextEditingController _mobile;
  final _make = TextEditingController();
  final _model = TextEditingController();
  final _year = TextEditingController();
  final _plate = TextEditingController();
  final _license = TextEditingController();
  final _franchise = TextEditingController();
  final _secondaryServices = TextEditingController();
  final _passengerCount = TextEditingController(text: '1');
  final _dateFields = <String, TextEditingController>{
    'registration_valid_until': TextEditingController(),
    'drivers_license_valid_until': TextEditingController(),
    'franchise_valid_until': TextEditingController(),
  };
  final _photos = <String, Uint8List?>{
    'front': null,
    'left': null,
    'right': null,
    'back': null,
  };
  List<String> _vehicleTypes = const [];
  String? _vehicleType;
  String? _primaryService;
  String? _error;
  bool _loadingOptions = true;
  bool _submitting = false;
  int _currentStep = 0;
  int _highestStep = 0;

  @override
  void initState() {
    super.initState();
    _address = TextEditingController(text: _riderProfileValue('address'));
    _age = TextEditingController(text: _riderInitialAge());
    _mobile = TextEditingController(text: _riderProfileValue('phone'));
    for (final controller in <TextEditingController>[
      _address,
      _age,
      _mobile,
      _make,
      _model,
      _year,
      _plate,
      _license,
      _franchise,
      _passengerCount,
      ..._dateFields.values,
    ]) {
      controller.addListener(_refreshProgress);
    }
    _secondaryServices.addListener(_refreshProgress);
    unawaited(_loadVehicleTypes());
  }

  void _refreshProgress() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _address.dispose();
    _age.dispose();
    _mobile.dispose();
    _make.dispose();
    _model.dispose();
    _year.dispose();
    _plate.dispose();
    _license.dispose();
    _franchise.dispose();
    _secondaryServices.dispose();
    _passengerCount.dispose();
    for (final controller in _dateFields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadVehicleTypes() async {
    try {
      final types = await widget.api.riderRegistrationVehicleTypes();
      if (!mounted) return;
      setState(() {
        _vehicleTypes = types;
        _vehicleType = null;
        _loadingOptions = false;
        if (types.isEmpty) _error = 'No vehicle types are currently available.';
      });
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _loadingOptions = false;
          _error = error.message;
        });
      }
    } on FormatException catch (error) {
      if (mounted) {
        setState(() {
          _loadingOptions = false;
          _error = error.message;
        });
      }
    }
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required.' : null;

  String _riderFullName() {
    final parts =
        <Object?>[
              widget.user['first_name'],
              widget.user['middle_name'],
              widget.user['last_name'],
            ]
            .whereType<String>()
            .map((part) => part.trim())
            .where((part) => part.isNotEmpty);
    return parts.isEmpty ? 'Not provided' : parts.join(' ');
  }

  String _riderProfileValue(String field) {
    final value = widget.user[field];
    if (value is! String || value.trim().isEmpty) return '';
    return value.trim();
  }

  String _riderInitialAge() {
    final birthdate = widget.user['birthdate'];
    if (birthdate is! String || birthdate.isEmpty) return '';
    final parsed = DateTime.tryParse(birthdate);
    if (parsed == null) return '';
    final today = DateTime.now();
    var age = today.year - parsed.year;
    if (today.month < parsed.month ||
        (today.month == parsed.month && today.day < parsed.day)) {
      age--;
    }
    return age >= 0 && age <= 150 ? '$age' : '';
  }

  Widget _readOnlyProfileField({required String label, required String value}) {
    return _registrationField(
      InputDecorator(
        key: ValueKey('rider-profile-$label'),
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: _mutedOf(context).withValues(alpha: 0.08),
          enabled: false,
          suffixIcon: Icon(
            Icons.lock_outline_rounded,
            size: 18,
            color: _mutedOf(context),
          ),
        ),
        child: Text(
          value,
          style: TextStyle(
            color: _inkOf(context).withValues(alpha: 0.72),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _editableProfileField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required TextInputType keyboardType,
    required int maxLength,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    String? helperText,
  }) {
    return _registrationField(
      TextFormField(
        key: ValueKey(
          'rider-application-${label.toLowerCase().replaceAll(' ', '-')}',
        ),
        controller: controller,
        keyboardType: keyboardType,
        maxLength: maxLength,
        buildCounter: (
          context, {
          required currentLength,
          required isFocused,
          required int? maxLength,
        }) => null,
        inputFormatters: inputFormatters,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          helperText: helperText,
        ),
        validator: validator ?? _required,
      ),
    );
  }

  String _dateString(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  Future<void> _chooseDate(String field) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selected = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: today,
      lastDate: DateTime(today.year + 20),
    );
    if (selected == null || !mounted) return;
    setState(() => _dateFields[field]!.text = _dateString(selected));
  }

  Future<void> _choosePhoto(String side) async {
    final bytes = await (widget.photoPicker ?? _pickImageBytes)(context);
    if (bytes == null || !mounted) return;
    if (bytes.lengthInBytes > riderVehiclePhotoMaxBytes) {
      setState(() => _error = 'Each vehicle photo must be 3 MB or smaller.');
      return;
    }
    if (!isSupportedRiderPhotoBytes(bytes)) {
      setState(() => _error = 'Use a JPEG, PNG, or WebP vehicle photo.');
      return;
    }
    setState(() {
      _photos[side] = bytes;
      _error = null;
    });
  }

  Widget _registrationField(Widget child) =>
      Padding(padding: const EdgeInsets.only(bottom: 16), child: child);

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final applicationAge = int.tryParse(_age.text.trim());
    if (applicationAge == null || applicationAge < 18 || applicationAge > 100) {
      setState(() => _error = 'Enter a valid application age from 18 to 100.');
      return;
    }
    if (!RegExp(r'^\d{11}$').hasMatch(_mobile.text.trim())) {
      setState(() => _error = 'Mobile number must be exactly 11 digits.');
      return;
    }
    final missingPhotos = _photos.entries
        .where((entry) => entry.value == null)
        .map((entry) => _photoLabels[entry.key]!)
        .toList();
    if (missingPhotos.isNotEmpty) {
      setState(
        () => _error =
            'Add all four vehicle photos: ${missingPhotos.join(', ')}.',
      );
      return;
    }
    final year = int.tryParse(_year.text.trim());
    final passengers = int.tryParse(_passengerCount.text.trim());
    if (year == null || passengers == null || _vehicleType == null) {
      setState(() => _error = 'Complete the vehicle and passenger details.');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await widget.api.submitRiderRegistration(
        applicationAddress: _address.text.trim(),
        applicationAge: applicationAge,
        applicationPhone: _mobile.text.trim(),
        vehicleType: _vehicleType!,
        vehicleMake: _make.text.trim(),
        vehicleModel: _model.text.trim(),
        yearModel: year,
        plateNumber: _plate.text.trim(),
        registrationValidUntil: _dateFields['registration_valid_until']!.text,
        driversLicenseNumber: _license.text.trim(),
        driversLicenseValidUntil:
            _dateFields['drivers_license_valid_until']!.text,
        franchiseNumber: _franchise.text.trim(),
        franchiseValidUntil: _dateFields['franchise_valid_until']!.text,
        primaryService: _primaryService!,
        secondaryServices: _secondaryServices.text.trim(),
        passengerCount: passengers,
        photoFrontBase64: base64Encode(_photos['front']!),
        photoLeftBase64: base64Encode(_photos['left']!),
        photoRightBase64: base64Encode(_photos['right']!),
        photoBackBase64: base64Encode(_photos['back']!),
      );
      if (!mounted) return;
      setState(() => _submitting = false);
      await _showRiderApplicationStatusDialog(
        context,
        title: 'Rider Application Submitted!',
        subtitle: 'Submitted successfully. NAV will review your details.',
        status: 'SUBMITTED',
        icon: Icons.check_rounded,
        tone: _kStateVehicle,
      );
      if (mounted) widget.onSubmitted();
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on FormatException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on TimeoutException {
      if (mounted)
        setState(() => _error = 'The application submission timed out.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) return;
    if (_currentStep == 1 && (_vehicleType == null || _loadingOptions)) {
      setState(() => _error = 'Complete the vehicle and passenger details.');
      return;
    }
    setState(() {
      _error = null;
      _currentStep++;
      if (_currentStep > _highestStep) _highestStep = _currentStep;
    });
  }

  void _goToStep(int step) {
    if (step >= _currentStep) return;
    setState(() => _currentStep = step);
  }

  Widget _buildStepper(BuildContext context) {
    const labels = [
      'Personal information',
      'Vehicle details',
      'Services & photos',
    ];
    return Semantics(
      label: 'Rider registration step ${_currentStep + 1} of 3',
      key: const ValueKey('rider-registration-progress'),
      child: Row(
        key: const ValueKey('rider-registration-stepper'),
        children: [
          for (var index = 0; index < labels.length; index++) ...[
            if (index > 0)
              Expanded(
                child: Container(
                  key: ValueKey('rider-stepper-line-$index'),
                  height: 2,
                  color: index <= _currentStep
                      ? _accentOf(context)
                      : _mutedOf(context).withValues(alpha: 0.25),
                ),
              ),
            Expanded(
              flex: 2,
              child: InkWell(
                key: ValueKey('rider-registration-step-$index'),
                onTap: index < _currentStep ? () => _goToStep(index) : null,
                child: Semantics(
                  selected: index == _currentStep,
                  label: '${index + 1}. ${labels[index]}',
                  child: Column(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: index == _currentStep
                              ? _accentOf(context)
                              : index < _highestStep || index < _currentStep
                              ? _accentOf(context)
                              : _mutedOf(context).withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                          border: index == _currentStep
                              ? Border.all(color: _accentOf(context), width: 2)
                              : null,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: index <= _highestStep
                                ? Colors.white
                                : _inkOf(context),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        labels[index],
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: TextStyle(
                          color: index == _currentStep
                              ? _accentOf(context)
                              : _inkOf(context),
                          fontSize: 11,
                          fontWeight: index == _currentStep
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPersonalStep(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'Personal information',
        style: TextStyle(
          color: _inkOf(context),
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 12),
      _readOnlyProfileField(label: 'Full name', value: _riderFullName()),
      _editableProfileField(
        label: 'Address',
        controller: _address,
        hint: 'Enter your address',
        keyboardType: TextInputType.streetAddress,
        maxLength: 255,
      ),
      _editableProfileField(
        label: 'Age',
        controller: _age,
        hint: 'Enter your age',
        keyboardType: TextInputType.number,
        maxLength: 3,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(3),
        ],
        helperText: _age.text.isEmpty
            ? 'Prefilled from your birthdate when available.'
            : null,
        validator: (value) {
          final age = int.tryParse(value?.trim() ?? '');
          return age == null || age < 18 || age > 100
              ? 'Enter an age from 18 to 100.'
              : null;
        },
      ),
      _editableProfileField(
        label: 'Mobile number',
        controller: _mobile,
        hint: 'Enter your mobile number',
        keyboardType: TextInputType.phone,
        maxLength: 11,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(11),
        ],
        validator: (value) => RegExp(r'^\d{11}$').hasMatch(value?.trim() ?? '')
            ? null
            : 'Mobile number must be exactly 11 digits.',
      ),
    ],
  );

  Widget _buildVehicleStep(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'Vehicle details',
        style: TextStyle(
          color: _inkOf(context),
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 12),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      if (_loadingOptions)
        const Center(child: CircularProgressIndicator())
      else
        _registrationField(
          DropdownButtonFormField<String>(
            key: const ValueKey('rider-vehicle-type-dropdown'),
            initialValue: _vehicleType,
            decoration: const InputDecoration(labelText: 'Vehicle type'),
            hint: const Text('None/Blank'),
            items: [
              const DropdownMenuItem<String>(
                value: null,
                child: Text('None/Blank'),
              ),
              if (_vehicleTypes.isNotEmpty)
                ..._vehicleTypes.map(
                  (type) =>
                      DropdownMenuItem<String>(value: type, child: Text(type)),
                ),
            ],
            validator: (value) =>
                value == null ? 'Select a vehicle type.' : null,
            onChanged: _submitting || _vehicleTypes.isEmpty
                ? null
                : (value) => setState(() => _vehicleType = value),
          ),
        ),
      _registrationField(
        TextFormField(
          key: const ValueKey('rider-application-vehicle-brand'),
          controller: _make,
          decoration: const InputDecoration(labelText: 'Vehicle brand'),
          validator: _required,
        ),
      ),
      _registrationField(
        TextFormField(
          key: const ValueKey('rider-application-vehicle-model'),
          controller: _model,
          decoration: const InputDecoration(labelText: 'Vehicle model'),
          validator: _required,
        ),
      ),
      _registrationField(
        TextFormField(
          key: const ValueKey('rider-application-year-model'),
          controller: _year,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Year model'),
          validator: (value) {
            final year = int.tryParse(value ?? '');
            return year == null || year < 1900 || year > 2100
                ? 'Enter a valid year.'
                : null;
          },
        ),
      ),
      _registrationField(
        TextFormField(
          key: const ValueKey('rider-application-plate-number'),
          controller: _plate,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(labelText: 'Plate number'),
          validator: _required,
        ),
      ),
      _dateField('registration_valid_until', 'Registration valid until'),
      const SizedBox(height: 8),
      Text(
        'Driver and franchise details',
        style: TextStyle(
          color: _inkOf(context),
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 12),
      _registrationField(
        TextFormField(
          key: const ValueKey('rider-application-license-number'),
          controller: _license,
          decoration: const InputDecoration(
            labelText: 'Driver’s license number',
          ),
          validator: _required,
        ),
      ),
      _dateField('drivers_license_valid_until', 'Driver’s license valid until'),
      _registrationField(
        TextFormField(
          key: const ValueKey('rider-application-franchise-number'),
          controller: _franchise,
          decoration: const InputDecoration(labelText: 'Franchise number'),
          validator: _required,
        ),
      ),
      _dateField('franchise_valid_until', 'Franchise valid until'),
    ],
  );

  Widget _buildServicesStep(BuildContext context, bool motorTaxi) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'Service details',
        style: TextStyle(
          color: _inkOf(context),
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 12),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      _registrationField(
        DropdownButtonFormField<String>(
          key: const ValueKey('rider-primary-service-dropdown'),
          initialValue: _primaryService,
          decoration: const InputDecoration(labelText: 'Primary service'),
          items: _services
              .map(
                (service) =>
                    DropdownMenuItem(value: service, child: Text(service)),
              )
              .toList(growable: false),
          validator: (value) =>
              value == null ? 'Select your primary service.' : null,
          onChanged: _submitting
              ? null
              : (value) => setState(() {
                  _primaryService = value;
                  if (value == 'Motor Taxi') _passengerCount.text = '1';
                }),
        ),
      ),
      _registrationField(
        TextFormField(
          controller: _secondaryServices,
          decoration: const InputDecoration(
            labelText: 'Secondary services (optional)',
            hintText: 'Separate multiple services with commas',
          ),
        ),
      ),
      _registrationField(
        TextFormField(
          controller: _passengerCount,
          keyboardType: TextInputType.number,
          readOnly: motorTaxi,
          decoration: InputDecoration(
            labelText: 'Passenger count',
            helperText: motorTaxi
                ? 'Motor Taxi is limited to 1 passenger.'
                : null,
          ),
          validator: (value) {
            final count = int.tryParse(value ?? '');
            if (count == null || count < 1 || count > 50) {
              return 'Enter a passenger count from 1 to 50.';
            }
            if (motorTaxi && count != 1) {
              return 'Motor Taxi is limited to 1 passenger.';
            }
            return null;
          },
        ),
      ),
      _registrationField(
        InputDecorator(
          decoration: const InputDecoration(labelText: 'Fare type'),
          child: Text('Open Rate', style: TextStyle(color: _inkOf(context))),
        ),
      ),
      const SizedBox(height: 8),
      Text(
        'Vehicle photos',
        style: TextStyle(color: _inkOf(context), fontWeight: FontWeight.w700),
      ),
      Text(
        'Add a front, both sides, and back photo. JPEG, PNG, or WebP; up to 3 MB each.',
        style: TextStyle(color: _mutedOf(context), fontSize: 12, height: 1.4),
      ),
      const SizedBox(height: 10),
      for (var index = 0; index < _photoLabels.length; index += 2)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Expanded(child: _photoButton(_photoLabels.keys.elementAt(index))),
              const SizedBox(width: 12),
              Expanded(
                child: _photoButton(_photoLabels.keys.elementAt(index + 1)),
              ),
            ],
          ),
        ),
    ],
  );

  Widget _buildBottomActions(BuildContext context) {
    if (_currentStep == 0) {
      return FilledButton(
        key: const ValueKey('rider-registration-continue'),
        onPressed: _submitting ? null : _continue,
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        child: const Text('Continue'),
      );
    }
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            key: const ValueKey('rider-registration-back-step'),
            onPressed: _submitting
                ? null
                : () => setState(() => _currentStep--),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            child: const Text('Back'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: FilledButton(
            onPressed: _submitting || (_currentStep == 1 && _loadingOptions)
                ? null
                : (_currentStep == 2 ? _submit : _continue),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            child: _submitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(_currentStep == 2 ? 'Submit for Approval' : 'Continue'),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final motorTaxi = _primaryService == 'Motor Taxi';
    return _RiderRegistrationPage(
      onBack: widget.onBack,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                key: const ValueKey('rider-registration-intro-message'),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _accentOf(context).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.directions_bike_rounded,
                      color: _accentOf(context),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Authorized Personnel must approve your details before Rider access is enabled.',
                        style: TextStyle(
                          color: _inkOf(context),
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _buildStepper(context),
              const SizedBox(height: 16),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    key: const ValueKey('rider-registration-form-list'),
                    children: [
                      if (_currentStep == 0) _buildPersonalStep(context),
                      if (_currentStep == 1) _buildVehicleStep(context),
                      if (_currentStep == 2)
                        _buildServicesStep(context, motorTaxi),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _buildBottomActions(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dateField(String field, String label) => _registrationField(
    TextFormField(
      key: ValueKey('rider-application-$field'),
      controller: _dateFields[field],
      readOnly: true,
      onTap: _submitting ? null : () => _chooseDate(field),
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
      ),
      validator: (value) =>
          value == null || value.isEmpty ? 'Choose a validity date.' : null,
    ),
  );

  Widget _photoButton(String side) {
    final label = _photoLabels[side]!;
    return Tooltip(
      message: 'Add $label photo',
      child: OutlinedButton(
        key: ValueKey('rider-photo-$side'),
        onPressed: _submitting ? null : () => _choosePhoto(side),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(76),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _photos[side] == null
                  ? Icons.add_a_photo_outlined
                  : Icons.check_circle_outline,
              key: ValueKey('rider-photo-icon-$side'),
              size: 20,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12),
            ),
            if (_photos[side] != null) ...[
              const SizedBox(height: 2),
              Text(
                'Selected',
                key: ValueKey('rider-photo-selected-$side'),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: _accentOf(context),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AccountSwitchControl extends StatefulWidget {
  const _AccountSwitchControl({
    required this.currentRole,
    required this.targetRole,
    required this.onSwitched,
  });

  final String currentRole;
  final String targetRole;
  final ValueChanged<String> onSwitched;

  @override
  State<_AccountSwitchControl> createState() => _AccountSwitchControlState();
}

class _AccountSwitchControlState extends State<_AccountSwitchControl> {
  final GlobalKey _roleTargetKey = GlobalKey(
    debugLabel: 'account-switch-drop-target',
  );
  bool _showTarget = false;
  double _targetProximity = 0;

  void _updateTargetProximity(DragUpdateDetails details) {
    final targetContext = _roleTargetKey.currentContext;
    final renderObject = targetContext?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return;

    final targetCenter = renderObject.localToGlobal(
      renderObject.size.center(Offset.zero),
    );
    final distance = (details.globalPosition - targetCenter).distance;
    final proximity = (1 - distance / 120).clamp(0.0, 1.0);
    if ((proximity - _targetProximity).abs() < 0.02) return;
    setState(() => _targetProximity = proximity);
  }

  void _resetTargetProximity() {
    if (_targetProximity == 0) return;
    setState(() => _targetProximity = 0);
  }

  void _completeSwitch() {
    setState(() {
      _showTarget = false;
      _targetProximity = 0;
    });
    widget.onSwitched(widget.targetRole);
  }

  @override
  Widget build(BuildContext context) {
    final targetInitial = widget.targetRole == 'Commuter' ? 'P' : 'R';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      width: _showTarget ? 128 : 56,
      height: _showTarget ? 140 : 56,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (_showTarget)
            Positioned(
              right: 0,
              top: 0,
              child: DragTarget<String>(
                key: _roleTargetKey,
                onWillAcceptWithDetails: (details) =>
                    details.data == 'account-switch',
                onAcceptWithDetails: (_) => _completeSwitch(),
                builder: (context, candidates, rejected) {
                  final highlighted = candidates.isNotEmpty;
                  final accent = _accentOf(context);
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 120),
                    curve: Curves.easeOutCubic,
                    width: 128,
                    height: 68,
                    padding: const EdgeInsets.only(left: 12),
                    decoration: BoxDecoration(
                      color: _raisedOf(context),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: highlighted
                            ? accent
                            : accent.withValues(
                                alpha: 0.22 + 0.18 * _targetProximity,
                              ),
                        width: highlighted ? 2 : 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _inkOf(context).withValues(alpha: 0.10),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'SWITCH TO',
                                style: TextStyle(
                                  color: _mutedOf(context),
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.7,
                                  height: 1,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                widget.targetRole,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _inkOf(context),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  height: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _roleCircle(
                          context,
                          targetInitial,
                          highlighted: highlighted,
                          proximity: _targetProximity,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          Positioned(
            right: 0,
            bottom: 0,
            child: _showTarget
                ? Draggable<String>(
                    key: const ValueKey('account-switch-drag-handle'),
                    data: 'account-switch',
                    feedback: _dragTraceFeedback(context),
                    onDragUpdate: _updateTargetProximity,
                    onDragEnd: (_) => _resetTargetProximity(),
                    onDraggableCanceled: (_, __) => _resetTargetProximity(),
                    childWhenDragging: _currentAccountButton(context),
                    child: _currentAccountButton(
                      context,
                      key: const ValueKey('account-switch-drag-source'),
                      onPressed: () => setState(() => _showTarget = false),
                    ),
                  )
                : _currentAccountButton(
                    context,
                    onPressed: () => setState(() => _showTarget = true),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _currentAccountButton(
    BuildContext context, {
    Key? key,
    VoidCallback? onPressed,
  }) {
    final roleInitial = widget.currentRole == 'Commuter' ? 'C' : 'R';
    final content = SizedBox(
      width: 40,
      height: 40,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Center(
            child: Icon(
              Icons.account_circle_rounded,
              size: 37,
              color: Color(0xFF68737A),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: _accentOf(context),
                shape: BoxShape.circle,
                border: Border.all(color: _raisedOf(context), width: 2),
              ),
              alignment: Alignment.center,
              child: Text(
                roleInitial,
                style: TextStyle(
                  color: _onAccentOf(context),
                  fontSize: 9,
                  height: 1,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    final button = Material(
      color: _raisedOf(context),
      shape: const CircleBorder(),
      elevation: 5,
      child: onPressed != null
          ? IconButton(
              key: const ValueKey('account-switch-button'),
              onPressed: onPressed,
              tooltip: 'Switch account',
              icon: content,
            )
          : Tooltip(
              message: 'Drag up to switch to ${widget.targetRole}',
              child: Container(
                key: const ValueKey('account-switch-drag-source'),
                width: 56,
                height: 56,
                alignment: Alignment.center,
                child: content,
              ),
            ),
    );
    final labeledButton = Semantics(
      button: true,
      label:
          'Current role: ${widget.currentRole}. Switch to ${widget.targetRole}',
      child: button,
    );
    return key == null
        ? labeledButton
        : KeyedSubtree(key: key, child: labeledButton);
  }

  Widget _dragTraceFeedback(BuildContext context) => SizedBox(
    key: const ValueKey('account-switch-drag-trace'),
    width: 36,
    height: 36,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: _accentOf(context).withValues(alpha: 0.18),
        shape: BoxShape.circle,
        border: Border.all(color: _accentOf(context), width: 2),
        boxShadow: [
          BoxShadow(
            color: _accentOf(context).withValues(alpha: 0.24),
            blurRadius: 12,
            spreadRadius: 2,
          ),
        ],
      ),
    ),
  );

  Widget _roleCircle(
    BuildContext context,
    String initial, {
    bool highlighted = false,
    double proximity = 0,
  }) {
    final size = highlighted ? 68.0 : 52 + 12 * proximity;
    return Tooltip(
      message: 'Drop here to switch to ${widget.targetRole}',
      child: Material(
        key: const ValueKey('account-switch-role-circle'),
        color: _accentOf(context),
        shape: const CircleBorder(),
        elevation: highlighted ? 8 : 4 + 3 * proximity,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOutCubic,
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: highlighted ? Colors.white : _surfaceOf(context),
              width: highlighted ? 3 : 2 + proximity,
            ),
          ),
          child: Center(
            child: Text(
              initial,
              style: TextStyle(
                color: _onAccentOf(context),
                fontSize: 24 + 3 * proximity,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CommuterServiceCard extends StatelessWidget {
  const _CommuterServiceCard({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return _IoCard(
      radius: 18,
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 14),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _IoKey(icon: icon, tone: _accentOf(context), size: 40),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 2,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _inkOf(context),
              fontSize: 12,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
          if (onTap == null) ...[
            const SizedBox(height: 4),
            Text(
              'Coming soon',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _mutedOf(context),
                fontSize: 11,
                fontWeight: FontWeight.w500,
                height: 1.2,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// One of the four actions under the greeting.
class _CommuterSearchMiniMap extends StatelessWidget {
  const _CommuterSearchMiniMap({
    required this.center,
    required this.dark,
    required this.onTap,
  });

  final LatLng? center;
  final bool dark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor = dark ? const Color(0xFF1D2932) : const Color(0xFFDCEBF2);
    final roadColor = dark
        ? Colors.white.withValues(alpha: 0.14)
        : Colors.white.withValues(alpha: 0.85);
    final parkColor = dark
        ? const Color(0xFF1E3A2F)
        : const Color(0xFFBFE2CE);

    return InkWell(
      key: const ValueKey('commuter-home-search-minimap'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: SizedBox(
          width: 64,
          height: 38,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: bgColor),
              CustomPaint(
                painter: _MiniMapStubPainter(
                  roadColor: roadColor,
                  parkColor: parkColor,
                ),
              ),
              if (center != null)
                IgnorePointer(
                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: center!,
                      initialZoom: 14.5,
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.none,
                      ),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: dark
                            ? 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png'
                            : 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
                        subdomains: const ['a', 'b', 'c', 'd'],
                        userAgentPackageName: 'com.example.frontend',
                      ),
                    ],
                  ),
                ),
              Center(
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: (dark ? Colors.white : const Color(0xFF111315))
                        .withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: dark ? Colors.white : const Color(0xFF0F172A),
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

class _MiniMapStubPainter extends CustomPainter {
  const _MiniMapStubPainter({
    required this.roadColor,
    required this.parkColor,
  });

  final Color roadColor;
  final Color parkColor;

  @override
  void paint(Canvas canvas, Size size) {
    final parkPaint = Paint()..color = parkColor;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width * 0.34, size.height * 0.52),
        const Radius.circular(4),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.56,
          size.height * 0.55,
          size.width * 0.44,
          size.height * 0.45,
        ),
        const Radius.circular(4),
      ),
      parkPaint,
    );

    final roadPaint = Paint()
      ..color = roadColor
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(0, size.height * 0.36),
      Offset(size.width, size.height * 0.24),
      roadPaint,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.78),
      Offset(size.width, size.height * 0.66),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.38, 0),
      Offset(size.width * 0.28, size.height),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.74, 0),
      Offset(size.width * 0.64, size.height),
      roadPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniMapStubPainter oldDelegate) =>
      roadColor != oldDelegate.roadColor || parkColor != oldDelegate.parkColor;
}

class _CommuterLiveTripBanner extends StatefulWidget {
  const _CommuterLiveTripBanner({
    required this.activeContextKey,
    required this.minimized,
    required this.onMinimizedChanged,
    required this.ride,
    required this.details,
    required this.riderLocation,
    required this.pickupPoint,
    required this.destinationPoint,
    required this.routeMeters,
    required this.vehiclePhotoUrl,
    required this.onTap,
  });

  final String activeContextKey;
  final bool minimized;
  final ValueChanged<bool> onMinimizedChanged;
  final Map<String, dynamic> ride;
  final Map<String, dynamic>? details;
  final LatLng? riderLocation;
  final LatLng? pickupPoint;
  final LatLng? destinationPoint;
  final double? routeMeters;
  final String? vehiclePhotoUrl;
  final VoidCallback onTap;

  @override
  State<_CommuterLiveTripBanner> createState() =>
      _CommuterLiveTripBannerState();
}

class _CommuterLiveTripBannerState extends State<_CommuterLiveTripBanner> {
  late bool _minimized = widget.minimized;
  Timer? _minimizeTimer;
  Timer? _scheduledTickTimer;
  double? _initialToPickupMeters;
  String? _trackedStage;

  @override
  void initState() {
    super.initState();
    _syncBaseline();
    _syncScheduledTimer();
    if (!_minimized) {
      _scheduleMinimize();
    }
  }

  @override
  void didUpdateWidget(covariant _CommuterLiveTripBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ride['id'] != widget.ride['id']) {
      _initialToPickupMeters = null;
      _syncBaseline();
      _setMinimized(false);
      _scheduleMinimize();
    } else {
      _syncBaseline();
      if (widget.minimized != _minimized) {
        _minimized = widget.minimized;
        if (_minimized) {
          _minimizeTimer?.cancel();
        } else {
          _scheduleMinimize();
        }
      }
    }
    _syncScheduledTimer();
  }

  void _syncScheduledTimer() {
    final status = normalizeRideStatus(widget.ride['status']);
    if (status == 'Scheduled' &&
        widget.ride['scheduled_pickup_at'] != null) {
      _scheduledTickTimer ??= Timer.periodic(
        const Duration(seconds: 1),
        (_) {
          if (mounted) setState(() {});
        },
      );
    } else {
      _scheduledTickTimer?.cancel();
      _scheduledTickTimer = null;
    }
  }

  void _setMinimized(bool value) {
    if (_minimized != value) {
      setState(() => _minimized = value);
    }
    widget.onMinimizedChanged(value);
  }

  void _syncBaseline() {
    final status = normalizeRideStatus(widget.ride['status']);
    if (_trackedStage != status) {
      _trackedStage = status;
      _initialToPickupMeters = null;
    }
    if (status == 'Accepted' || status == 'Arriving') {
      final current = _currentToPickupMeters();
      if (current != null &&
          (_initialToPickupMeters == null ||
              current > _initialToPickupMeters!)) {
        _initialToPickupMeters = current;
      }
    }
  }

  double? _currentToPickupMeters() {
    if (widget.riderLocation != null && widget.pickupPoint != null) {
      return const Distance().as(
        LengthUnit.Meter,
        widget.riderLocation!,
        widget.pickupPoint!,
      );
    }
    return widget.routeMeters;
  }

  void _scheduleMinimize() {
    _minimizeTimer?.cancel();
    _minimizeTimer = Timer(const Duration(milliseconds: 2500), () {
      if (mounted && !_minimized) {
        _setMinimized(true);
      }
    });
  }

  @override
  void dispose() {
    _minimizeTimer?.cancel();
    _scheduledTickTimer?.cancel();
    super.dispose();
  }

  double _tripProgress(String status) {
    if (status == 'Completed') return 1.0;
    if (status == 'Scheduled') return 0.0;

    const distance = Distance();
    final pickup = widget.pickupPoint;
    final destination = widget.destinationPoint;
    final rider = widget.riderLocation;

    if (status == 'In Progress') {
      if (pickup != null && destination != null) {
        final totalMeters = distance.as(LengthUnit.Meter, pickup, destination);
        if (totalMeters > 0) {
          final remaining = widget.routeMeters ??
              (rider != null
                  ? distance.as(LengthUnit.Meter, rider, destination)
                  : totalMeters);
          return (1.0 - (remaining / totalMeters)).clamp(0.0, 1.0);
        }
      }
      return 0.0;
    }

    // Accepted / Arriving: starts at 0.0 and approaches 1.0 as rider nears pickup.
    final remainingPickup = _currentToPickupMeters();
    if (remainingPickup != null) {
      if (remainingPickup <= 50) return 0.95;
      final baseline = max(1500.0, _initialToPickupMeters ?? remainingPickup);
      return (1.0 - (remainingPickup / baseline)).clamp(0.0, 0.95);
    }
    return 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final status = normalizeRideStatus(widget.ride['status']);
    final destinationRaw =
        (widget.details?['destination_label'] ??
                widget.ride['destination_label'])
            as String? ??
        'Destination';
    final destinationShort = destinationRaw.split(',').first.trim();
    final distanceKm = widget.routeMeters == null
        ? null
        : (widget.routeMeters! / 1000.0).toStringAsFixed(1);
    final etaMinutes = widget.routeMeters == null
        ? null
        : max(1, (widget.routeMeters! / 420.0).round());
    final etaClock = etaMinutes == null
        ? null
        : TimeOfDay.fromDateTime(
            DateTime.now().add(Duration(minutes: etaMinutes)),
          ).format(context);

    final scheduledPickup = _parseUtcTimestamp(
      widget.ride['scheduled_pickup_at'],
    );
    final scheduledStartClock = scheduledPickup == null
        ? null
        : TimeOfDay.fromDateTime(scheduledPickup.toLocal()).format(context);
    final scheduledRemaining = scheduledPickup?.difference(
      DateTime.now().toUtc(),
    );
    final scheduledTimerText = scheduledRemaining == null
        ? null
        : scheduledRemaining <= Duration.zero
        ? 'NOW'
        : '${scheduledRemaining.inMinutes}:${(scheduledRemaining.inSeconds % 60).toString().padLeft(2, '0')}';

    final statusPill = switch (status) {
      'In Progress' => 'On trip',
      'Arriving' => 'Arriving',
      'Accepted' => 'On the way',
      'Scheduled' => scheduledTimerText == null
          ? 'Scheduled'
          : scheduledTimerText == 'NOW'
          ? 'Ride starts'
          : 'Starts in $scheduledTimerText',
      _ => status,
    };

    final headline = switch (status) {
      'In Progress' =>
        etaClock != null ? 'Drop-off at $etaClock' : 'Heading to drop-off',
      'Arriving' =>
        etaMinutes != null ? 'Arriving in $etaMinutes min' : 'Arriving now',
      'Accepted' =>
        etaMinutes != null ? 'Arriving in $etaMinutes min' : 'Rider on the way',
      'Scheduled' => scheduledTimerText == null
          ? 'Scheduled ride'
          : scheduledTimerText == 'NOW'
          ? 'Ride starts now'
          : 'Ride starts in $scheduledTimerText',
      _ => status,
    };

    final subtitle = [
      if (destinationShort.isNotEmpty) destinationShort,
      if (distanceKm != null) '$distanceKm km left',
    ].join(' · ');

    final targetProgress = _tripProgress(status);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? Colors.white : const Color(0xFF111315);
    final fgColor = isDark ? const Color(0xFF111315) : Colors.white;
    final vehicleType =
        ((widget.details?['vehicle_type'] ?? widget.ride['vehicle_type'])
                    as String? ??
                '')
            .toLowerCase();
    final isTaxi =
        vehicleType.contains('taxi') || vehicleType.contains('car');

    Widget progressVehicleMarker(double size, {required bool rotateForTrack}) {
      final asset = isTaxi ? 'assets/ride.png' : 'assets/motorider.png';
      final image = Image.asset(
        asset,
        width: size,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      );
      if (rotateForTrack && !isTaxi) {
        return Transform.rotate(angle: pi / 2, child: image);
      }
      return image;
    }

    return Material(
      type: MaterialType.transparency,
      child: GestureDetector(
        key: const ValueKey('commuter-live-trip-banner'),
        onTap: () {
          if (_minimized) {
            _setMinimized(false);
            _scheduleMinimize();
          } else {
            widget.onTap();
          }
        },
        child: AnimatedContainer(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeInOutCubic,
        width: _minimized ? 210 : MediaQuery.sizeOf(context).width - 32,
        padding: _minimized
            ? const EdgeInsets.symmetric(horizontal: 14, vertical: 9)
            : const EdgeInsets.fromLTRB(16, 14, 14, 14),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(_minimized ? 999 : 24),
          border: Border.all(
            color: fgColor.withValues(alpha: 0.12),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.18),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: AnimatedCrossFade(
          duration: const Duration(milliseconds: 260),
          crossFadeState: _minimized
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          secondChild: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  progressVehicleMarker(22, rotateForTrack: false),
                  const SizedBox(width: 7),
                  Text(
                    statusPill.toUpperCase(),
                    style: TextStyle(
                      color: fgColor,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ),
              Text(
                (status == 'Scheduled' && scheduledStartClock != null
                        ? scheduledStartClock
                        : etaMinutes != null
                        ? '$etaMinutes min'
                        : (etaClock ?? 'Track'))
                    .toUpperCase(),
                style: TextStyle(
                  color: isDark
                      ? const Color(0xFF15803D)
                      : const Color(0xFF4ADE80),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
          firstChild: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: fgColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                statusPill.toUpperCase(),
                                style: TextStyle(
                                  color: fgColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),
                            if (etaClock != null &&
                                status != 'In Progress') ...[
                              const SizedBox(width: 6),
                              Text(
                                etaClock.toUpperCase(),
                                style: TextStyle(
                                  color: fgColor.withValues(alpha: 0.72),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          headline.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: fgColor,
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.2,
                            height: 1.1,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          (subtitle.isEmpty
                                  ? 'Tap to track live on map'
                                  : subtitle)
                              .toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: fgColor.withValues(alpha: 0.75),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 82,
                      height: 50,
                      color: fgColor.withValues(alpha: 0.08),
                      child: widget.vehiclePhotoUrl != null &&
                              widget.vehiclePhotoUrl!.isNotEmpty
                          ? Image.network(
                              widget.vehiclePhotoUrl!,
                              width: 82,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Icon(
                                isTaxi
                                    ? Icons.directions_car_filled_rounded
                                    : Icons.two_wheeler_rounded,
                                color: fgColor.withValues(alpha: 0.7),
                                size: 24,
                              ),
                            )
                          : Icon(
                              isTaxi
                                  ? Icons.directions_car_filled_rounded
                                  : Icons.two_wheeler_rounded,
                              color: fgColor.withValues(alpha: 0.7),
                              size: 24,
                            ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: targetProgress),
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return Row(
                    children: [
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final width = constraints.maxWidth;
                            const riderSize = 26.0;
                            final riderX = (width * value - riderSize / 2)
                                .clamp(0.0, max(0.0, width - riderSize))
                                .toDouble();
                            return SizedBox(
                              height: riderSize,
                              child: Stack(
                                alignment: Alignment.centerLeft,
                                children: [
                                  Container(
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: fgColor.withValues(alpha: 0.18),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                  Container(
                                    width: max(0.0, width * value),
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: fgColor,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                  Positioned(
                                    left: riderX,
                                    child: progressVehicleMarker(
                                      riderSize,
                                      rotateForTrack: true,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.location_on_rounded,
                        size: 16,
                        color: fgColor.withValues(alpha: 0.85),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class _CommuterBookingCard extends StatelessWidget {
  const _CommuterBookingCard({
    required this.ride,
    required this.riderPhotoUrl,
    required this.vehiclePhotoUrl,
    required this.scheduledLabel,
    required this.canCancel,
    required this.onCancel,
    required this.onViewDetails,
  });

  final Map<String, dynamic> ride;
  final String? riderPhotoUrl;
  final String? vehiclePhotoUrl;
  final String scheduledLabel;
  final bool canCancel;
  final VoidCallback onCancel;
  final VoidCallback onViewDetails;

  ({String primary, String secondary}) _splitPlace(String raw, String fallback) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return (primary: fallback, secondary: '');
    final comma = trimmed.indexOf(',');
    if (comma <= 0) return (primary: trimmed, secondary: '');
    final primary = trimmed.substring(0, comma).trim();
    final secondary = trimmed.substring(comma + 1).trim();
    return (
      primary: primary.isEmpty ? trimmed : primary,
      secondary: secondary,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ink = _inkOf(context);
    final muted = _mutedOf(context);
    final surface = _surfaceOf(context);
    final hairline = _hairlineOf(context);
    final riderName = [ride['rider_first_name'], ride['rider_last_name']]
        .whereType<String>()
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .join(' ');
    final status = normalizeRideStatus(ride['status']);
    final pickup = _splitPlace(
      ride['pickup_label'] as String? ?? '',
      'Pickup location',
    );
    final destination = _splitPlace(
      ride['destination_label'] as String? ?? '',
      'Destination',
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: _tintOf(context),
                backgroundImage:
                    riderPhotoUrl == null ? null : NetworkImage(riderPhotoUrl!),
                child: riderPhotoUrl == null
                    ? Icon(
                        riderName.isEmpty
                            ? Icons.schedule_rounded
                            : Icons.person_outline_rounded,
                        size: 20,
                        color: ink,
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      riderName.isEmpty ? 'Rider assigned soon' : riderName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      scheduledLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _tintOf(context),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _BookingRouteStop(
                      dotColor: ink,
                      primary: pickup.primary,
                      secondary: pickup.secondary,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 3.5),
                      child: Container(
                        width: 1.5,
                        height: 16,
                        color: hairline,
                      ),
                    ),
                    _BookingRouteStop(
                      dotColor: _kStateVehicle,
                      primary: destination.primary,
                      secondary: destination.secondary,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _BookingVehicleThumb(
                photoUrl: vehiclePhotoUrl,
                vehicleType: ride['vehicle_type'] as String? ?? '',
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              if (canCancel) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: onCancel,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ink,
                      side: BorderSide(color: hairline),
                      minimumSize: const Size.fromHeight(44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: FilledButton(
                  onPressed: onViewDetails,
                  style: FilledButton.styleFrom(
                    backgroundColor: ink,
                    foregroundColor: surface,
                    minimumSize: const Size.fromHeight(44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'View details',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BookingVehicleThumb extends StatelessWidget {
  const _BookingVehicleThumb({
    required this.photoUrl,
    required this.vehicleType,
  });

  final String? photoUrl;
  final String vehicleType;

  @override
  Widget build(BuildContext context) {
    final fallbackIcon = vehicleType.toLowerCase().contains('motor')
        ? Icons.two_wheeler_rounded
        : Icons.directions_car_filled_rounded;

    Widget fallback() => Container(
      width: 84,
      height: 54,
      decoration: BoxDecoration(
        color: _tintOf(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _hairlineOf(context)),
      ),
      alignment: Alignment.center,
      child: Icon(fallbackIcon, size: 24, color: _mutedOf(context)),
    );

    if (photoUrl == null || photoUrl!.isEmpty) return fallback();

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        photoUrl!,
        width: 84,
        height: 54,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, _, _) => fallback(),
      ),
    );
  }
}

class _BookingRouteStop extends StatelessWidget {
  const _BookingRouteStop({
    required this.dotColor,
    required this.primary,
    required this.secondary,
  });

  final Color dotColor;
  final String primary;
  final String secondary;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: dotColor,
            shape: BoxShape.circle,
          ),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              primary,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _inkOf(context),
                fontSize: 14,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
            if (secondary.isNotEmpty)
              Text(
                secondary,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _mutedOf(context),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  height: 1.2,
                ),
              ),
          ],
        ),
      ),
    ],
  );
}

class _OverviewTile {
  const _OverviewTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.imageAsset,
    this.tone,
    this.accent = false,
    this.enabled = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? imageAsset;

  /// Fills the key with a state colour, for the action that answers how the
  /// account stands right now — going online, going offline.
  final Color? tone;

  /// Fills the key with the accent, for the one action this screen is for.
  final bool accent;
  final bool enabled;
}

class _OverviewTileView extends StatelessWidget {
  const _OverviewTileView({required this.tile});

  final _OverviewTile tile;

  @override
  Widget build(BuildContext context) {
    final fill = tile.enabled
        ? (tile.accent ? _accentOf(context) : tile.tone)
        : null;
    return Opacity(
      opacity: tile.enabled ? 1.0 : 0.48,
      child: _IoCard(
        radius: 18,
        onTap: tile.enabled ? tile.onTap : null,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Column(
          children: [
            SizedBox(
              width: 54,
              height: 54,
              child: tile.imageAsset == null
                  ? _IoKey(
                      icon: tile.icon,
                      tone:
                          fill ??
                          (tile.enabled
                              ? _accentOf(context)
                              : _mutedOf(context)),
                      size: 42,
                      solid: fill != null,
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        tile.imageAsset!,
                        width: 54,
                        height: 54,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                      ),
                    ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text(
                tile.label,
                maxLines: 2,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: tile.enabled ? _inkOf(context) : _mutedOf(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RiderGoOfflineControl extends StatefulWidget {
  const _RiderGoOfflineControl({
    required this.online,
    required this.onGoOnline,
    required this.onGoOffline,
  });

  final bool online;
  final VoidCallback onGoOnline;
  final VoidCallback onGoOffline;

  @override
  State<_RiderGoOfflineControl> createState() => _RiderGoOfflineControlState();
}

class _RiderGoOfflineControlState extends State<_RiderGoOfflineControl>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    if (widget.online) _pulseController.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant _RiderGoOfflineControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.online && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.online && _pulseController.isAnimating) {
      _pulseController.stop();
      _pulseController.value = 0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final online = widget.online;
    final hairline = _hairlineOf(context);
    final ink = _inkOf(context);
    final muted = _mutedOf(context);

    return AnimatedContainer(
      key: const ValueKey('rider-go-offline-control'),
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      decoration: BoxDecoration(
        color: online ? _tintOf(context) : _surfaceOf(context),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: online
              ? _kStateVehicle.withValues(alpha: 0.35)
              : hairline,
        ),
      ),
      child: Row(
        children: [
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, _) {
              final pulse = _pulseController.value;
              return Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: online
                      ? _kStateVehicle.withValues(alpha: 0.14 + 0.12 * pulse)
                      : muted.withValues(alpha: 0.12),
                ),
                alignment: Alignment.center,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: online ? _kStateVehicle : muted,
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  online ? 'Online · Receiving rides' : 'Currently offline',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  online
                      ? 'Tap Go Offline to pause requests'
                      : 'Tap Online to accept nearby rides',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: online ? _kStateOffline : _kStateVehicle,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              key: ValueKey(
                online ? 'rider-go-offline-button' : 'rider-go-online-button',
              ),
              onTap: online ? widget.onGoOffline : widget.onGoOnline,
              borderRadius: BorderRadius.circular(999),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.power_settings_new_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      online ? 'Go Offline' : 'Online',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RiderRideOverviewCard extends StatelessWidget {
  const _RiderRideOverviewCard({
    required this.ride,
    required this.title,
    required this.icon,
    required this.tone,
    required this.action,
    required this.onTap,
  });

  final Map<String, dynamic> ride;
  final String title;
  final IconData icon;
  final Color tone;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pickupRaw = ride['pickup_label'] is String
        ? (ride['pickup_label'] as String)
        : '';
    final destinationRaw = ride['destination_label'] is String
        ? (ride['destination_label'] as String)
        : '';
    return _FromToRouteCard(
      pickupLabel: pickupRaw,
      destinationLabel: destinationRaw,
      onTap: onTap,
    );
  }
}

class _FromToRouteCard extends StatelessWidget {
  const _FromToRouteCard({
    required this.pickupLabel,
    required this.destinationLabel,
    required this.onTap,
  });

  final String pickupLabel;
  final String destinationLabel;
  final VoidCallback onTap;

  ({String primary, String secondary}) _splitPlaceLabel(
    String raw,
    String fallback,
  ) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return (primary: fallback, secondary: '');
    final commaIndex = trimmed.indexOf(',');
    if (commaIndex <= 0) return (primary: trimmed, secondary: '');
    final primary = trimmed.substring(0, commaIndex).trim();
    final secondary = trimmed.substring(commaIndex + 1).trim();
    return (
      primary: primary.isEmpty ? trimmed : primary,
      secondary: secondary,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pickup = _splitPlaceLabel(pickupLabel, 'Pickup');
    final destination = _splitPlaceLabel(destinationLabel, 'Destination');

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            children: [
              Expanded(
                child: _PreviousRideEndpointBox(
                  label: 'From',
                  primary: pickup.primary,
                  secondary: pickup.secondary,
                  alignEnd: false,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _PreviousRideEndpointBox(
                  label: 'To',
                  primary: destination.primary,
                  secondary: destination.secondary,
                  alignEnd: true,
                ),
              ),
            ],
          ),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _surfaceOf(context),
              border: Border.all(color: _hairlineOf(context)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Transform.rotate(
              angle: -pi / 4,
              child: Icon(
                Icons.sync_alt_rounded,
                size: 17,
                color: _inkOf(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviousRideEndpointBox extends StatelessWidget {
  const _PreviousRideEndpointBox({
    required this.label,
    required this.primary,
    required this.secondary,
    required this.alignEnd,
  });

  final String label;
  final String primary;
  final String secondary;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final align = alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final textAlign = alignEnd ? TextAlign.right : TextAlign.left;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _surfaceOf(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _hairlineOf(context)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: align,
        children: [
          Text(
            label,
            textAlign: textAlign,
            style: TextStyle(
              color: _mutedOf(context),
              fontSize: 12,
              fontWeight: FontWeight.w500,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            primary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: textAlign,
            style: TextStyle(
              color: _inkOf(context),
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              height: 1.15,
            ),
          ),
          if (secondary.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              secondary,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: textAlign,
              style: TextStyle(
                color: _mutedOf(context),
                fontSize: 12,
                fontWeight: FontWeight.w500,
                height: 1.15,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Compact status banner for the Rider's online / offline state on Home.
class _RiderStatusBanner extends StatelessWidget {
  const _RiderStatusBanner({
    super.key,
    required this.online,
    required this.icon,
    required this.tone,
    required this.title,
    required this.subtitle,
    required this.action,
    required this.onTap,
  });

  final bool online;
  final IconData icon;
  final Color tone;
  final String title;
  final String subtitle;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = Color.alphaBlend(
      tone.withValues(alpha: isDark ? 0.16 : 0.09),
      _raisedOf(context),
    );
    final borderColor = tone.withValues(alpha: isDark ? 0.34 : 0.24);
    final accentText = online
        ? (isDark ? const Color(0xFF70DDA0) : const Color(0xFF126B42))
        : _mutedOf(context);

    return Material(
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: tone),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: tone.withValues(alpha: isDark ? 0.22 : 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(icon, color: accentText, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: tone,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: _inkOf(context),
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.1,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (subtitle.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _mutedOf(context),
                                  fontSize: 12,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: online
                              ? tone.withValues(alpha: isDark ? 0.22 : 0.14)
                              : _tintOf(context),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: tone.withValues(
                              alpha: isDark ? 0.35 : 0.22,
                            ),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              action,
                              style: TextStyle(
                                color: accentText,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 2),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 10,
                              color: accentText,
                            ),
                          ],
                        ),
                      ),
                    ],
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

/// The one card that says what, if anything, is happening with a ride, and puts
/// the answer one tap away.
class _OverviewNotice extends StatelessWidget {
  const _OverviewNotice({
    required this.icon,
    required this.tone,
    required this.title,
    required this.subtitle,
    required this.action,
    required this.onTap,
  });

  final IconData icon;
  final Color tone;
  final String title;
  final String subtitle;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _IoCard(
    radius: 20,
    onTap: onTap,
    padding: const EdgeInsets.all(15),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _IoKey(icon: icon, tone: tone, size: 38),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _inkOf(context),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                ),
              ),
            ),
          ],
        ),
        if (subtitle.isNotEmpty) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 50),
            child: Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _mutedOf(context),
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.only(left: 50),
          child: Row(
            children: [
              Text(
                action,
                style: TextStyle(
                  color: tone,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 2),
              Icon(Icons.arrow_forward_ios, size: 11, color: tone),
            ],
          ),
        ),
      ],
    ),
  );
}
