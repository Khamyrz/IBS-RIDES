part of '../main.dart';

/// The top-up flow shared by both roles: a plus button beside the points figure,
/// the sheet that submits an amount plus a proof photo to a receive account and
/// the printable receipt each submitted request can open.
///
/// The photo only lives on the server while the request is pending — the CEO
/// portal deletes it the moment a decision is made — so everything here reads
/// from the receipt row, never from the image, once it has been decided.
extension _TopupView on _RoleHomeState {
  /// The plus that opens the top-up sheet. [onFilled] is true on the accent
  /// points card (white on a translucent lip) and false on a plain surface
  /// (an accent-filled chip), so it reads on both backgrounds.
  Widget _topupAddButton({required bool onFilled}) {
    final background = onFilled
        ? Colors.white.withValues(alpha: 0.22)
        : _accentOf(context);
    return Tooltip(
      message: 'Top up points',
      child: Material(
        color: background,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => unawaited(_openTopupSheet()),
          child: const SizedBox(
            width: 34,
            height: 34,
            child: Icon(Icons.add_rounded, size: 21, color: Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _dashboardTopupControl() {
    return Tooltip(
      message: 'Top up points',
      child: Material(
        color: _raisedOf(context),
        shape: const StadiumBorder(),
        elevation: 5,
        child: Padding(
          padding: const EdgeInsets.only(left: 12, right: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$_pointsBalance pts',
                style: TextStyle(
                  color: _inkOf(context),
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: _accentOf(context),
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => unawaited(_openTopupSheet()),
                  child: SizedBox(
                    width: 34,
                    height: 34,
                    child: Icon(
                      Icons.add_rounded,
                      size: 21,
                      color: _onAccentOf(context),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openTopupSheet() async {
    final created = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: _surfaceOf(context),
      shape: _kModalSheetShape,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.88,
      ),
      builder: (_) => _TopupSheet(api: widget.api),
    );
    if (created == null || !mounted) return;
    // Show the fresh receipt straight away with its Order ID; the next poll
    // reconciles the status once the administrator decides it.
    _recordNewTopup(created);
    await _showTopupReceipt(created);
  }

  Future<void> _showTopupReceipt(Map<String, dynamic> row) => showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.58),
    builder: (_) => _TopupReceiptDialog(row: row, user: widget.user),
  );
}

class _NoticeSoundPickerSheet extends StatefulWidget {
  const _NoticeSoundPickerSheet({
    required this.api,
    required this.player,
    required this.soundType,
    required this.onSaved,
  });

  final IbsRideApi api;
  final RideRingtonePlayer player;
  final String soundType;
  final ValueChanged<NoticeSoundPreferences> onSaved;

  @override
  State<_NoticeSoundPickerSheet> createState() =>
      _NoticeSoundPickerSheetState();
}

class _NoticeSoundPickerSheetState extends State<_NoticeSoundPickerSheet> {
  NoticeSoundPreferences? _preferences;
  String? _successPath;
  String? _revertPath;
  bool _loading = true;
  bool _busy = false;
  String? _error;
  String? _message;

  String _url(String path) => ringtoneUrl(widget.api.baseUrl, path);

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final preferences = await widget.api.noticeSoundPreferences();
      if (!mounted) return;
      setState(() {
        _preferences = preferences;
        _successPath = preferences.successPath;
        _revertPath = preferences.revertPath;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _loading = false;
        });
      }
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _error = 'Could not load your sound preferences. Try again.';
          _loading = false;
        });
      }
    }
  }

  Future<void> _upload(String type) async {
    if (_busy) return;
    final PlatformFile? picked;
    final Uint8List bytes;
    try {
      picked = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: _kRingtoneExtensions,
      );
      if (picked == null) return;
      bytes = await picked.readAsBytes();
    } on PlatformException {
      if (mounted) setState(() => _error = 'Could not choose that audio file.');
      return;
    }
    if (bytes.lengthInBytes > _kRingtoneMaxBytes) {
      if (mounted) {
        setState(
          () => _error = 'Choose an audio file that is 2 MB or smaller.',
        );
      }
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _message = null;
    });
    try {
      final preferences = await widget.api.uploadNoticeSound(
        soundType: type,
        audioBytes: bytes,
      );
      if (!mounted) return;
      setState(() {
        _preferences = preferences;
        if (type == 'success') {
          _successPath = preferences.successUploadPath;
        } else {
          _revertPath = preferences.revertUploadPath;
        }
        _message = 'Uploaded. Previewing now; save to keep this choice.';
      });
      final path = type == 'success'
          ? preferences.successUploadPath
          : preferences.revertUploadPath;
      if (path != null) unawaited(widget.player.preview(_url(path)));
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on TimeoutException {
      if (mounted) setState(() => _error = 'The upload timed out. Try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
      _message = null;
    });
    try {
      final preferences = await widget.api.saveNoticeSoundPreferences(
        successPath: _successPath,
        revertPath: _revertPath,
      );
      if (!mounted) return;
      setState(() {
        _preferences = preferences;
        _successPath = preferences.successPath;
        _revertPath = preferences.revertPath;
        _message = 'Sound preferences saved successfully.';
      });
      widget.onSaved(preferences);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on TimeoutException {
      if (mounted) {
        setState(() => _error = 'Could not save your sounds. Try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _soundSetting({
    required String title,
    required String type,
    required String? selectedPath,
    required String? uploadPath,
    required String? defaultPath,
    required VoidCallback onUseDefault,
  }) {
    final activePath = selectedPath ?? defaultPath;
    final isDefault = selectedPath == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            isDefault
                ? (defaultPath == null
                      ? 'Using the default setting. No default sound is available.'
                      : 'Using the current default sound.')
                : 'Using your uploaded sound.',
            style: TextStyle(color: _mutedOf(context)),
          ),
          trailing: activePath == null
              ? null
              : IconButton(
                  tooltip: 'Preview $title',
                  icon: const Icon(Icons.play_arrow),
                  onPressed: () =>
                      unawaited(widget.player.preview(_url(activePath))),
                ),
        ),
        if (uploadPath != null)
          ListTile(
            dense: true,
            title: const Text('Uploaded sound'),
            subtitle: Text(
              selectedPath == uploadPath ? 'Selected' : 'Available to select',
            ),
            leading: IconButton(
              tooltip: 'Preview uploaded sound',
              icon: const Icon(Icons.play_arrow),
              onPressed: () =>
                  unawaited(widget.player.preview(_url(uploadPath))),
            ),
            trailing: Icon(
              selectedPath == uploadPath
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: selectedPath == uploadPath
                  ? _accentOf(context)
                  : _mutedOf(context),
            ),
            onTap: () => setState(() {
              if (type == 'success') {
                _successPath = uploadPath;
              } else {
                _revertPath = uploadPath;
              }
              _message = null;
            }),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: _busy || isDefault ? null : onUseDefault,
                child: const Text('Use default'),
              ),
              TextButton.icon(
                onPressed: _busy ? null : () => unawaited(_upload(type)),
                icon: const Icon(Icons.upload_file),
                label: Text(
                  uploadPath == null ? 'Upload sound' : 'Replace sound',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final preferences = _preferences;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 2, 16, 4),
              child: Text(
                'Event sounds',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'Upload and preview a sound, then save it. Use the default to '
                'restore the current sound.',
                style: TextStyle(color: _mutedOf(context)),
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  _error!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            if (_message != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  _message!,
                  style: const TextStyle(
                    color: _kStateVehicle,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(28),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (preferences != null)
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    if (widget.soundType == 'success')
                      _soundSetting(
                        title: 'Success sound',
                        type: 'success',
                        selectedPath: _successPath,
                        uploadPath: preferences.successUploadPath,
                        defaultPath: preferences.defaultSuccessPath,
                        onUseDefault: () => setState(() {
                          _successPath = null;
                          _message = null;
                        }),
                      )
                    else
                      _soundSetting(
                        title: 'Error / cancellation sound',
                        type: 'revert',
                        selectedPath: _revertPath,
                        uploadPath: preferences.revertUploadPath,
                        defaultPath: preferences.defaultRevertPath,
                        onUseDefault: () => setState(() {
                          _revertPath = null;
                          _message = null;
                        }),
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: FilledButton(
                        onPressed: _busy ? null : _save,
                        child: _busy
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Save'),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      child: Text(
                        'MP3, M4A, WAV, OGG or WebM, 2 MB or smaller.',
                        style: TextStyle(
                          color: _mutedOf(context),
                          fontSize: 12,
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

/// The label/value pairs a receipt shows, in the order the payment receipts use:
/// label on the left, value on the right, then a rule and the total. Shared by
/// the on-screen dialog and the PDF so they never drift apart.
List<MapEntry<String, String>> _topupReceiptRows(
  Map<String, dynamic> row,
  Map<String, dynamic> user,
) {
  final name = '${user['first_name'] ?? ''} ${user['last_name'] ?? ''}'.trim();
  final status = '${row['status'] ?? 'Pending'}';
  final decided = _topupReceiptStamp(row['decided_at']);
  return [
    MapEntry('Order ID', '${row['reference'] ?? ''}'),
    MapEntry('Nickname', name.isEmpty ? '—' : name),
    MapEntry('Account ID', '#${user['id'] ?? row['user_id'] ?? ''}'),
    MapEntry('Email', '${user['email'] ?? ''}'),
    MapEntry('Item Name', 'Points top-up'),
    MapEntry('Status', status),
    MapEntry('Amount Sent', _topupPeso(row['amount'])),
    if (row['points_awarded'] != null)
      MapEntry('Points Awarded', _topupPoints(row['points_awarded'])),
    if (row['points_deducted'] != null)
      MapEntry('Top-up Deduction', _topupPoints(row['points_deducted'])),
    if (row['points_amount'] != null)
      MapEntry('Points Credited', _topupPoints(row['points_amount'])),
    MapEntry('Transaction Time', _topupReceiptStamp(row['created_at'])),
    MapEntry('Payment Method', '${row['channel_name'] ?? ''}'),
    MapEntry('Send To', '${row['channel_account_number'] ?? ''}'),
    if (decided.isNotEmpty)
      MapEntry(
        status == 'Completed' ? 'Points Sent At' : 'Decided At',
        decided,
      ),
  ];
}

String _topupReceiptStamp(Object? value) {
  final at = _parseUtcTimestamp(value)?.toLocal();
  if (at == null) return '';
  return '${at.day} ${_kMonthNames[at.month - 1]} ${at.year} · '
      '${_chatTimeLabel(at)}';
}

double _topupAmountValue(Object? amount) =>
    double.tryParse('$amount') ?? _doubleValue(amount);

String _topupPeso(Object? amount) =>
    '₱${_topupAmountValue(amount).toStringAsFixed(2)}';

String _topupPoints(Object? amount) =>
    '${_topupAmountValue(amount).toStringAsFixed(2)} pts';

/// The printable receipt. Helvetica has no peso sign, so the PDF says "PHP"
/// where the on-screen card and the portal receipt show ₱.
Future<Uint8List> _buildTopupPdf(
  Map<String, dynamic> row,
  Map<String, dynamic> user,
) async {
  final doc = pw.Document();
  final rows = _topupReceiptRows(row, user);
  final total = 'PHP ${_topupAmountValue(row['amount']).toStringAsFixed(2)}';
  final label = pw.TextStyle(fontSize: 10.5, color: PdfColors.grey600);
  final value = pw.TextStyle(
    fontSize: 10.5,
    color: PdfColors.grey900,
    fontWeight: pw.FontWeight.bold,
  );
  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (context) => pw.Center(
        child: pw.Container(
          width: 340,
          padding: const pw.EdgeInsets.all(24),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.grey300),
            borderRadius: pw.BorderRadius.circular(16),
          ),
          child: pw.Column(
            mainAxisSize: pw.MainAxisSize.min,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'IBS-RIDES',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 2),
              pw.Text(
                'Points top-up receipt',
                style: pw.TextStyle(fontSize: 11, color: PdfColors.grey600),
              ),
              pw.SizedBox(height: 18),
              for (final entry in rows)
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 4),
                  child: pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(entry.key, style: label),
                      pw.SizedBox(width: 12),
                      pw.Expanded(
                        child: pw.Text(
                          entry.value,
                          textAlign: pw.TextAlign.right,
                          style: value,
                        ),
                      ),
                    ],
                  ),
                ),
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 10),
                child: pw.Divider(color: PdfColors.grey300),
              ),
              pw.Row(
                children: [
                  pw.Text(
                    'Total',
                    style: pw.TextStyle(
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Spacer(),
                  pw.Text(
                    total,
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
  return doc.save();
}

Future<void> _printTopupReceipt(
  Map<String, dynamic> row,
  Map<String, dynamic> user,
) async {
  final bytes = await _buildTopupPdf(row, user);
  await Printing.layoutPdf(
    onLayout: (_) async => bytes,
    name: 'IBS-RIDES-topup-${row['reference'] ?? 'receipt'}.pdf',
  );
}

/// The sheet that submits a top-up: pick a receive account, enter the amount
/// sent, attach the proof photo, and send it to the administrator for review.
class _TopupSheet extends StatefulWidget {
  const _TopupSheet({required this.api});

  final IbsRideApi api;

  @override
  State<_TopupSheet> createState() => _TopupSheetState();
}

class _TopupSheetState extends State<_TopupSheet> {
  final TextEditingController _amount = TextEditingController();
  List<Map<String, dynamic>> _channels = const [];
  int? _channelId;
  Uint8List? _proof;
  bool _loading = true;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final channels = await widget.api.topupChannels();
      if (!mounted) return;
      setState(() {
        _channels = channels;
        _channelId = channels.isEmpty ? null : _intValue(channels.first['id']);
        _loading = false;
      });
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _loading = false;
        });
      }
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _error = 'Could not load the receive accounts. Try again.';
          _loading = false;
        });
      }
    }
  }

  Map<String, dynamic> get _selectedChannel {
    for (final channel in _channels) {
      if (_intValue(channel['id']) == _channelId) return channel;
    }
    return const {};
  }

  Future<void> _pickProof() async {
    final bytes = await _pickImageBytes(context);
    if (bytes == null || !mounted) return;
    setState(() => _proof = bytes);
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final amountText = _amount.text.trim();
    final amount = double.tryParse(amountText);
    if (_channelId == null) {
      setState(() => _error = 'Choose a receive account.');
      return;
    }
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Enter the amount you sent.');
      return;
    }
    if (_proof == null) {
      setState(() => _error = 'Attach a photo of the transaction as proof.');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final created = await widget.api.topupRequest(
        channelId: _channelId!,
        amount: amountText,
        photoBase64: base64Encode(_proof!),
      );
      if (!mounted) return;
      Navigator.pop(context, created);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on TimeoutException {
      if (mounted) setState(() => _error = 'The request timed out. Try again.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _copyNumber(String number) async {
    await Clipboard.setData(ClipboardData(text: number));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Account number copied.')));
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: inset),
      child: SafeArea(
        top: false,
        child: _loading
            ? const SizedBox(
                height: 220,
                child: Center(child: CircularProgressIndicator()),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Top up points',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: _inkOf(context),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Send the exact amount to one of the receive accounts '
                      'below, then attach the receipt photo. The administrator '
                      'reviews it and sends the points to your balance.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: _mutedOf(context),
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (_channels.isEmpty)
                      Text(
                        _error ??
                            'No receive accounts are available yet. Please '
                                'check back later.',
                        style: TextStyle(color: _mutedOf(context)),
                      )
                    else ...[
                      DropdownButtonFormField<int>(
                        initialValue: _channelId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Send to account',
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          for (final channel in _channels)
                            DropdownMenuItem<int>(
                              value: _intValue(channel['id']),
                              child: Text(
                                '${channel['name'] ?? ''} · '
                                '${channel['account_number'] ?? ''}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: _submitting
                            ? null
                            : (value) => setState(() => _channelId = value),
                      ),
                      const SizedBox(height: 12),
                      _receiveAccountPanel(),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _amount,
                        enabled: !_submitting,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Amount you sent',
                          prefixText: '₱ ',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 16),
                      _proofPicker(),
                    ],
                    if (_error != null && _channels.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: const TextStyle(
                          color: _kStateAlert,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    if (_channels.isNotEmpty)
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _submitting ? null : _submit,
                          icon: _submitting
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.send_rounded),
                          label: Text(
                            _submitting ? 'Sending…' : 'Send top-up request',
                          ),
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _receiveAccountPanel() {
    final channel = _selectedChannel;
    final number = '${channel['account_number'] ?? ''}';
    final holder = '${channel['account_name'] ?? ''}';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _tintOf(context, _accentOf(context)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  holder.isEmpty ? 'Account number' : holder,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _mutedOf(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  number,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.4,
                    color: _inkOf(context),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Copy number',
            onPressed: number.isEmpty ? null : () => _copyNumber(number),
            icon: Icon(Icons.copy_rounded, color: _accentOf(context)),
          ),
        ],
      ),
    );
  }

  Widget _proofPicker() {
    final proof = _proof;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Proof of payment',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: _inkOf(context),
          ),
        ),
        const SizedBox(height: 8),
        if (proof == null)
          InkWell(
            onTap: _submitting ? null : _pickProof,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 22),
              decoration: BoxDecoration(
                border: Border.all(color: _hairlineOf(context)),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.add_photo_alternate_outlined,
                    size: 30,
                    color: _accentOf(context),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Attach the transaction photo',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _mutedOf(context),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  proof,
                  width: 84,
                  height: 84,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Photo attached. Make sure the amount and reference are '
                  'readable.',
                  style: TextStyle(fontSize: 12.5, color: _mutedOf(context)),
                ),
              ),
              TextButton(
                onPressed: _submitting
                    ? null
                    : () => setState(() => _proof = null),
                child: const Text('Remove'),
              ),
            ],
          ),
      ],
    );
  }
}

