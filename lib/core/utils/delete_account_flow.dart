import 'package:flutter/material.dart';
import 'package:restart_tagxi/l10n/app_localizations.dart';

const _danger = Color(0xFFE53935);
const _confirmWord = 'DELETE';

/// Two-step delete-account confirmation.
///
/// Step 1: warning dialog (Cancel / Continue).
/// Step 2: final dialog where the user must type "DELETE" before the
///         Delete button is enabled (Cancel / Delete Account).
///
/// Returns `true` only when the user completed both steps.
Future<bool> confirmDeleteAccount(BuildContext context) async {
  final step1 = await showDialog<bool>(
    context: context,
    builder: (_) => const _DeleteWarningDialog(),
  );
  if (step1 != true || !context.mounted) return false;

  final step2 = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const _DeleteFinalDialog(),
  );
  return step2 == true;
}

class _DeleteWarningDialog extends StatelessWidget {
  const _DeleteWarningDialog();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _DangerIcon(icon: Icons.warning_amber_rounded),
          const SizedBox(height: 16),
          Text('${t.deleteAccount}?',
              textAlign: TextAlign.center,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text(t.deleteText,
              textAlign: TextAlign.center,
              style:
                  TextStyle(fontSize: 15, color: Theme.of(context).hintColor)),
        ],
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      actions: [
        _DialogButtons(
          cancelLabel: t.cancel,
          confirmLabel: t.continueN,
          onConfirm: () => Navigator.pop(context, true),
        ),
      ],
    );
  }
}

class _DeleteFinalDialog extends StatefulWidget {
  const _DeleteFinalDialog();

  @override
  State<_DeleteFinalDialog> createState() => _DeleteFinalDialogState();
}

class _DeleteFinalDialogState extends State<_DeleteFinalDialog> {
  final _controller = TextEditingController();

  bool get _matches => _controller.text.trim().toUpperCase() == _confirmWord;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _DangerIcon(icon: Icons.delete_forever_rounded),
            const SizedBox(height: 16),
            Text(t.deleteAccountFinalTitle,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(t.deleteAccountFinalMsg,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 15, color: Theme.of(context).hintColor)),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              autofocus: true,
              textAlign: TextAlign.center,
              textCapitalization: TextCapitalization.characters,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: 2),
              decoration: InputDecoration(
                hintText: t.deleteAccountTypeHint,
                hintStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _danger, width: 1.5),
                ),
              ),
            ),
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      actions: [
        _DialogButtons(
          cancelLabel: t.cancel,
          confirmLabel: t.deleteAccount,
          onConfirm: _matches ? () => Navigator.pop(context, true) : null,
        ),
      ],
    );
  }
}

class _DangerIcon extends StatelessWidget {
  final IconData icon;
  const _DangerIcon({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _danger.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: _danger, size: 36),
    );
  }
}

class _DialogButtons extends StatelessWidget {
  final String cancelLabel;
  final String confirmLabel;
  final VoidCallback? onConfirm;

  const _DialogButtons({
    required this.cancelLabel,
    required this.confirmLabel,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context, false),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(cancelLabel,
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: onConfirm,
            style: ElevatedButton.styleFrom(
              backgroundColor: _danger,
              foregroundColor: Colors.white,
              disabledBackgroundColor: _danger.withValues(alpha: 0.35),
              disabledForegroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(confirmLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }
}
