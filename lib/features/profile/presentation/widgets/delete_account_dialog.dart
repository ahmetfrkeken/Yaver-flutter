import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/data_state.dart';
import '../../../../core/utils/error_utils.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/delete_account_provider.dart';

/// Hesap silme onayı: ne silineceğini anlatır ve şifreyi ister.
/// Hesap silinirse true döner (oturum o sırada kapanmıştır). Yanlış şifrede diyalog açık kalır.
Future<bool> showDeleteAccountDialog(BuildContext context) async {
  final deleted = await showDialog<bool>(context: context, builder: (_) => const _DeleteAccountDialog());
  return deleted ?? false;
}

class _DeleteAccountDialog extends ConsumerStatefulWidget {
  const _DeleteAccountDialog();

  @override
  ConsumerState<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends ConsumerState<_DeleteAccountDialog> {
  final _passwordController = TextEditingController();
  final _passwordFocus = FocusNode();
  bool _obscure = true;

  @override
  void dispose() {
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final password = _passwordController.text;
    if (password.isEmpty) return;

    final result = await ref.read(deleteAccountProvider.notifier).deleteAccount(password);
    if (!mounted) return;
    switch (result) {
      case DataSuccess():
        Navigator.of(context).pop(true);
      case DataError():
        // Alan istek sırasında kapalıydı ve odağı kaybetti. Tekrar açıldığı kareden sonra odaklan
        // (hâlâ kapalıyken istenen odak yok sayılır).
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _passwordFocus.requestFocus();
        });
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final state = ref.watch(deleteAccountProvider);
    final isLoading = state is DataLoading;

    return AlertDialog(
      icon: Icon(Icons.warning_amber_rounded, color: colorScheme.error, size: 32),
      title: Text(l10n.deleteAccountTitle, textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.deleteAccountDescription, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          ValueListenableBuilder(
            valueListenable: _passwordController,
            builder: (context, _, _) => TextField(
              controller: _passwordController,
              focusNode: _passwordFocus,
              enabled: !isLoading,
              obscureText: _obscure,
              autofocus: true,
              onChanged: (_) => ref.read(deleteAccountProvider.notifier).clearError(),
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: l10n.deleteAccountPasswordLabel,
                errorText: state is DataError ? state.userMessage(context) : null,
                errorMaxLines: 3,
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                ),
              ),
            ),
          ),
        ],
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        TextButton(onPressed: isLoading ? null : () => Navigator.of(context).pop(false), child: Text(l10n.cancel)),
        ValueListenableBuilder(
          valueListenable: _passwordController,
          builder: (context, value, _) => TextButton(
            onPressed: isLoading || value.text.isEmpty ? null : _submit,
            style: TextButton.styleFrom(foregroundColor: colorScheme.error),
            child: isLoading
                ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(l10n.deleteAccountConfirm),
          ),
        ),
      ],
    );
  }
}
