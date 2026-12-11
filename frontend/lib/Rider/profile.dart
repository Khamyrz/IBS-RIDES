part of '../main.dart';

extension _RiderProfilePageView on _RoleHomeState {
  Widget _riderNoticeSoundPreference() => _IoCard(
    radius: 18,
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        ListTile(
          leading: Icon(Icons.music_note_outlined, color: _accentOf(context)),
          title: Text(
            _tr(widget.locale, 'notification_sounds'),
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: _inkOf(context),
            ),
          ),
          subtitle: Text(
            _tr(widget.locale, 'notification_sounds_subtitle'),
            style: TextStyle(color: _mutedOf(context)),
          ),
        ),
        const _IoSeparator(indent: 68),
        ListTile(
          leading: const Icon(Icons.check_circle_outline),
          title: Text(_tr(widget.locale, 'success_sound')),
          subtitle: Text(_tr(widget.locale, 'success_sound_subtitle')),
          trailing: TextButton(
            onPressed: () => unawaited(_showRiderNoticeSoundPicker('success')),
            child: Text(_tr(widget.locale, 'customize')),
          ),
          onTap: () => unawaited(_showRiderNoticeSoundPicker('success')),
        ),
        const _IoSeparator(indent: 68),
        ListTile(
          leading: const Icon(Icons.cancel_outlined),
          title: Text(_tr(widget.locale, 'error_cancel_sound')),
          subtitle: Text(_tr(widget.locale, 'error_cancel_subtitle')),
          trailing: TextButton(
            onPressed: () => unawaited(_showRiderNoticeSoundPicker('revert')),
            child: Text(_tr(widget.locale, 'customize')),
          ),
          onTap: () => unawaited(_showRiderNoticeSoundPicker('revert')),
        ),
      ],
    ),
  );

  Future<void> _showRiderNoticeSoundPicker(String soundType) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        backgroundColor: _surfaceOf(context),
        shape: _kModalSheetShape,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.82,
        ),
        builder: (_) => _NoticeSoundPickerSheet(
          api: widget.api,
          player: _ringtone,
          soundType: soundType,
          onSaved: _applyNoticeSoundPreferences,
        ),
      );

  Future<void> _showRiderProfilePhotoActions() async {
    final action = await showModalBottomSheet<_RiderProfilePhotoAction>(
      context: context,
      showDragHandle: true,
      backgroundColor: _surfaceOf(context),
      shape: _kModalSheetShape,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.visibility_outlined),
              title: const Text('View Photo'),
              onTap: () =>
                  Navigator.of(sheetContext).pop(_RiderProfilePhotoAction.view),
            ),
            ListTile(
              leading: const Icon(Icons.upload_outlined),
              title: const Text('Upload new photo'),
              onTap: () =>
                  Navigator.of(sheetContext)
                      .pop(_RiderProfilePhotoAction.upload),
            ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    if (action == _RiderProfilePhotoAction.view) {
      await _viewRiderProfilePhoto();
    } else {
      await _uploadRiderProfilePhoto();
    }
  }

  Future<void> _viewRiderProfilePhoto() => showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog(
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: _photoPath == null || _photoPath!.isEmpty
                ? const SizedBox(
                    width: 280,
                    height: 220,
                    child: Center(child: Text('No profile photo uploaded.')),
                  )
                : InteractiveViewer(
                    child: Image.network(
                      _photoUrl(_photoPath)!,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const SizedBox(
                            width: 280,
                            height: 220,
                            child: Center(
                              child: Text('Could not load profile photo.'),
                            ),
                          ),
                    ),
                  ),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: IconButton(
              tooltip: 'Close photo',
              onPressed: () => Navigator.of(dialogContext).pop(),
              icon: const Icon(Icons.close_rounded),
            ),
          ),
        ],
      ),
    ),
  );

  Future<void> _uploadRiderProfilePhoto() async {
    final bytes = await _pickImageBytes(context);
    if (bytes == null || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final user = await widget.api.uploadProfilePhoto(base64Encode(bytes));
      if (!mounted) return;
      _applyPhotoPath(user['photo_path'] as String?);
      messenger.showSnackBar(
        const SnackBar(content: Text('Profile photo updated.')),
      );
    } on ApiException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    } on TimeoutException {
      messenger.showSnackBar(
        const SnackBar(content: Text('The photo upload timed out. Try again.')),
      );
    }
  }

  Future<void> _editRiderProfileDetails({
    required String brand,
    required String model,
  }) async {
    final result = await showDialog<_RiderProfileEditValues>(
      context: context,
      builder: (_) => _RiderProfileEditDialog(
        name: _displayName,
        brand: brand == '—' ? '' : brand,
        model: model == '—' ? '' : model,
      ),
    );
    if (result == null || !mounted) return;

    final nameParts = result.name.trim().split(RegExp(r'\s+'));
    if (nameParts.length < 2 || nameParts.first.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter both a first and last name.')),
      );
      return;
    }
    final firstName = nameParts.first;
    final lastName = nameParts.skip(1).join(' ');

    try {
      final updated = await widget.api.updateRiderProfile(
        firstName: firstName,
        lastName: lastName,
        make: result.brand.trim(),
        model: result.model.trim(),
        debitPin: result.debitPin,
      );
      final user = _mapValue(updated['user']);
      final vehicle = _mapValue(updated['vehicle']);
      if (!mounted) return;
      setState(() {
        if (user != null) widget.user.addAll(user);
        if (vehicle != null) _riderVehicleDetails.addAll(vehicle);
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profile details updated.')));
    } on ApiException catch (error) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } on TimeoutException {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Updating profile timed out. Try again.')),
      );
    }
  }
}

