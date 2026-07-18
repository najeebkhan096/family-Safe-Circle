import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/utils/formatters.dart';
import 'package:familysafecircle/core/widgets/async_state_views.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:familysafecircle/features/friends/presentation/bloc/friend_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class FriendsPage extends StatefulWidget {
  const FriendsPage({super.key});

  @override
  State<FriendsPage> createState() => _FriendsPageState();
}

class _FriendsPageState extends State<FriendsPage> {
  String? _watchingUserId;

  void _ensureWatch(AuthState auth) {
    if (auth is! AuthAuthenticated) return;
    if (_watchingUserId == auth.user.id) return;
    _watchingUserId = auth.user.id;
    context.read<FriendBloc>().add(FriendWatchStarted(auth.user.id));
  }

  Future<void> _addFriend(UserProfile user) async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add friend'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            hintText: 'Friend email',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Send'),
          ),
        ],
      ),
    );
    if (value == null || value.isEmpty || !mounted) return;
    context.read<FriendBloc>().add(
          FriendRequestSendRequested(
            fromUserId: user.id,
            fromName: user.name,
            toEmailOrId: value,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final t = context.halo;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Friends'),
        actions: [
          IconButton(
            onPressed: () {
              final auth = context.read<AuthBloc>().state;
              if (auth is AuthAuthenticated) _addFriend(auth.user);
            },
            icon: const Icon(Icons.person_add_alt_1_rounded),
          ),
        ],
      ),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, auth) => _ensureWatch(auth),
        builder: (context, auth) {
          _ensureWatch(auth);
          if (auth is! AuthAuthenticated) {
            return const EmptyView(
              title: 'Sign in required',
              subtitle: 'Sign in to manage friends.',
              icon: Icons.lock_outline_rounded,
            );
          }

          return BlocConsumer<FriendBloc, FriendState>(
            listener: (context, state) {
              if (state is FriendError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.message)),
                );
              }
            },
            builder: (context, state) {
              if (state is FriendLoading || state is FriendInitial) {
                return const LoadingView(message: 'Loading friends…');
              }
              if (state is FriendError) {
                return ErrorView(
                  message: state.message,
                  onRetry: () {
                    _watchingUserId = null;
                    _ensureWatch(auth);
                  },
                );
              }

              final friends = state.friends;
              final incoming = state.incoming;

              if (state is FriendEmpty) {
                return EmptyView(
                  title: 'No friends yet',
                  subtitle: 'Add friends by email to invite them into circles.',
                  actionLabel: 'Add friend',
                  onAction: () => _addFriend(auth.user),
                  icon: Icons.people_outline_rounded,
                );
              }

              return ListView(
                padding: const EdgeInsets.all(Sp.s20),
                children: [
                  if (incoming.isNotEmpty) ...[
                    const SectionHeader('Requests'),
                    const SizedBox(height: Sp.s12),
                    for (final r in incoming) ...[
                      HaloCard(
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: t.primary,
                              child: Text(
                                initialsFromName(r.fromName ?? '?'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: Sp.s12),
                            Expanded(
                              child: Text(
                                r.fromName ?? 'Someone',
                                style: text.titleSmall,
                              ),
                            ),
                            TextButton(
                              onPressed: () => context.read<FriendBloc>().add(
                                    FriendRequestRejectRequested(r.id),
                                  ),
                              child: const Text('Decline'),
                            ),
                            TextButton(
                              onPressed: () => context.read<FriendBloc>().add(
                                    FriendRequestAcceptRequested(r),
                                  ),
                              child: Text(
                                'Accept',
                                style: TextStyle(
                                  color: t.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: Sp.s12),
                    ],
                    const SizedBox(height: Sp.s12),
                  ],
                  const SectionHeader('Friends'),
                  const SizedBox(height: Sp.s12),
                  if (friends.isEmpty)
                    Text('No friends yet', style: text.bodyMedium)
                  else
                    for (final f in friends) ...[
                      HaloCard(
                        onTap: () => context.push('/chat/${f.friendId}'),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: t.violet,
                              child: Text(
                                initialsFromName(f.friendName),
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
                            IconButton(
                              tooltip: 'Remove',
                              onPressed: () => context.read<FriendBloc>().add(
                                    FriendRemoveRequested(
                                      userId: auth.user.id,
                                      friendId: f.friendId,
                                    ),
                                  ),
                              icon: Icon(Icons.person_remove_rounded, color: t.error),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: Sp.s12),
                    ],
                ],
              );
            },
          );
        },
      ),
    );
  }
}
