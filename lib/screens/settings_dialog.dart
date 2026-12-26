import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'parental_gate.dart';
import 'sound_service.dart';

/// The privacy policy page; Google Play wants it linked inside the app too,
/// not only on the store listing.
const privacyPolicyUrl = 'https://sites.google.com/view/coloring-world-privacy';

/// Opens a web page; false when nothing on the device could open it.
typedef LinkOpener = Future<bool> Function(Uri url);

/// Opens [url] in the device's browser, outside the app.
Future<bool> openInBrowser(Uri url) async {
  try {
    return await launchUrl(url, mode: LaunchMode.externalApplication);
  } on PlatformException {
    return false;
  }
}

/// Small settings dialog opened from the gear button on the home screen.
/// [openLink] opens the privacy policy (replaced in tests).
Future<void> showSettingsDialog(
  BuildContext context, {
  LinkOpener openLink = openInBrowser,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _SettingsDialog(openLink: openLink),
  );
}

class _SettingsDialog extends StatefulWidget {
  const _SettingsDialog({required this.openLink});

  final LinkOpener openLink;

  @override
  State<_SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<_SettingsDialog> {
  bool _linkFailed = false;

  // The page opens in the browser, so a grown-up has to answer first.
  Future<void> _openPrivacyPolicy() async {
    final allowed = await showParentalGate(context);
    if (!allowed) return;
    final opened = await widget.openLink(Uri.parse(privacyPolicyUrl));
    if (!mounted) return;
    setState(() => _linkFailed = !opened);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      // Scrollable so the dialog fits in landscape on small phones.
      scrollable: true,
      title: const Text('Settings'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ValueListenableBuilder<bool>(
            valueListenable: SoundService.enabled,
            builder: (context, enabled, _) {
              return SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: Icon(
                  enabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                  size: 30,
                ),
                title: const Text(
                  'Sound',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                subtitle: Text(enabled ? 'On' : 'Off'),
                value: enabled,
                onChanged: (value) {
                  SoundService.setEnabled(value);
                  if (value) SoundService.playClick();
                },
              );
            },
          ),
          ListTile(
            key: const Key('privacy-policy'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.policy_outlined, size: 30),
            title: const Text(
              'Privacy policy',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              _linkFailed
                  ? "Couldn't open the page. Visit $privacyPolicyUrl"
                  : 'For grown-ups',
            ),
            trailing: const Icon(Icons.open_in_new),
            onTap: _openPrivacyPolicy,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