enum _RiderProfilePhotoAction { view, upload }

class _RiderProfileEditValues {
  const _RiderProfileEditValues({
    required this.name,
    required this.brand,
    required this.model,
    required this.debitPin,
  });

  final String name;
  final String brand;
  final String model;
  final String? debitPin;
}

class _RiderProfileEditDialog extends StatefulWidget {
  const _RiderProfileEditDialog({
    required this.name,
    required this.brand,
    required this.model,
  });

  final String name;
  final String brand;
  final String model;

  @override
  State<_RiderProfileEditDialog> createState() =>
      _RiderProfileEditDialogState();
}

class _RiderProfileEditDialogState extends State<_RiderProfileEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.name);
  late final _brandController = TextEditingController(text: widget.brand);
  late final _modelController = TextEditingController(text: widget.model);
  late final _debitPinController = TextEditingController();

  bool get _nameChanged => _nameController.text.trim() != widget.name.trim();

  void _nameChangedListener() => setState(() {});

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_nameChangedListener);
  }

  @override
  void dispose() {
    _nameController.removeListener(_nameChangedListener);
    _nameController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _debitPinController.dispose();
    super.dispose();
  }

  String? _requiredValue(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required.' : null;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Edit Profile'),
    content: Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const ValueKey('rider-edit-name'),
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
              textCapitalization: TextCapitalization.words,
              validator: _requiredValue,
            ),
            if (_nameChanged)
              TextFormField(
                key: const ValueKey('rider-edit-debit-pin'),
                controller: _debitPinController,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: const InputDecoration(
                  labelText: 'Debit PIN',
                  counterText: '',
                ),
                validator: (value) =>
                    value == null || !RegExp(r'^\d{6}$').hasMatch(value)
                    ? 'Enter your 6-digit Debit PIN.'
                    : null,
              ),
            TextFormField(
              key: const ValueKey('rider-edit-brand'),
              controller: _brandController,
              decoration: const InputDecoration(labelText: 'Brand'),
              textCapitalization: TextCapitalization.words,
              validator: _requiredValue,
            ),
            TextFormField(
              key: const ValueKey('rider-edit-model'),
              controller: _modelController,
              decoration: const InputDecoration(labelText: 'Model'),
              textCapitalization: TextCapitalization.words,
              validator: _requiredValue,
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      FilledButton(
        key: const ValueKey('rider-edit-save'),
        onPressed: () {
          if (!_formKey.currentState!.validate()) return;
          Navigator.of(context).pop(
            _RiderProfileEditValues(
              name: _nameController.text.trim(),
              brand: _brandController.text.trim(),
              model: _modelController.text.trim(),
              debitPin: _nameChanged ? _debitPinController.text : null,
            ),
          );
        },
        child: const Text('Save'),
      ),
    ],
  );
}

