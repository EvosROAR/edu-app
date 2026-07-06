import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../constants.dart';
import '../../services/auth_service.dart';
import '../../services/locale_service.dart';
import '../../services/onboarding_service.dart';
import '../../utils/auth_error_messages.dart';
import '../../utils/auth_validators.dart';
import '../../widgets/auth/password_field.dart';
import '../../widgets/auth/language_toggle.dart';
import '../onboarding/onboarding_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();
  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = context.read<LocaleService>().l10n;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final auth = context.read<AuthService>();
      final onboarding = context.read<OnboardingService>();
      // Must run BEFORE signUp — auth state change mounts Home immediately.
      await onboarding.prepareNewUser();
      await auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        displayName: _nameController.text.trim(),
      );
      if (!mounted) return;
      Navigator.of(context).pop();

      // Pop register first, then open onboarding so Skip does not reveal Signup.
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final navContext = rootNavigatorKey.currentContext;
        if (navContext == null || !onboarding.shouldShowOnboarding) {
          onboarding.clearPendingSignupOnboarding();
          return;
        }
        await showOnboarding(navContext);
        onboarding.clearPendingSignupOnboarding();
      });
    } on FirebaseAuthException catch (e) {
      context.read<OnboardingService>().clearPendingSignupOnboarding();
      setState(() => _error = authErrorMessage(e, l10n, signingUp: true));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.createAccount),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: AuthLanguageToggle(),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: AutofillGroup(
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _nameController,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        autofillHints: const [AutofillHints.name],
                        decoration: InputDecoration(labelText: l10n.fullName),
                        validator: (v) =>
                            AuthValidators.requiredText(v, l10n.requiredField),
                        onFieldSubmitted: (_) => _emailFocus.requestFocus(),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _emailController,
                        focusNode: _emailFocus,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(labelText: l10n.email),
                        validator: (v) => AuthValidators.email(v, l10n.invalidEmail),
                        onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                      ),
                      const SizedBox(height: 12),
                      PasswordField(
                        controller: _passwordController,
                        focusNode: _passwordFocus,
                        label: l10n.password,
                        hint: l10n.passwordMin,
                        textInputAction: TextInputAction.next,
                        validator: (v) => AuthValidators.password(v, l10n.passwordMin),
                        onFieldSubmitted: (_) => _confirmFocus.requestFocus(),
                      ),
                      const SizedBox(height: 12),
                      PasswordField(
                        controller: _confirmPasswordController,
                        focusNode: _confirmFocus,
                        label: l10n.confirmPassword,
                        textInputAction: TextInputAction.done,
                        validator: (v) => AuthValidators.confirmPassword(
                          v,
                          _passwordController.text,
                          l10n.passwordMismatch,
                        ),
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.error_outline,
                                  size: 18,
                                  color: Theme.of(context).colorScheme.error),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _error!,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.onErrorContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: _loading ? null : _submit,
                        child: _loading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(l10n.createAccount),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
