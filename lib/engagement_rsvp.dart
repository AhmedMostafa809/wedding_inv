import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'data/fezoo.dart';
import 'theme/fezoo_style.dart';

import 'engagement_post_native.dart'
    if (dart.library.js_interop) 'engagement_post_web.dart';

typedef EngagementResponse = ({String name, bool attending});

Uri engagementFormUri(EngagementResponse response, {String template = Wedding.form}) {
  final uri = Uri.parse(template);
  final fields = uri.queryParameters.entries.where((e) => e.key.startsWith('entry.'));
  if (uri.scheme != 'https' ||
      uri.host != 'docs.google.com' ||
      !RegExp(r'^/forms/d/e/[\w-]+/viewform$').hasMatch(uri.path) ||
      !fields.any((e) => e.value == 'GUEST_NAME') ||
      !fields.any((e) => e.value == 'Yes')) {
    throw const FormatException('Invalid wedding RSVP form URL');
  }
  return uri.replace(
    queryParameters: uri.queryParameters.map(
      (key, value) => MapEntry(
        key,
        value == 'GUEST_NAME'
            ? response.name
            : key.startsWith('entry.') && value == 'Yes'
            ? (response.attending ? 'Yes' : 'No')
            : value,
      ),
    ),
  );
}

Uri shareReply(EngagementResponse response) {
  final answer = response.attending ? 'I will attend' : 'I cannot attend';
  return Uri.https('wa.me', '/', {
    'text': '${Wedding.names} — ${Wedding.controller.dateLabel}\n${response.name}: $answer.',
  });
}

Future<void> sendEngagementResponse(EngagementResponse response) async {
  if (Wedding.form.isEmpty) {
    if (!await launchUrl(shareReply(response), webOnlyWindowName: '_blank')) {
      throw StateError('Could not open WhatsApp');
    }
    return;
  }
  final form = engagementFormUri(response);
  final fields = Map.of(form.queryParameters)
    ..removeWhere((key, _) => !key.startsWith('entry.'));
  final endpoint = form.replace(
    pathSegments: [
      ...form.pathSegments.take(form.pathSegments.length - 1),
      'formResponse',
    ],
    query: '',
  );
  await postAttendance(endpoint, Uri(queryParameters: fields).query)
      .timeout(const Duration(seconds: 15));
}

class EngagementRsvpDialog extends StatefulWidget {
  const EngagementRsvpDialog({
    super.key,
    this.response,
    this.send = sendEngagementResponse,
  });

  final EngagementResponse? response;
  final Future<void> Function(EngagementResponse) send;

  @override
  State<EngagementRsvpDialog> createState() => _EngagementRsvpDialogState();
}

class _EngagementRsvpDialogState extends State<EngagementRsvpDialog> {
  static const _ink = Stationery.ink;
  static const _muted = Color(0xff705a49);
  static const _accent = Color(0xff803927);
  late final _name = TextEditingController(text: widget.response?.name);
  late bool? _attending = widget.response?.attending;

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
      await widget.send(response);
      if (mounted) Navigator.pop(context, response);
    } catch (_) {
      if (mounted) {
        setState(() {
          _sending = false;
          _error = 'Could not send your RSVP. Check your connection and tap your answer to retry.';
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
                  _error ?? (Wedding.form.isEmpty
                      ? 'Choose your answer, then select the couple in WhatsApp and tap Send.'
                      : 'Tap your answer to send your RSVP.'),
                  textAlign: TextAlign.center,
                ),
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
