import 'package:material_ui/material_ui.dart';

import '../../core/design_system/components/components.dart';
import '../../core/services/auth_service.dart';

/// Clean, keyboard-safe Velora sign-in screen with inline validation and
/// one-tap demo sign-in.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.authService,
  });

  final AuthSessionService authService;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController(
    text: 'ram@valence.demo',
  );
  final TextEditingController _passwordController = TextEditingController(
    text: 'valence-demo-2026',
  );

  String? _emailError;
  String? _passwordError;
  bool _submitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _validate() {
    final String email = _emailController.text.trim();
    final String password = _passwordController.text;
    String? emailErr;
    String? passErr;

    if (email.isEmpty || !email.contains('@') || !email.contains('.')) {
      emailErr = 'Enter a valid email address.';
    }
    if (password.length < 6) {
      passErr = 'Password must be at least 6 characters.';
    }

    setState(() {
      _emailError = emailErr;
      _passwordError = passErr;
    });
    return emailErr == null && passErr == null;
  }

  Future<void> _submit() async {
    if (_submitting || !_validate()) return;
    setState(() => _submitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    setState(() => _submitting = false);
    widget.authService.signIn();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.typography;
    final bp = context.breakpoints;

    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: bp.horizontalPadding,
              vertical: AppSpacing.s24,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: VeloraWordmark(iconSize: 32, fontSize: 22),
                  ),
                  const SizedBox(height: AppSpacing.s32),
                  Text('Sign in to Valence', style: t.largeTitle),
                  const SizedBox(height: AppSpacing.s8),
                  Text(
                    'Access your personal cashflow, cards, and savings vaults.',
                    style: t.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.s32),
                  AppTextInput(
                    label: 'Email address',
                    controller: _emailController,
                    hintText: 'name@domain.com',
                    errorText: _emailError,
                    prefixIcon: Icons.mail_outline_rounded,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const <String>[AutofillHints.email],
                    onChanged: (_) {
                      if (_emailError != null) {
                        setState(() => _emailError = null);
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.s16),
                  AppPasswordInput(
                    label: 'Password',
                    controller: _passwordController,
                    hintText: 'Enter your password',
                    errorText: _passwordError,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) {
                      if (_passwordError != null) {
                        setState(() => _passwordError = null);
                      }
                    },
                    onSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: AppSpacing.s24),
                  AppButton(
                    label: 'Sign in',
                    size: AppButtonSize.large,
                    expand: true,
                    isLoading: _submitting,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  AppButton(
                    label: 'Continue with Demo Passcode',
                    variant: AppButtonVariant.secondary,
                    size: AppButtonSize.regular,
                    expand: true,
                    leadingIcon: Icons.fingerprint_rounded,
                    onPressed: _submitting ? null : widget.authService.signIn,
                  ),
                  const SizedBox(height: AppSpacing.s24),
                  Text(
                    'Local portfolio workspace using fictional balances only.',
                    textAlign: TextAlign.center,
                    style: t.supportingText,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
