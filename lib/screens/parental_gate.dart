import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Shows a simple adult-level question before actions that leave the app
/// (e.g. the share sheet). Returns true only when the answer is correct.
Future<bool> showParentalGate(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const _ParentalGateDialog(),
  );
  return result ?? false;
}

class _ParentalGateDialog extends StatefulWidget {
  const _ParentalGateDialog();

  @override
  State<_ParentalGateDialog> createState() => _ParentalGateDialogState();
}

class _ParentalGateDialogState extends State<_ParentalGateDialog> {
  final _random = Random();
  final _controller = TextEditingController();
  late int _a;
  late int _b;
  String? _error;

  @override
  void initState() {
    super.initState();
    _newQuestion();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Multiplication with factors 6-9 keeps the question easy for adults
  // and hard to guess for young children.
  void _newQuestion() {
    _a = 6 + _random.nextInt(4);
    _b = 6 + _random.nextInt(4);
    _controller.clear();
  }

  void _submit() {
    final answer = int.tryParse(_controller.text.trim());
    if (answer == _a * _b) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _error = 'That is not right. Try this one.';
      _newQuestion();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      // Scrollable so the dialog fits in landscape with the keyboard open.
      scrollable: true,
      title: const Text('Ask a grown-up'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('To continue, please answer:'),
          const SizedBox(height: 12),
          Text(
            'What is $_a × $_b?',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              hintText: 'Answer',
              errorText: _error,
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('OK'),
        ),
      ],
    );
  }
}