extension _RiderProfileView on _RoleHomeState {
  String _riderProfileDetailValue(
    List<Map<String, dynamic>?> sources,
    List<String> keys,
  ) {
    for (final source in sources) {
      if (source == null) continue;
      for (final key in keys) {
        final value = source[key];
        if (value is String && value.trim().isNotEmpty) return value.trim();
        if (value is num) return '$value';
      }
    }
    return '—';
  }

  Widget _riderProfileDetailSection(
    String title,
    List<({String label, String value})> details,
  ) {
    return _IoCard(
      radius: 16,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: _inkOf(context),
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          for (final detail in details)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      detail.label,
                      style: TextStyle(color: _mutedOf(context), fontSize: 12),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      detail.value,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: _inkOf(context),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget buildRiderProfilePage() {
    final l = widget.locale;
    final name = _displayName.isEmpty ? _tr(l, 'rider') : _displayName;
    final accountId =
        widget.user['account_id'] as String? ??
        '${widget.user['id'] ?? ''}'.padLeft(4, '0');
    final profilePhotoUrl = _photoUrl(_photoPath);
    final vehicle = _mapValue(widget.user['vehicle']);
    final license =
        _mapValue(widget.user['license_information']) ??
        _mapValue(widget.user['license']);
    final service =
        _mapValue(widget.user['service_information']) ??
        _mapValue(widget.user['services']);
    final profileSources = [
      widget.user,
      _riderVehicleDetails,
      vehicle,
      license,
      service,
    ];
    final brand = _riderProfileDetailValue(profileSources, ['make', 'brand']);
    final model = _riderProfileDetailValue(profileSources, ['model']);
    final creator = _mapValue(widget.user['creator']);
    final creatorName = creator == null
        ? ''
        : '${creator['first_name'] ?? ''} ${creator['last_name'] ?? ''}'.trim();
    final creatorRole = creator?['role'] as String?;
    final creatorRoleLabel = creatorRole?.toLowerCase() == 'rider'
        ? 'Driver'
        : creatorRole;
    final creatorEmail = creator?['email'] as String?;
    final creatorDetails = [
      if (creatorName.isNotEmpty) creatorName,
      if (creatorRoleLabel != null && creatorRoleLabel.isNotEmpty)
        creatorRoleLabel,
    ].join(' · ');

    final riderApproval = _mapValue(widget.user['rider_approval']);
    final approver = _mapValue(riderApproval?['approver']);
    final approverName = approver == null
        ? ''
        : '${approver['first_name'] ?? ''} ${approver['last_name'] ?? ''}'
              .trim();
    final approverRole = approver?['role'] as String?;
    final approverRoleLabel = approverRole?.toLowerCase() == 'rider'
        ? 'Driver'
        : approverRole;
    final isApproved = _approved || riderApproval?['approved'] == true;

    final approvalMessage = isApproved
        ? (approverName.isEmpty
              ? _tr(l, 'account_approved')
              : 'Approved by $approverName${approverRoleLabel == null ? '' : ' ($approverRoleLabel)'}.')
        : (creatorName.isEmpty
              ? _tr(l, 'account_pending')
              : 'Ask $creatorName${creatorRoleLabel == null ? '' : ' ($creatorRoleLabel)'}'
                    '${creatorEmail == null ? '' : ' at $creatorEmail'}'
                    ' to approve your account.');

    final ringtonePath = _ringtonePath;
    final isSilentRingtone = ringtonePath == null || ringtonePath.isEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(_tr(l, 'rider_profile'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 15, 16, 17),
            decoration: BoxDecoration(
              color: const Color(0xFF19385F),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      key: const ValueKey('rider-profile-photo-actions'),
                      borderRadius: BorderRadius.circular(10),
                      onTap: _showRiderProfilePhotoActions,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 27,
                              backgroundColor: Colors.white.withValues(
                                alpha: 0.16,
                              ),
                              foregroundImage: profilePhotoUrl == null
                                  ? null
                                  : NetworkImage(profilePhotoUrl),
                              onForegroundImageError: profilePhotoUrl == null
                                  ? null
                                  : (_, _) {},
                              child: const Icon(
                                Icons.person_outline_rounded,
                                color: Colors.white,
                                size: 29,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'My Profile',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (widget.user['phone'] is String &&
                                      (widget.user['phone'] as String)
                                          .trim()
                                          .isNotEmpty)
                                    Text(
                                      (widget.user['phone'] as String).trim(),
                                      style: const TextStyle(
                                        color: Color(0xFFDCE7F5),
                                        fontSize: 11,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Semantics(
                  button: true,
                  label: 'Edit profile details',
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.78),
                        width: 1,
                      ),
                    ),
                    child: IconButton(
                      key: const ValueKey('rider-profile-edit'),
                      tooltip: 'Edit profile details',
                      padding: EdgeInsets.zero,
                      onPressed: () => unawaited(
                        _editRiderProfileDetails(brand: brand, model: model),
                      ),
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _riderProfileDetailSection('Account Information', [
            (label: 'Account ID', value: accountId),
            (
              label: _tr(l, 'email'),
              value: widget.user['email'] as String? ?? '—',
            ),
          ]),
          const SizedBox(height: 10),
          _riderProfileDetailSection('Vehicle Information', [
            (
              label: 'Vehicle Type',
              value: _riderProfileDetailValue(profileSources, [
                'vehicle_type',
                'type',
              ]).replaceFirst('—', _riderVehicleType ?? '—'),
            ),
            (
              label: 'Brand',
              value: _riderProfileDetailValue(profileSources, [
                'make',
                'brand',
              ]),
            ),
            (
              label: 'Model',
              value: _riderProfileDetailValue(profileSources, ['model']),
            ),
            (
              label: 'Year Model',
              value: _riderProfileDetailValue(profileSources, [
                'year_model',
                'model_year',
                'year',
              ]),
            ),
            (
              label: 'Plate No.',
              value: _riderProfileDetailValue(profileSources, [
                'plate_number',
                'plate_no',
              ]),
            ),
            (
              label: 'REG Valid Until',
              value: _riderProfileDetailValue(profileSources, [
                'registration_valid_until',
                'reg_valid_until',
              ]),
            ),
          ]),
          const SizedBox(height: 10),
          _riderProfileDetailSection('License Information', [
            (
              label: 'Driver’s License No.',
              value: _riderProfileDetailValue(profileSources, [
                'drivers_license_number',
                'driver_license_number',
                'license_number',
              ]),
            ),
            (
              label: 'Valid Until',
              value: _riderProfileDetailValue(profileSources, [
                'license_valid_until',
                'drivers_license_valid_until',
              ]),
            ),
            (
              label: 'Franchise No.',
              value: _riderProfileDetailValue(profileSources, [
                'franchise_number',
                'franchise_no',
              ]),
            ),
            (
              label: 'Franchise Valid Until',
              value: _riderProfileDetailValue(profileSources, [
                'franchise_valid_until',
              ]),
            ),
          ]),
          const SizedBox(height: 10),
          _riderProfileDetailSection('Service Information', [
            (
              label: 'Primary Services',
              value: _riderProfileDetailValue(profileSources, [
                'primary_services',
                'primary_service',
              ]),
            ),
            (
              label: 'Secondary Services',
              value: _riderProfileDetailValue(profileSources, [
                'secondary_services',
                'secondary_service',
              ]),
            ),
            (
              label: 'Passenger Count',
              value: _riderProfileDetailValue(profileSources, [
                'passenger_count',
                'passengers',
              ]),
            ),
            (
              label: 'Fare Type',
              value: _riderProfileDetailValue(profileSources, ['fare_type']),
            ),
          ]),
          const SizedBox(height: 18),
          Text(
            name,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 24),
          _IoCard(
            radius: 18,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: Text(_tr(l, 'account_type')),
                  subtitle: Text(_tr(l, 'rider')),
                ),
                const _IoSeparator(indent: 68),
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: Text(_tr(l, 'email')),
                  subtitle: Text(
                    widget.user['email'] as String? ?? _tr(l, 'not_available'),
                  ),
                ),
                const _IoSeparator(indent: 68),
                ListTile(
                  leading: const Icon(Icons.badge_outlined),
                  title: Text(_tr(l, 'account_id')),
                  subtitle: Text(
                    '${widget.user['id'] ?? _tr(l, 'not_available')}',
                  ),
                ),
                const _IoSeparator(indent: 68),
                ListTile(
                  leading: const Icon(Icons.admin_panel_settings_outlined),
                  title: Text(_tr(l, 'account_created_by')),
                  subtitle: Text(
                    creator == null
                        ? _tr(l, 'not_available')
                        : creatorDetails +
                              (creatorEmail == null ? '' : '\n$creatorEmail'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _IoCard(
            radius: 18,
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: Icon(
                isApproved ? Icons.verified_outlined : Icons.pending_outlined,
              ),
              title: Text(_tr(l, 'rider_approval')),
              subtitle: Text(approvalMessage),
            ),
          ),
          const SizedBox(height: 12),
          _riderTransactionCard(),
          const SizedBox(height: 12),
          _riderNoticeSoundPreference(),
          const SizedBox(height: 12),
          _MapChatPreference(
            enabled: widget.mapChat,
            onChanged: widget.onToggleMapChat,
            locale: l,
          ),
          const SizedBox(height: 12),
          _ThemePreference(
            darkMode: widget.darkMode,
            onChanged: widget.onToggleTheme,
            locale: l,
          ),
          const SizedBox(height: 12),
          // ---- Language preference ----------------------------------------
          _LanguagePreference(locale: l, onChanged: widget.onChangeLocale),
          const SizedBox(height: 12),
          // ---- Theme customization ----------------------------------------
          _ThemeCustomizationCard(
            locale: l,
            accentColor: widget.userAccent,
            darkMode: widget.darkMode,
            onSave: (color) {
              if (widget.onChangeAccent != null) {
                widget.onChangeAccent!(color);
              }
            },
            onReset: () {
              if (widget.onResetAccent != null) widget.onResetAccent!();
            },
          ),
          const SizedBox(height: 12),
          _IoCard(
            radius: 18,
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: Icon(
                isSilentRingtone
                    ? Icons.notifications_off_outlined
                    : Icons.notifications_active_outlined,
              ),
              title: Text(_tr(l, 'ride_request_ringtone')),
              subtitle: Text(
                isSilentRingtone
                    ? _tr(l, 'ringtone_silent')
                    : _tr(l, 'ringtone_active', {'name': _ringtoneLabel}),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: _showRingtonePicker,
            ),
          ),
          const SizedBox(height: 24),
          _IoCard(
            radius: 18,
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.logout),
              iconColor: Theme.of(context).colorScheme.error,
              title: Text(_tr(l, 'sign_out')),
              subtitle: Text(_tr(l, 'sign_out_subtitle')),
              onTap: () => unawaited(_signOut()),
            ),
          ),
        ],
      ),
    );
  }
}