/// The receipt in the payment-card format: label left, value right, a rule, then
/// the total. A Print button turns the very same rows into a PDF.
class _TopupReceiptDialog extends StatelessWidget {
  const _TopupReceiptDialog({required this.row, required this.user});

  final Map<String, dynamic> row;
  final Map<String, dynamic> user;

  @override
  Widget build(BuildContext context) {
    final rows = _topupReceiptRows(row, user);
    final status = '${row['status'] ?? 'Pending'}';
    final tone = status == 'Completed'
        ? _kStateVehicle
        : status == 'Rejected'
        ? _kStateAlert
        : _accentOf(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Container(
        width: min(380, MediaQuery.sizeOf(context).width - 56),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        decoration: BoxDecoration(
          color: _raisedOf(context),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: _loOf(context).withValues(alpha: 0.5),
              blurRadius: 32,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _IoKey(icon: Icons.receipt_long_rounded, tone: tone),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Top-up receipt',
                      style: TextStyle(
                        color: _inkOf(context),
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _tintOf(context, tone),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        color: tone,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              for (final entry in rows)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.key,
                        style: TextStyle(
                          color: _mutedOf(context),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          entry.value,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: _inkOf(context),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Divider(color: _hairlineOf(context)),
              ),
              Row(
                children: [
                  Text(
                    'Total',
                    style: TextStyle(
                      color: _inkOf(context),
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _topupPeso(row['amount']),
                    style: TextStyle(
                      color: _inkOf(context),
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () async {
                    try {
                      await _printTopupReceipt(row, user);
                    } catch (error) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Could not open the PDF: $error'),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.print_rounded),
                  label: const Text('Print / Save PDF'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
