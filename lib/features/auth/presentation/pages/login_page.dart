import 'package:familysafecircle/core/router/routes.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.register = false});
  final bool register;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  var _obscure = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (widget.register) {
      context.read<AuthBloc>().add(
            AuthRegisterRequested(
              name: _nameController.text.trim(),
              email: email,
              password: password,
            ),
          );
    } else {
      context.read<AuthBloc>().add(AuthSignInRequested(email: email, password: password));
    }
  }

  void _onAuthState(BuildContext context, AuthState state) {
    // Navigation is handled by go_router redirect once auth settles.
    // Only surface failures here.
    if (state is AuthFailureState) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    return BlocConsumer<AuthBloc, AuthState>(
      listener: _onAuthState,
      builder: (context, state) {
        final loading = state is AuthLoading;
        return Scaffold(
          appBar: AppBar(),
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: Sp.s20),
                children: [
                  const SizedBox(height: Sp.s16),
                  Text(
                    widget.register ? 'Create your account' : 'Welcome back',
                    style: text.headlineMedium,
                  ),
                  const SizedBox(height: Sp.s8),
                  Text(
                    widget.register
                        ? 'A minute of setup, a lifetime of peace of mind.'
                        : 'Your circle missed you.',
                    style: text.bodyLarge!.copyWith(color: t.textSecondary),
                  ),
                  const SizedBox(height: Sp.s32),
                  if (widget.register) ...[
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        hintText: 'Full name',
                        prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
                      ),
                      validator: (v) {
                        if ((v ?? '').trim().length < 2) return 'Enter your full name';
                        return null;
                      },
                    ),
                    const SizedBox(height: Sp.s16),
                  ],
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    decoration: const InputDecoration(
                      hintText: 'Email',
                      prefixIcon: Icon(Icons.alternate_email_rounded, size: 20),
                    ),
                    validator: (v) {
                      final email = (v ?? '').trim();
                      if (email.isEmpty) return 'Enter your email';
                      if (!email.contains('@') || !email.contains('.')) return 'Enter a valid email';
                      return null;
                    },
                  ),
                  const SizedBox(height: Sp.s16),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      hintText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                          size: 20,
                          color: t.textTertiary,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: (v) {
                      if ((v ?? '').length < 6) return 'Password must be at least 6 characters';
                      return null;
                    },
                  ),
                  if (!widget.register)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        onPressed: () => context.push(AppRoutes.forgotPassword),
                        child: Text(
                          'Forgot password?',
                          style: TextStyle(
                            color: t.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: Sp.s24),
                  loading
                      ? Container(
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: t.aurora,
                            borderRadius: BorderRadius.circular(Rd.md),
                          ),
                          child: const Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                            ),
                          ),
                        )
                      : PrimaryButton(
                          label: widget.register ? 'Continue' : 'Sign in',
                          onPressed: _submit,
                        ),
                  const SizedBox(height: Sp.s24),
                  Row(
                    children: [
                      Expanded(child: Divider(color: t.border)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: Sp.s12),
                        child: Text('or', style: text.bodySmall),
                      ),
                      Expanded(child: Divider(color: t.border)),
                    ],
                  ),
                  const SizedBox(height: Sp.s24),
                  Row(
                    children: [
                      Expanded(
                        child: _SocialButton(
                          label: 'Google',
                          icon: Icons.g_mobiledata_rounded,
                          onTap: loading
                              ? null
                              : () => context.read<AuthBloc>().add(const AuthGoogleSignInRequested()),
                        ),
                      ),
                      const SizedBox(width: Sp.s12),
                      Expanded(
                        child: _SocialButton(
                          label: 'Apple',
                          icon: Icons.apple_rounded,
                          onTap: loading
                              ? null
                              : () => context.read<AuthBloc>().add(const AuthAppleSignInRequested()),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.label, required this.icon, this.onTap});
  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    return AnimatedScaleButton(
      onTap: onTap,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: t.card,
          border: Border.all(color: t.border, width: 1.5),
          borderRadius: BorderRadius.circular(Rd.md),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: t.textPrimary),
            const SizedBox(width: Sp.s8),
            Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: t.textPrimary)),
          ],
        ),
      ),
    );
  }
}
