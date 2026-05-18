import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/features/auth/presentation/providers/auth_provider.dart';
import 'package:wanderly/shared/widgets/wanderly_button.dart';
import 'package:wanderly/shared/widgets/wanderly_input.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocus = FocusNode();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  String _errorMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'user-not-found':
        case 'invalid-credential':
          return 'No account found with these credentials.';
        case 'wrong-password':
          return 'Incorrect password. Please try again.';
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'too-many-requests':
          return 'Too many attempts. Please try again later.';
        case 'network-request-failed':
          return 'Network error. Check your connection.';
        default:
          return error.message ?? 'Sign in failed. Please try again.';
      }
    }
    return 'Sign in failed. Please try again.';
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
    await ref
        .read(authNotifierProvider.notifier)
        .signInWithEmailAndPassword(
          _emailController.text,
          _passwordController.text,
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
            top: -120,
            right: -120,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cs.primary.withOpacity(0.06),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -100,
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
                      const SizedBox(height: WanderlySpacing.xl),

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

                      const SizedBox(height: WanderlySpacing.xxl),

                      Text(
                        'Welcome Back',
                        style: tt.headlineMedium?.copyWith(
                          color: cs.onSurface,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Sign in to continue your journey',
                        style: tt.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant.withOpacity(0.8),
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: WanderlySpacing.xxxl),

                      // ── Inputs container ──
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
                              label: 'Email Address',
                              controller: _emailController,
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
                              textInputAction: TextInputAction.done,
                              autofillHints: const [AutofillHints.password],
                              onSubmitted: (_) => _signIn(),
                              validator: (v) {
                                if (v == null || v.isEmpty) return 'Password is required';
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: WanderlySpacing.sm),

                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => _showForgotPassword(context),
                          child: Text(
                            'Forgot Password?',
                            style: TextStyle(
                              color: cs.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: WanderlySpacing.md),

                      WanderlyButton(
                        label: 'Sign In',
                        isLoading: isLoading,
                        onPressed: _signIn,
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

                      const SizedBox(height: WanderlySpacing.xxxl),

                      Center(
                        child: TextButton(
                          onPressed: () => context.go('/signup'),
                          child: RichText(
                            text: TextSpan(
                              text: "Don't have an account? ",
                              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                              children: [
                                TextSpan(
                                  text: 'Sign up',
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

  void _showForgotPassword(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final emailController = TextEditingController(text: _emailController.text);
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: cs.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(WanderlyRadius.xl)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            WanderlySpacing.xxl,
            WanderlySpacing.md,
            WanderlySpacing.xxl,
            MediaQuery.of(context).viewInsets.bottom + WanderlySpacing.xxl,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Reset Password',
                  style: tt.titleLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
                ),
                const SizedBox(height: WanderlySpacing.xs),
                Text(
                  'Enter your email address and we will send you instructions to reset your password.',
                  style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: WanderlySpacing.xl),
                WanderlyInput(
                  label: 'Email Address',
                  controller: emailController,
                  prefixIcon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Email is required';
                    return null;
                  },
                ),
                const SizedBox(height: WanderlySpacing.xl),
                Consumer(
                  builder: (context, ref, child) {
                    return WanderlyButton(
                      label: 'Send Instructions',
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) return;
                        try {
                          await ref
                              .read(authRepositoryProvider)
                              .sendPasswordResetEmail(emailController.text.trim());
                          if (context.mounted) {
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                behavior: SnackBarBehavior.floating,
                                backgroundColor: Color(0xFF00C853),
                                content: Text('Instructions sent successfully.'),
                              ),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                behavior: SnackBarBehavior.floating,
                                backgroundColor: Colors.red[800],
                                content: Text(e.toString()),
                              ),
                            );
                          }
                        }
                      },
                    );
                  },
                ),
                const SizedBox(height: WanderlySpacing.md),
              ],
            ),
          ),
        );
      },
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
