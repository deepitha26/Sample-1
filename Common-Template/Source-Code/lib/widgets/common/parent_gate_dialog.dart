import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../../core/l10n/app_strings.dart';

/// Simple adult gate (addition prompt) keeping parent controls, resets, and
/// attribution information out of toddlers' accidental taps.
Future<bool> showParentGateDialog(
  BuildContext context, {
  required AppStrings strings,
  int? fixedA,
  int? fixedB,
}) async {
  final rng = Random();
  final a = fixedA ?? (rng.nextInt(6) + 5); // 5..10
  final b = fixedB ?? (rng.nextInt(6) + 4); // 4..9

  final passed = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (_) => _ParentGateDialog(
      strings: strings,
      a: a,
      b: b,
    ),
  );
  return passed ?? false;
}

class _ParentGateDialog extends StatefulWidget {
  final AppStrings strings;
  final int a;
  final int b;

  const _ParentGateDialog({
    required this.strings,
    required this.a,
    required this.b,
  });

  @override
  State<_ParentGateDialog> createState() => _ParentGateDialogState();
}

class _ParentGateDialogState extends State<_ParentGateDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final parsed = int.tryParse(_controller.text.trim());
    if (parsed == widget.a + widget.b) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _errorText = widget.strings.parentGateError);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Row(
        children: [
          const Icon(Icons.lock_outline_rounded, size: 26),
          const SizedBox(width: 10),
          Flexible(child: Text(widget.strings.parentGateTitle)),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.strings.parentGatePrompt),
            const SizedBox(height: 14),
            Center(
              child: Text(
                '${widget.a} + ${widget.b} = ?',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              autofocus: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                hintText: '?',
                errorText: _errorText,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(widget.strings.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.strings.confirm),
        ),
      ],
    );
  }
}
