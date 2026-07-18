import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(AuthPasswordResetRequested(_emailController.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthPasswordResetSent) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Password reset email sent — check your inbox')),
          );
          context.pop();
        } else if (state is AuthFailureState) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        final loading = state is AuthLoading;
        return Scaffold(
          appBar: AppBar(title: const Text('Reset password')),
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(Sp.s20),
                children: [
                  Text('Forgot your password?', style: text.headlineMedium),
                  const SizedBox(height: Sp.s8),
                  Text(
                    "Enter the email on your account and we'll send a reset link.",
                    style: text.bodyLarge!.copyWith(color: t.textSecondary),
                  ),
                  const SizedBox(height: Sp.s32),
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
                      if (!email.contains('@')) return 'Enter a valid email';
                      return null;
                    },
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
                      : PrimaryButton(label: 'Send reset link', onPressed: _submit),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
