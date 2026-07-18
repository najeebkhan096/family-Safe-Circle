import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/widgets/async_state_views.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:familysafecircle/features/family/presentation/bloc/family_bloc.dart';
import 'package:familysafecircle/features/friends/presentation/bloc/friend_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ChatListPage extends StatefulWidget {
  const ChatListPage({super.key});

  @override
  State<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends State<ChatListPage> {
  String? _watchingCircleId;

  void _ensureFamilyWatch(AuthState auth) {
    if (auth is! AuthAuthenticated) return;
    final circleId = auth.user.activeCircleId;
    if (circleId == null || circleId.isEmpty) return;
    if (_watchingCircleId == circleId) return;
    _watchingCircleId = circleId;
    context.read<FamilyBloc>().add(FamilyWatchStarted(circleId));
    context.read<FriendBloc>().add(FriendWatchStarted(auth.user.id));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;

    return SafeArea(
      bottom: false,
      child: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, auth) => _ensureFamilyWatch(auth),
        builder: (context, auth) {
          _ensureFamilyWatch(auth);

          if (auth is! AuthAuthenticated) {
            return const EmptyView(
              title: 'Sign in to chat',
              subtitle: 'Your family conversations will appear here.',
              icon: Icons.chat_bubble_outline_rounded,
            );
          }

          if (auth.user.activeCircleId == null) {
            return EmptyView(
              title: 'No circle yet',
              subtitle: 'Create or join a circle to start chatting.',
              icon: Icons.groups_rounded,
              actionLabel: 'Set up profile',
              onAction: () => context.go('/create-profile'),
            );
          }

          return BlocBuilder<FamilyBloc, FamilyState>(
            builder: (context, state) {
              if (state is FamilyError) {
                return ErrorView(
                  message: state.message,
                  onRetry: () {
                    _watchingCircleId = null;
                    _ensureFamilyWatch(auth);
                  },
                );
              }

              // Don't block the whole tab on FamilyInitial/Loading — show the
              // group chat entry immediately and fill DMs when members arrive.
              final members =
                  state is FamilyLoaded ? state.members : const <FamilyMember>[];
              final circle = state is FamilyLoaded ? state.circle : null;
              final circleName = circle?.name ?? 'Circle';
              final isFamily = circle?.type == CircleType.family || circle == null;
              final groupChatId = isFamily ? 'family' : 'circle';
              final others =
                  members.where((m) => m.id != auth.user.id).toList();

              return ListView(
                padding: const EdgeInsets.fromLTRB(Sp.s20, Sp.s16, Sp.s20, 120),
                children: [
                  Text('Chat', style: text.headlineMedium),
                  if (state is FamilyLoading || state is FamilyInitial) ...[
                    const SizedBox(height: Sp.s12),
                    const LinearProgressIndicator(minHeight: 2),
                  ],
                  const SizedBox(height: Sp.s20),
                  const SectionHeader('Circle'),
                  const SizedBox(height: Sp.s12),
                  HaloCard(
                    onTap: () => context.push('/chat/$groupChatId'),
                    child: Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            gradient: t.aurora,
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Text('🏠', style: TextStyle(fontSize: 20)),
                          ),
                        ),
                        const SizedBox(width: Sp.s12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(circleName, style: text.titleMedium),
                              const SizedBox(height: 2),
                              Text(
                                isFamily ? 'Family group chat' : 'Circle group chat',
                                style: text.bodySmall,
                                maxLines: 1,
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded, color: t.textTertiary),
                      ],
                    ),
                  ),
                  const SizedBox(height: Sp.s12),
                  if (others.isEmpty && state is FamilyLoaded)
                    Padding(
                      padding: const EdgeInsets.only(top: Sp.s8),
                      child: Text(
                        'Invite members to start direct messages.',
                        style: text.bodySmall?.copyWith(color: t.textSecondary),
                      ),
                    ),
                  if (others.isNotEmpty) ...[
                    const SectionHeader('Members'),
                    const SizedBox(height: Sp.s12),
                  ],
                  for (final m in others) ...[
                    HaloCard(
                      onTap: () => context.push(
                        '/chat/dm-${m.id}?memberId=${m.id}',
                      ),
                      child: Row(
                        children: [
                          HaloRingAvatar(member: m, size: 44),
                          const SizedBox(width: Sp.s12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(m.name, style: text.titleMedium),
                                const SizedBox(height: 2),
                                Text(
                                  m.statusLine,
                                  style: text.bodySmall,
                                  maxLines: 1,
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: t.textTertiary,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Sp.s12),
                  ],
                  BlocBuilder<FriendBloc, FriendState>(
                    builder: (context, friendState) {
                      final friends = friendState.friends;
                      if (friends.isEmpty) return const SizedBox.shrink();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: Sp.s12),
                          const SectionHeader('Friends'),
                          const SizedBox(height: Sp.s12),
                          for (final f in friends) ...[
                            HaloCard(
                              onTap: () => context.push(
                                '/chat/dm-${f.friendId}?memberId=${f.friendId}',
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: t.violet,
                                    child: Text(
                                      f.friendName.isNotEmpty
                                          ? f.friendName[0].toUpperCase()
                                          : '?',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: Sp.s12),
                                  Expanded(
                                    child: Text(f.friendName, style: text.titleMedium),
                                  ),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    color: t.textTertiary,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: Sp.s12),
                          ],
                        ],
                      );
                    },
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
