part of '../main.dart';

extension _CommuterProfileView on _RoleHomeState {
  Widget _commuterNoticeSoundPreference() => _IoCard(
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
            onPressed: () =>
                unawaited(_showCommuterNoticeSoundPicker('success')),
            child: Text(_tr(widget.locale, 'customize')),
          ),
          onTap: () => unawaited(_showCommuterNoticeSoundPicker('success')),
        ),
        const _IoSeparator(indent: 68),
        ListTile(
          leading: const Icon(Icons.cancel_outlined),
          title: Text(_tr(widget.locale, 'error_cancel_sound')),
          subtitle: Text(_tr(widget.locale, 'error_cancel_subtitle')),
          trailing: TextButton(
            onPressed: () =>
                unawaited(_showCommuterNoticeSoundPicker('revert')),
            child: Text(_tr(widget.locale, 'customize')),
          ),
          onTap: () => unawaited(_showCommuterNoticeSoundPicker('revert')),
        ),
      ],
    ),
  );

  Future<void> _showCommuterNoticeSoundPicker(String soundType) =>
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

  Future<void> _editCommuterName() async {
    final firstName = TextEditingController(
      text: widget.user['first_name'] as String? ?? '',
    );
    final lastName = TextEditingController(
      text: widget.user['last_name'] as String? ?? '',
    );
    final debitPin = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final values = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Change account name'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: firstName,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'First name'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a first name.'
                    : null,
              ),
              TextFormField(
                controller: lastName,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Last name'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a last name.'
                    : null,
              ),
              TextFormField(
                controller: debitPin,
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
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(dialogContext, {
                'first_name': firstName.text.trim(),
                'last_name': lastName.text.trim(),
                'debit_pin': debitPin.text,
              });
            },
            child: const Text('Save name'),
          ),
        ],
      ),
    );
    firstName.dispose();
    lastName.dispose();
    debitPin.dispose();
    if (values == null || !mounted) return;

    try {
      final result = await widget.api.updateCommuterProfile(
        firstName: values['first_name']!,
        lastName: values['last_name']!,
        debitPin: values['debit_pin']!,
      );
      final user = _mapValue(result['user']);
      if (!mounted) return;
      if (user != null) setState(() => widget.user.addAll(user));
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Account name updated.')));
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } on TimeoutException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Name update timed out. Try again.')),
        );
      }
    }
  }

  Widget buildCommuterProfilePage() {
    final l = widget.locale;
    final name = _displayName.isEmpty ? _tr(l, 'commuter') : _displayName;
    final accountId =
        widget.user['account_id'] as String? ??
        '${widget.user['id'] ?? ''}'.padLeft(4, '0');
    return Scaffold(
      appBar: AppBar(title: Text(_tr(l, 'commuter_profile'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 12),
          _ProfilePhotoHeader(
            api: widget.api,
            initialPhotoPath: _photoPath,
            fallbackIcon: Icons.person_pin_circle_outlined,
            onPhotoChanged: _applyPhotoPath,
          ),
          const SizedBox(height: 14),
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
                  subtitle: Text(_tr(l, 'commuter')),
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
                  subtitle: Text(accountId),
                  trailing: IconButton(
                    tooltip: 'Change account name',
                    onPressed: _editCommuterName,
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _commuterTransactionCard(),
          const SizedBox(height: 12),
          _commuterNoticeSoundPreference(),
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
