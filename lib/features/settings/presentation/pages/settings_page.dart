import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:familysafecircle/core/constants/firestore_paths.dart';
import 'package:familysafecircle/core/di/injection.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/router/routes.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/utils/formatters.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:familysafecircle/features/family/domain/repositories/family_repository.dart';
import 'package:familysafecircle/features/family/presentation/bloc/family_bloc.dart';
import 'package:familysafecircle/features/notifications/data/notification_service.dart';
import 'package:familysafecircle/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  var _notifications = true;
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final prefs = sl<SharedPreferences>();
    _notifications = prefs.getBool('notifications_enabled') ?? true;
    final auth = context.read<AuthBloc>().state;
    if (auth is AuthAuthenticated && auth.user.activeCircleId != null) {
      context.read<FamilyBloc>().add(FamilyWatchStarted(auth.user.activeCircleId!));
    }
  }

  Future<void> _setShareLocation(bool enabled, UserProfile user) async {
    final circleId = user.activeCircleId;
    if (circleId == null) return;
    await sl<FamilyRepository>().updateSharingMode(
      circleId: circleId,
      userId: user.id,
      mode: enabled ? SharingMode.live : SharingMode.paused,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          enabled ? 'Location sharing is on' : 'Location sharing paused',
        ),
      ),
    );
  }

  Future<void> _setNotifications(bool enabled, UserProfile user) async {
    setState(() => _notifications = enabled);
    await sl<SharedPreferences>().setBool('notifications_enabled', enabled);
    await FirebaseFirestore.instance.doc(FirestorePaths.user(user.id)).set(
      {'notificationsEnabled': enabled},
      SetOptions(merge: true),
    );
    if (enabled) {
      await sl<NotificationService>().startForUser(user.id);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          enabled ? 'Notifications enabled' : 'Notifications disabled',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = context.watch<AuthBloc>().state;
    final user = auth is AuthAuthenticated ? auth.user : null;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(Sp.s20, Sp.s16, Sp.s20, 120),
        children: [
          Text('Settings', style: text.headlineMedium),
          const SizedBox(height: Sp.s20),
          HaloCard(
            onTap: () => context.push(AppRoutes.profile),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: t.primary,
                  child: Text(
                    user == null ? '?' : initialsFromName(user.name),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                    ),
                  ),
                ),
                const SizedBox(width: Sp.s16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user?.name ?? 'Guest', style: text.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        user?.email ?? '',
                        style: text.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: t.textTertiary),
              ],
            ),
          ),
          const SizedBox(height: Sp.s24),
          const SectionHeader('Circle'),
          const SizedBox(height: Sp.s12),
          HaloCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _Row(
                  icon: Icons.group_rounded,
                  colorKey: 'primary',
                  label: 'Manage members',
                  onTap: () => context.push(AppRoutes.members),
                ),
                Divider(color: t.border, indent: Sp.s20, endIndent: Sp.s20),
                _Row(
                  icon: Icons.person_add_alt_1_rounded,
                  colorKey: 'teal',
                  label: 'Invite members',
                  onTap: () => context.push(AppRoutes.invite),
                ),
              ],
            ),
          ),
          const SizedBox(height: Sp.s24),
          const SectionHeader('Social'),
          const SizedBox(height: Sp.s12),
          HaloCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _Row(
                  icon: Icons.workspaces_rounded,
                  colorKey: 'primary',
                  label: 'My Circles',
                  onTap: () => context.push(AppRoutes.circles),
                ),
                Divider(color: t.border, indent: Sp.s20, endIndent: Sp.s20),
                _Row(
                  icon: Icons.add_circle_outline_rounded,
                  colorKey: 'teal',
                  label: 'Create circle',
                  onTap: () => context.push(AppRoutes.createCircle),
                ),
                Divider(color: t.border, indent: Sp.s20, endIndent: Sp.s20),
                _Row(
                  icon: Icons.vpn_key_rounded,
                  colorKey: 'warning',
                  label: 'Join with code',
                  onTap: () => context.push(AppRoutes.joinCircle),
                ),
                Divider(color: t.border, indent: Sp.s20, endIndent: Sp.s20),
                _Row(
                  icon: Icons.people_rounded,
                  colorKey: 'violet',
                  label: 'Friends',
                  onTap: () => context.push(AppRoutes.friends),
                ),
              ],
            ),
          ),
          const SizedBox(height: Sp.s24),
          const SectionHeader('Privacy'),
          const SizedBox(height: Sp.s12),
          HaloCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                BlocBuilder<FamilyBloc, FamilyState>(
                  builder: (context, familyState) {
                    FamilyMember? me;
                    if (user != null && familyState is FamilyLoaded) {
                      for (final m in familyState.members) {
                        if (m.id == user.id) {
                          me = m;
                          break;
                        }
                      }
                    }
                    final sharing = me == null ||
                        (me.sharingMode != SharingMode.paused &&
                            me.sharingMode != SharingMode.invisible);
                    return _Row(
                      icon: Icons.location_on_rounded,
                      colorKey: 'success',
                      label: 'Share my location',
                      trailing: Switch(
                        value: user == null ? false : sharing,
                        onChanged: user == null
                            ? null
                            : (v) => _setShareLocation(v, user),
                      ),
                    );
                  },
                ),
                Divider(color: t.border, indent: Sp.s20, endIndent: Sp.s20),
                _Row(
                  icon: Icons.notifications_rounded,
                  colorKey: 'warning',
                  label: 'Notifications',
                  trailing: Switch(
                    value: _notifications,
                    onChanged: user == null
                        ? null
                        : (v) => _setNotifications(v, user),
                  ),
                ),
                Divider(color: t.border, indent: Sp.s20, endIndent: Sp.s20),
                _Row(
                  icon: Icons.shield_rounded,
                  colorKey: 'violet',
                  label: 'Privacy controls',
                  onTap: () => context.push(AppRoutes.privacy),
                ),
              ],
            ),
          ),
          const SizedBox(height: Sp.s24),
          const SectionHeader('Preferences'),
          const SizedBox(height: Sp.s12),
          HaloCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                BlocBuilder<SettingsCubit, ThemeMode>(
                  builder: (context, mode) {
                    final darkEnabled =
                        mode == ThemeMode.dark || (mode == ThemeMode.system && isDark);
                    return _Row(
                      icon: darkEnabled ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                      colorKey: 'primary',
                      label: 'Dark theme',
                      trailing: Switch(
                        value: darkEnabled,
                        onChanged: (v) => context.read<SettingsCubit>().setDarkMode(v),
                      ),
                    );
                  },
                ),
                Divider(color: t.border, indent: Sp.s20, endIndent: Sp.s20),
                _Row(
                  icon: Icons.history_rounded,
                  colorKey: 'teal',
                  label: 'Activity log',
                  onTap: () => context.push(AppRoutes.notifications),
                ),
                Divider(color: t.border, indent: Sp.s20, endIndent: Sp.s20),
                _Row(
                  icon: Icons.workspace_premium_rounded,
                  colorKey: 'warning',
                  label: 'Subscription',
                  onTap: () => context.push(AppRoutes.subscription),
                ),
              ],
            ),
          ),
          const SizedBox(height: Sp.s24),
          HaloCard(
            padding: EdgeInsets.zero,
            child: _Row(
              icon: Icons.logout_rounded,
              colorKey: 'error',
              label: 'Sign out',
              labelColor: t.error,
              onTap: () => showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Sign out?'),
                  content: const Text("You'll stop sharing your location with your circle."),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text('Cancel', style: TextStyle(color: t.textSecondary)),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        context.read<AuthBloc>().add(const AuthSignOutRequested());
                        context.go(AppRoutes.welcome);
                      },
                      child: Text(
                        'Sign out',
                        style: TextStyle(color: t.error, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: Sp.s24),
          Center(child: Text('FamilySafeCircle · Halo v1.0', style: text.bodySmall)),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.colorKey,
    required this.label,
    this.trailing,
    this.onTap,
    this.labelColor,
  });
  final IconData icon;
  final String colorKey;
  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Sp.s16, vertical: Sp.s12),
        child: Row(
          children: [
            IconTile(icon: icon, colorKey: colorKey, size: 36),
            const SizedBox(width: Sp.s12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w500,
                  color: labelColor ?? t.textPrimary,
                ),
              ),
            ),
            trailing ?? Icon(Icons.chevron_right_rounded, color: t.textTertiary),
          ],
        ),
      ),
    );
  }
}
