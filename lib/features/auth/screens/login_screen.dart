import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/language_switcher.dart';
import 'package:go_router/go_router.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/providers/firebase_auth_provider.dart';
import '../../../core/utils/ui_utils.dart';
import '../../../core/widgets/loading_dialog.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isCaptchaVerified = false;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Citizen Connect Login'),
        actions: const [LanguageSwitcher()],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(Icons.security, size: 80, color: theme.primaryColor),
                const SizedBox(height: 16),
                Text(
                  'Welcome to Citizen Connect',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: theme.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.translate('email'),
                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                  validator: (value) =>
                      value != null && value.contains('@') ? null : 'Enter a valid email',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.translate('password'),
                    prefixIcon: const Icon(Icons.lock_outline),
                  ),
                  obscureText: true,
                  validator: (value) =>
                      value != null && value.isNotEmpty ? null : 'Enter password',
                ),
                const SizedBox(height: 16),
                // Mock Captcha UI
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.white,
                  ),
                  child: Row(
                    children: [
                      Checkbox(
                        value: _isCaptchaVerified,
                        onChanged: (val) {
                          setState(() {
                            _isCaptchaVerified = val ?? false;
                          });
                        },
                      ),
                      const Text('I am not a robot'),
                      const Spacer(),
                      const Icon(Icons.recycling, size: 24, color: Colors.grey),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  child: Text(AppLocalizations.of(context)!.translate('login').toUpperCase()),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => context.push('/forgot-password'),
                    child: Text(
                      'Forgot Password?',
                      style: TextStyle(color: Theme.of(context).primaryColor),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("${AppLocalizations.of(context)!.translate('dont_have_account')} "),
                    TextButton(
                      onPressed: () => context.push('/signup'),
                      child: Text(AppLocalizations.of(context)!.translate('signup')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_isCaptchaVerified) {
      UiUtils.showError(context, 'Please verify the Captcha');
      return;
    }

    // Show Loading Dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const LoadingDialog(
        title: 'Logging in...',
        message: 'Please wait while we verify your credentials.',
      ),
    );

    setState(() => _isLoading = true);
    
    try {
      await ref.read(firebaseAuthProvider.notifier).signIn(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          );

      if (!mounted) return;

      Navigator.pop(context); // Pop loading dialog

      // After signIn returns, wait a bit for the auth state listener to update the user object
      // or check the state again.
      final authState = ref.read(firebaseAuthProvider);
      if (authState.error == null) {
        UiUtils.showSuccess(context, 'Login Successful! Redirecting...');
      } else {
        UiUtils.showError(context, authState.error ?? 'Login failed');
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Pop dialog on error
        UiUtils.showError(context, 'Login Failed: ${e.toString()}');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
