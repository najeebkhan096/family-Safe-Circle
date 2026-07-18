import 'package:familysafecircle/core/di/injection.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/profile_setup_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CreateProfilePage extends StatelessWidget {
  const CreateProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProfileSetupBloc>(),
      child: const _CreateProfileView(),
    );
  }
}

class _CreateProfileView extends StatefulWidget {
  const _CreateProfileView();

  @override
  State<_CreateProfileView> createState() => _CreateProfileViewState();
}

class _CreateProfileViewState extends State<_CreateProfileView> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _circleController = TextEditingController(text: 'Our Family');
  final _inviteController = TextEditingController();
  UserRole _role = UserRole.parent;
  var _joinMode = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _circleController.dispose();
    _inviteController.dispose();
    super.dispose();
  }

  void _submit() {
    context.read<ProfileSetupBloc>().add(
          ProfileSetupSubmitted(
            name: _nameController.text.trim(),
            role: _role,
            phoneNumber: _phoneController.text.trim().isEmpty
                ? null
                : _phoneController.text.trim(),
            circleName: _joinMode ? null : _circleController.text.trim(),
            inviteCode: _joinMode ? _inviteController.text.trim() : null,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    return BlocConsumer<ProfileSetupBloc, ProfileSetupState>(
      listener: (context, state) {
        if (state is ProfileSetupSuccess) {
          // Update auth session; go_router redirect sends us to /home.
          context.read<AuthBloc>().add(AuthProfileRefreshed(state.user));
        } else if (state is ProfileSetupFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      builder: (context, state) {
        final loading = state is ProfileSetupLoading;
        return Scaffold(
          appBar: AppBar(title: const Text('Your profile')),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(Sp.s20),
              children: [
                Text('Tell us about you', style: text.headlineMedium),
                const SizedBox(height: Sp.s8),
                Text(
                  'This helps your circle know who you are.',
                  style: text.bodyLarge!.copyWith(color: t.textSecondary),
                ),
                const SizedBox(height: Sp.s32),
                TextField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    hintText: 'Full name',
                    prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
                  ),
                ),
                const SizedBox(height: Sp.s16),
                TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    hintText: 'Phone (optional)',
                    prefixIcon: Icon(Icons.phone_rounded, size: 20),
                  ),
                ),
                const SizedBox(height: Sp.s24),
                Text(
                  'YOUR ROLE',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.4,
                    color: t.textSecondary,
                  ),
                ),
                const SizedBox(height: Sp.s12),
                Wrap(
                  spacing: Sp.s8,
                  runSpacing: Sp.s8,
                  children: [
                    for (final role in UserRole.values)
                      ChoiceChip(
                        label: Text(_roleLabel(role)),
                        selected: _role == role,
                        onSelected:
                            loading ? null : (_) => setState(() => _role = role),
                        selectedColor: t.primaryContainer,
                        labelStyle: TextStyle(
                          color: _role == role
                              ? t.onPrimaryContainer
                              : t.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: Sp.s32),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Create circle')),
                    ButtonSegment(value: true, label: Text('Join with code')),
                  ],
                  selected: {_joinMode},
                  onSelectionChanged: loading
                      ? null
                      : (s) => setState(() => _joinMode = s.first),
                ),
                const SizedBox(height: Sp.s16),
                if (_joinMode)
                  TextField(
                    controller: _inviteController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      hintText: 'Invite code',
                      prefixIcon: Icon(Icons.vpn_key_rounded, size: 20),
                    ),
                  )
                else
                  TextField(
                    controller: _circleController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      hintText: 'Circle name',
                      prefixIcon: Icon(Icons.groups_rounded, size: 20),
                    ),
                  ),
                const SizedBox(height: Sp.s32),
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
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      )
                    : PrimaryButton(
                        label: _joinMode ? 'Join circle' : 'Create circle',
                        onPressed: _submit,
                      ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _roleLabel(UserRole role) => switch (role) {
        UserRole.parent => 'Parent',
        UserRole.child => 'Child',
        UserRole.guardian => 'Guardian',
        UserRole.family => 'Family',
      };
}
