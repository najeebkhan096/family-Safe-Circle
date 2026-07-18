import 'package:familysafecircle/core/di/injection.dart';
import 'package:familysafecircle/core/router/routes.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OtpPage extends StatefulWidget {
  const OtpPage({super.key});

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  final _phoneController = TextEditingController(text: '+971');
  final _otpController = TextEditingController();
  var _loading = false;
  var _codeSent = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final phone = _phoneController.text.trim();
    final otp = _otpController.text.trim();
    if (phone.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid phone number')),
      );
      return;
    }
    if (otp.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter the verification code')),
      );
      return;
    }
    setState(() => _loading = true);
    final result = await sl<AuthRepository>().verifyPhoneOtp(
      phoneNumber: phone,
      otp: otp,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    result.fold(
      (f) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(f.message ?? 'Verification failed')),
      ),
      (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Phone verified')),
        );
        context.go(AppRoutes.createProfile);
      },
    );
  }

  void _sendCode() {
    if (_phoneController.text.trim().length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid phone number')),
      );
      return;
    }
    setState(() => _codeSent = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Verification code sent (stub)')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Verify phone')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Sp.s20),
          children: [
            Text('Verify your number', style: text.headlineMedium),
            const SizedBox(height: Sp.s8),
            Text(
              'We use your phone for secure sign-in and SOS alerts.',
              style: text.bodyLarge!.copyWith(color: t.textSecondary),
            ),
            const SizedBox(height: Sp.s32),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                hintText: 'Phone number',
                prefixIcon: Icon(Icons.phone_rounded, size: 20),
              ),
            ),
            const SizedBox(height: Sp.s16),
            if (_codeSent) ...[
              TextField(
                controller: _otpController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: const InputDecoration(
                  hintText: '6-digit code',
                  prefixIcon: Icon(Icons.pin_rounded, size: 20),
                  counterText: '',
                ),
              ),
              const SizedBox(height: Sp.s24),
              _loading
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
                  : PrimaryButton(label: 'Verify', onPressed: _verify),
            ] else ...[
              PrimaryButton(label: 'Send code', onPressed: _sendCode),
            ],
            const SizedBox(height: Sp.s16),
            Center(
              child: TextButton(
                onPressed: () => context.go(AppRoutes.createProfile),
                child: Text(
                  'Skip for now',
                  style: TextStyle(color: t.textSecondary, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
