import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/user.dart';
import '../../../core/network/data_state.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/utils/error_utils.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import 'providers/auth_provider.dart';

/// Giriş ve kayıt tek ekranda (Android'deki LoginScreen gibi mod değiştirerek).
class AuthScreen extends ConsumerStatefulWidget {
  final bool sessionExpired;
  final bool accountDeleted;

  const AuthScreen({super.key, this.sessionExpired = false, this.accountDeleted = false});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  static const int _minPasswordLength = 8; // backend ile aynı kural

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isRegisterMode = false;
  bool _obscurePassword = true;

  /// "Oturumun süresi doldu" uyarısı sadece kullanıcı bir işlem yapana kadar görünür.
  late bool _showSessionExpired = widget.sessionExpired;
  late bool _showAccountDeleted = widget.accountDeleted;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _toggleMode() {
    setState(() {
      _isRegisterMode = !_isRegisterMode;
      _showSessionExpired = false;
      _showAccountDeleted = false;
    });
    _formKey.currentState?.reset();
    ref.read(authProvider.notifier).reset();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final notifier = ref.read(authProvider.notifier);
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (_isRegisterMode) {
      notifier.register(email, password);
    } else {
      notifier.login(email, password);
    }
  }

  String? _validateEmail(String? value, AppLocalizations l10n) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return l10n.fieldCannotBeEmpty;
    if (!email.contains('@') || !email.contains('.')) return l10n.invalidEmail;
    return null;
  }

  String? _validatePassword(String? value, AppLocalizations l10n) {
    final password = value ?? '';
    if (password.isEmpty) return l10n.fieldCannotBeEmpty;
    if (_isRegisterMode && password.length < _minPasswordLength) return l10n.passwordTooShort;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final authState = ref.watch(authProvider);
    final isLoading = authState is DataLoading;

    ref.listen<DataState<User>>(authProvider, (previous, next) {
      if (next is DataSuccess<User>) context.go(AppRoutes.tasks);
    });

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: AppLogo()),
                    const SizedBox(height: 32),
                    Text(
                      _isRegisterMode ? l10n.createAccount : l10n.welcomeBack,
                      style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isRegisterMode ? l10n.signUpSubtitle : l10n.signInSubtitle,
                      style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 24),

                    if (_showAccountDeleted && authState is DataInitial) ...[
                      MessageBanner(message: l10n.accountDeleted, isError: false),
                      const SizedBox(height: 16),
                    ],
                    if (_showSessionExpired && authState is DataInitial) ...[
                      MessageBanner(message: l10n.sessionExpired, isError: false),
                      const SizedBox(height: 16),
                    ],
                    if (authState is DataError<User>) ...[
                      MessageBanner(message: authState.userMessage(context)),
                      const SizedBox(height: 16),
                    ],

                    TextFormField(
                      controller: _emailController,
                      enabled: !isLoading,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      autocorrect: false,
                      decoration: InputDecoration(
                        labelText: l10n.email,
                        hintText: l10n.emailHint,
                        prefixIcon: const Icon(Icons.mail_outline_rounded),
                      ),
                      validator: (v) => _validateEmail(v, l10n),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      enabled: !isLoading,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      autofillHints: [_isRegisterMode ? AutofillHints.newPassword : AutofillHints.password],
                      onFieldSubmitted: (_) => _submit(),
                      decoration: InputDecoration(
                        labelText: l10n.password,
                        hintText: _isRegisterMode ? l10n.passwordHint : null,
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          icon: Icon(
                            _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: (v) => _validatePassword(v, l10n),
                    ),
                    const SizedBox(height: 24),

                    FilledButton(
                      onPressed: isLoading ? null : _submit,
                      child: isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5),
                            )
                          : Text(_isRegisterMode ? l10n.signUp : l10n.signIn),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: isLoading ? null : _toggleMode,
                      child: Text(_isRegisterMode ? l10n.alreadyHaveAccountSignIn : l10n.noAccountSignUp),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
