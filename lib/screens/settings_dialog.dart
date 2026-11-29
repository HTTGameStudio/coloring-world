import 'package:flutter/material.dart';

import 'sound_service.dart';

/// Small settings dialog opened from the gear button on the home screen.
Future<void> showSettingsDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => const _SettingsDialog(),
  );
}

class _SettingsDialog extends StatelessWidget {
  const _SettingsDialog();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Settings'),
      content: ValueListenableBuilder<bool>(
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
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
