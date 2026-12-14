import 'dart:convert';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'data/fezoo.dart';
import 'engagement_post_native.dart'
    if (dart.library.js_interop) 'engagement_post_web.dart';
import 'theme/fezoo_style.dart';

typedef EngagementResponse = ({String name, bool attending});

// One receipt per invitation session, including retries and changed answers.
final _receipt = _newReceipt();

String _newReceipt() {
  final random = Random.secure();
  return List.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

Future<void> sendEngagementResponse(
  EngagementResponse response, {
  String url = Wedding.rsvpUrl,
  Future<String> Function(Uri, String) post = postAttendance,
}) async {
  final endpoint = Uri.parse(url);
  if (endpoint.scheme != 'https' ||
      endpoint.host != 'script.google.com' ||
      !RegExp(r'^/macros/s/[\w-]+/exec$').hasMatch(endpoint.path)) {
    throw const FormatException('Missing wedding RSVP web app');
  }
  final body = Uri(queryParameters: {
    'name': response.name.trim(),
    'answer': response.attending ? 'Yes' : 'No',
    'receipt': _receipt,
  }).query;
  final result = await post(endpoint, body).timeout(const Duration(seconds: 25));
  final confirmation = jsonDecode(result);
  if (confirmation is! Map ||
      confirmation['saved'] != true ||
      confirmation['receipt'] != _receipt) {
    throw StateError('Missing RSVP confirmation');
  }
}

class EngagementRsvpDialog extends StatefulWidget {
  const EngagementRsvpDialog({
    super.key,
    this.response,
    this.send,
  });

  final EngagementResponse? response;
  final Future<void> Function(EngagementResponse)? send;

  @override
  State<EngagementRsvpDialog> createState() => _EngagementRsvpDialogState();
}

class _EngagementRsvpDialogState extends State<EngagementRsvpDialog> {
  static const _ink = Stationery.ink;
  static const _muted = Color(0xff705a49);
  static const _accent = Color(0xff803927);
  late final _name = TextEditingController(text: widget.response?.name);
  late bool? _attending = widget.response?.attending;

  bool get _configured => widget.send != null || Wedding.rsvpUrl.isNotEmpty;
  bool _sending = false;
  String? _error;

  Future<void> _submit(bool value) async {
    final name = _name.text.trim();
    if (_sending || name.isEmpty) return;
    setState(() {
      _sending = true;
      _attending = value;
      _error = null;
    });
    final response = (name: name, attending: value);
    try {
      await (widget.send ?? sendEngagementResponse)(response);
      if (mounted) Navigator.pop(context, response);
    } catch (_) {
      if (mounted) {
        setState(() {
          _sending = false;
          _error = 'We couldn’t confirm your RSVP. Tap your answer to retry.';
        });
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xfffff9f0),
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      constraints: const BoxConstraints(maxWidth: 448),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: DefaultTextStyle(
        style: const TextStyle(
          fontFamily: 'Montserrat',
          color: _ink,
          fontSize: 13,
          height: 1.5,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: IconButton.filledTonal(
                  tooltip: 'Close',
                  onPressed: _sending ? null : () => Navigator.pop(context),
                  icon: const Icon(Icons.close, size: 17),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xfff1f2f4),
                    foregroundColor: _muted,
                  ),
                ),
              ),
              const Text(
                'Confirm your attendance',
                style: TextStyle(
                  fontFamily: 'CormorantGaramond',
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 6),
              if (!_configured)
                const Text(
                  'Online reservations are not open yet. Please check back soon.',
                  style: TextStyle(color: _muted),
                )
              else ...[
                const Text(
                  'Your presence would be an honor. Please RSVP so we can prepare the warmest welcome for you.',
                  style: TextStyle(color: _muted),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Your name',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _name,
                  enabled: !_sending,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  maxLength: 80,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(
                    fontFamilyFallback: ['Amiri'],
                    fontFamily: 'Montserrat',
                    color: _ink,
                    fontSize: 14,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter your name',
                    hintStyle: const TextStyle(color: _muted, fontSize: 13),
                    counterText: '',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xffdce0e7)),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Will you attend?',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                _option(true, 'I will attend', Icons.check),
                const SizedBox(height: 8),
                _option(false, "Sorry, I can't make it", Icons.close),
                const SizedBox(height: 16),
                if (_sending)
                  const LinearProgressIndicator()
                else
                  Text(
                    _error ?? 'Tap your answer to save your RSVP.',
                    textAlign: TextAlign.center,
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _option(bool value, String label, IconData icon) {
    final selected = _attending == value;
    final accent = value ? const Color(0xff00b981) : _accent;
    return Semantics(
      selected: selected,
      child: OutlinedButton(
        onPressed: _sending || _name.text.trim().isEmpty
            ? null
            : () => _submit(value),
        style: OutlinedButton.styleFrom(
          backgroundColor: selected
              ? (value ? const Color(0xfff3fcf8) : const Color(0xfff7e8ee))
              : const Color(0xfffafbfc),
          foregroundColor: selected
              ? (value ? const Color(0xff00734e) : _accent)
              : _ink,
          side: BorderSide(
            color: selected ? accent : const Color(0xffe9ebef),
            width: selected ? 2 : 1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          minimumSize: const Size.fromHeight(60),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          textStyle: const TextStyle(
            fontFamily: 'Montserrat',
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: selected ? accent : const Color(0xffe4e7ec),
              foregroundColor: selected ? Colors.white : _muted,
              child: Icon(icon, size: 17),
            ),
            const SizedBox(width: 14),
            Expanded(child: Text(label)),
          ],
        ),
      ),
    );
  }
}
