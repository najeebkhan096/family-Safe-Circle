import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/router/routes.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/utils/formatters.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:familysafecircle/features/settings/presentation/bloc/profile_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  UserRole _role = UserRole.parent;
  var _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final auth = context.read<AuthBloc>().state;
    if (auth is AuthAuthenticated) {
      _nameController.text = auth.user.name;
      _phoneController.text = auth.user.phoneNumber ?? '';
      _role = auth.user.role;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _save() {
    context.read<ProfileBloc>().add(
          ProfileUpdateRequested(
            name: _nameController.text.trim(),
            role: _role,
            phoneNumber: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    final auth = context.watch<AuthBloc>().state;
    final user = auth is AuthAuthenticated ? auth.user : null;
    final joined = user?.createdAt == null
        ? null
        : DateFormat('MMMM yyyy').format(user!.createdAt!);

    return BlocConsumer<ProfileBloc, ProfileState>(
      listener: (context, state) {
        if (state is ProfileUpdated) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated')),
          );
          context.pop();
        } else if (state is ProfileFailure) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        final loading = state is ProfileLoading;
        return Scaffold(
          appBar: AppBar(title: const Text('Profile')),
          body: ListView(
            padding: const EdgeInsets.all(Sp.s20),
            children: [
              Center(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CircleAvatar(
                      radius: 48,
                      backgroundColor: t.primary,
                      child: Text(
                        user == null ? '?' : initialsFromName(user.name),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 28,
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          gradient: t.aurora,
                          shape: BoxShape.circle,
                          border: Border.all(color: t.bg, width: 2),
                        ),
                        child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 14),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Sp.s12),
              Center(
                child: Text(user?.name ?? 'Profile', style: text.headlineMedium),
              ),
              if (joined != null)
                Center(
                  child: Text('Joined $joined', style: text.bodySmall),
                ),
              const SizedBox(height: Sp.s32),
              const SectionHeader('Contact info'),
              const SizedBox(height: Sp.s12),
              HaloCard(
                child: Column(
                  children: [
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
                      ),
                    ),
                    const SizedBox(height: Sp.s16),
                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: 'Phone',
                        prefixIcon: const Icon(Icons.phone_rounded, size: 20),
                        suffix: TextButton(
                          onPressed: () => context.push(AppRoutes.otp),
                          child: const Text('Verify'),
                        ),
                      ),
                    ),
                    const SizedBox(height: Sp.s16),
                    TextField(
                      enabled: false,
                      controller: TextEditingController(text: user?.email ?? ''),
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.alternate_email_rounded, size: 20),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Sp.s24),
              const SectionHeader('Role'),
              const SizedBox(height: Sp.s12),
              Wrap(
                spacing: Sp.s8,
                runSpacing: Sp.s8,
                children: [
                  for (final role in UserRole.values)
                    ChoiceChip(
                      label: Text(_roleLabel(role)),
                      selected: _role == role,
                      onSelected: loading ? null : (_) => setState(() => _role = role),
                      selectedColor: t.primaryContainer,
                    ),
                ],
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
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                        ),
                      ),
                    )
                  : PrimaryButton(label: 'Save changes', onPressed: _save),
              const SizedBox(height: Sp.s24),
              HaloCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  leading: Icon(Icons.delete_outline_rounded, color: t.error),
                  title: Text(
                    'Delete account',
                    style: TextStyle(color: t.error, fontWeight: FontWeight.w600),
                  ),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Delete account?'),
                      content: const Text(
                        'This permanently deletes your account and profile. This cannot be undone.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: Text('Cancel', style: TextStyle(color: t.textSecondary)),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            context.read<AuthBloc>().add(const AuthDeleteAccountRequested());
                            context.go(AppRoutes.welcome);
                          },
                          child: Text(
                            'Delete',
                            style: TextStyle(color: t.error, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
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
