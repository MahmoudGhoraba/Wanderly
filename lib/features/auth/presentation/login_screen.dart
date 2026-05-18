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
            SnackBar(content: Text(_errorMessage(error))),
          );
        },
      );
    });

    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: WanderlySpacing.xxxl),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: WanderlySpacing.xxxl),

                // Logo mark
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [cs.primary, cs.primaryContainer],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: WanderlyRadius.medium,
                  ),
                  child: Icon(Icons.explore_rounded,
                      color: cs.onPrimary, size: 28),
                ),

                const SizedBox(height: WanderlySpacing.xxxl),

                Text(
                  'Welcome back',
                  style: tt.headlineMedium?.copyWith(
                    color: cs.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: WanderlySpacing.xs),
                Text(
                  'Sign in to continue your journey',
                  style: tt.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
                ),

                const SizedBox(height: WanderlySpacing.huge),

                WanderlyInput(
                  label: 'Email',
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

                const SizedBox(height: WanderlySpacing.lg),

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

                const SizedBox(height: WanderlySpacing.sm),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => _showForgotPassword(context),
                    child: Text(
                      'Forgot password?',
                      style: tt.labelLarge?.copyWith(color: cs.primary),
                    ),
                  ),
                ),

                const SizedBox(height: WanderlySpacing.xxl),

                WanderlyButton(
                  label: 'Sign In',
                  isLoading: isLoading,
                  onPressed: _signIn,
                ),

                const SizedBox(height: WanderlySpacing.xxl),

                Row(
                  children: [
                    Expanded(child: Divider(color: cs.outlineVariant.withAlpha(38))),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: WanderlySpacing.md),
                      child: Text(
                        'or',
                        style:
                            tt.labelMedium?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ),
                    Expanded(child: Divider(color: cs.outlineVariant.withAlpha(38))),
                  ],
                ),

                const SizedBox(height: WanderlySpacing.xxl),

                WanderlyButton(
                  label: 'Continue with Google',
                  variant: WanderlyButtonVariant.secondary,
                  isLoading: isLoading,
                  leadingIcon: _GoogleLogo(),
                  onPressed: _signInWithGoogle,
                ),

                const SizedBox(height: WanderlySpacing.huge),

                Center(
                  child: TextButton(
                    onPressed: () => context.go('/signup'),
                    child: RichText(
                      text: TextSpan(
                        text: "Don't have an account? ",
                        style: tt.bodyMedium
                            ?.copyWith(color: cs.onSurfaceVariant),
                        children: [
                          TextSpan(
                            text: 'Sign up',
                            style: tt.bodyMedium?.copyWith(
                              color: cs.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: WanderlySpacing.xxl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showForgotPassword(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final resetEmailController = TextEditingController(
      text: _emailController.text,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          WanderlySpacing.xxxl,
          0,
          WanderlySpacing.xxxl,
          WanderlySpacing.xxxl +
              MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: WanderlySpacing.sm),
            Text('Reset password', style: tt.headlineSmall),
            const SizedBox(height: WanderlySpacing.sm),
            Text(
              "Enter your email and we'll send a reset link.",
              style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: WanderlySpacing.xxl),
            WanderlyInput(
              label: 'Email',
              controller: resetEmailController,
              prefixIcon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: WanderlySpacing.xxl),
            WanderlyButton(
              label: 'Send Reset Link',
              onPressed: () async {
                Navigator.of(ctx).pop();
                final messenger = ScaffoldMessenger.of(context);
                try {
                  await ref
                      .read(authRepositoryProvider)
                      .sendPasswordResetEmail(resetEmailController.text);
                  messenger.showSnackBar(
                    const SnackBar(
                        content: Text('Reset link sent — check your email.')),
                  );
                } on FirebaseAuthException catch (e) {
                  messenger.showSnackBar(
                    SnackBar(content: Text(_errorMessage(e))),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _GoogleLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 20,
      height: 20,
      child: Stack(
        children: [
          // Simplified Google "G" using colored text
          Center(
            child: Text(
              'G',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF4285F4),
                height: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
