import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/features/auth/presentation/providers/auth_provider.dart';
import 'package:wanderly/shared/widgets/wanderly_button.dart';
import 'package:wanderly/shared/widgets/wanderly_input.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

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

  String _errorMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          return 'An account with this email already exists.';
        case 'weak-password':
          return 'Password should be at least 6 characters.';
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'network-request-failed':
          return 'Network error. Check your connection.';
        default:
          return error.message ?? 'Sign up failed. Please try again.';
      }
    }
    return 'Sign up failed. Please try again.';
  }

  Future<void> _createAccount() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(authNotifierProvider.notifier).createAccount(
          email: _emailController.text,
          password: _passwordController.text,
          displayName: _nameController.text.trim(),
        );
  }

  Future<void> _signInWithGoogle() async {
    await ref.read(authNotifierProvider.notifier).signInWithGoogle();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    ref.listen(authNotifierProvider, (_, next) {
      next.whenOrNull(
        error: (error, _) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              backgroundColor: Colors.red[800],
              content: Text(_errorMessage(error)),
            ),
          );
        },
      );
    });

    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      backgroundColor: cs.surface,
      body: Stack(
        children: [
          // ── Background Glows ──
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cs.primary.withOpacity(0.05),
              ),
            ),
          ),
          Positioned(
            bottom: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cs.secondary.withOpacity(0.04),
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: WanderlySpacing.xxxl),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: WanderlySpacing.md),

                      // Back Button
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          onPressed: () => context.go('/login'),
                          icon: const Icon(Icons.arrow_back_rounded),
                          style: IconButton.styleFrom(
                            backgroundColor: cs.surfaceContainerHigh,
                            foregroundColor: cs.onSurface,
                          ),
                        ),
                      ),

                      const SizedBox(height: WanderlySpacing.lg),

                      // Logo Mark
                      Center(
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            borderRadius: WanderlyRadius.medium,
                            boxShadow: [
                              BoxShadow(
                                color: cs.primary.withOpacity(0.18),
                                blurRadius: 15,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: WanderlyRadius.medium,
                            child: Image.asset(
                              'assets/images/app_logo.jpg',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: WanderlySpacing.xl),

                      Text(
                        'Create Account',
                        style: tt.headlineMedium?.copyWith(
                          color: cs.onSurface,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Join thousands of explorers worldwide',
                        style: tt.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant.withOpacity(0.8),
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: WanderlySpacing.xxl),

                      // ── Form container card ──
                      Container(
                        padding: const EdgeInsets.all(WanderlySpacing.lg),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLow,
                          borderRadius: WanderlyRadius.large,
                          border: Border.all(
                            color: cs.outlineVariant.withOpacity(0.15),
                          ),
                        ),
                        child: Column(
                          children: [
                            WanderlyInput(
                              label: 'Full Name',
                              controller: _nameController,
                              prefixIcon: Icons.person_outline_rounded,
                              keyboardType: TextInputType.name,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.name],
                              onSubmitted: (_) =>
                                  FocusScope.of(context).requestFocus(_emailFocus),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Name is required';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: WanderlySpacing.md),
                            WanderlyInput(
                              label: 'Email Address',
                              controller: _emailController,
                              focusNode: _emailFocus,
                              prefixIcon: Icons.mail_outline_rounded,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.email],
                              onSubmitted: (_) =>
                                  FocusScope.of(context).requestFocus(_passwordFocus),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Email is required';
                                }
                                if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v.trim())) {
                                  return 'Enter a valid email';
                                }
                                final domain = v.trim().split('@').last.toLowerCase();
                                const typos = ['gamil.com', 'gmal.com', 'gmail.co', 'gmai.com'];
                                if (typos.contains(domain)) {
                                  return 'Did you mean gmail.com?';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: WanderlySpacing.md),
                            WanderlyInput(
                              label: 'Password',
                              controller: _passwordController,
                              focusNode: _passwordFocus,
                              isPassword: true,
                              prefixIcon: Icons.lock_outline_rounded,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.newPassword],
                              onSubmitted: (_) =>
                                  FocusScope.of(context).requestFocus(_confirmFocus),
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Password is required';
                                if (v.length < 6) {
                                  return 'Password must be at least 6 characters';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: WanderlySpacing.md),
                            WanderlyInput(
                              label: 'Confirm Password',
                              controller: _confirmPasswordController,
                              focusNode: _confirmFocus,
                              isPassword: true,
                              prefixIcon: Icons.lock_outline_rounded,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _createAccount(),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return 'Please confirm your password';
                                }
                                if (v != _passwordController.text) {
                                  return 'Passwords do not match';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: WanderlySpacing.xl),

                      WanderlyButton(
                        label: 'Create Account',
                        isLoading: isLoading,
                        onPressed: _createAccount,
                      ),

                      const SizedBox(height: WanderlySpacing.xl),

                      Row(
                        children: [
                          Expanded(child: Divider(color: cs.outlineVariant.withOpacity(0.2))),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: WanderlySpacing.md),
                            child: Text(
                              'or continue with',
                              style: tt.labelMedium?.copyWith(
                                color: cs.onSurfaceVariant.withOpacity(0.6),
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: cs.outlineVariant.withOpacity(0.2))),
                        ],
                      ),

                      const SizedBox(height: WanderlySpacing.xl),

                      // Sleek Google Card Button
                      OutlinedButton.icon(
                        onPressed: isLoading ? null : _signInWithGoogle,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: cs.onSurface,
                          side: BorderSide(color: cs.outlineVariant.withOpacity(0.3)),
                          shape: const StadiumBorder(),
                          padding: const EdgeInsets.symmetric(vertical: WanderlySpacing.md),
                        ),
                        icon: const _GoogleLogo(),
                        label: const Text(
                          'Google Account',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),

                      const SizedBox(height: WanderlySpacing.xxl),

                      Center(
                        child: TextButton(
                          onPressed: () => context.go('/login'),
                          child: RichText(
                            text: TextSpan(
                              text: 'Already have an account? ',
                              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                              children: [
                                TextSpan(
                                  text: 'Log in',
                                  style: tt.bodyMedium?.copyWith(
                                    color: cs.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: WanderlySpacing.xl),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoogleLogo extends StatelessWidget {
  const _GoogleLogo();
  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 20,
      height: 20,
      child: Center(
        child: Text(
          'G',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: Color(0xFF4285F4),
            height: 1.1,
          ),
        ),
      ),
    );
  }
}
