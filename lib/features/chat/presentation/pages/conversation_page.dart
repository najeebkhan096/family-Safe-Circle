import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/router/routes.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:familysafecircle/core/utils/formatters.dart';
import 'package:familysafecircle/core/widgets/async_state_views.dart';
import 'package:familysafecircle/core/widgets/halo_widgets.dart';
import 'package:familysafecircle/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:familysafecircle/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:familysafecircle/features/family/presentation/bloc/family_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ConversationPage extends StatefulWidget {
  const ConversationPage({super.key, required this.chatId, this.memberId});
  final String chatId;
  final String? memberId;

  @override
  State<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends State<ConversationPage> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  String? _watchingKey;

  void _ensureWatch(AuthState auth) {
    if (auth is! AuthAuthenticated) return;
    final circleId = auth.user.activeCircleId;
    if (circleId == null || circleId.isEmpty) return;

    final key = '$circleId:${widget.chatId}';
    if (_watchingKey == key) return;
    _watchingKey = key;

    context.read<ChatBloc>().add(
          ChatWatchStarted(circleId: circleId, chatId: widget.chatId),
        );
    context.read<FamilyBloc>().add(FamilyWatchStarted(circleId));
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send() {
    final value = _controller.text.trim();
    if (value.isEmpty) return;
    final auth = context.read<AuthBloc>().state;
    if (auth is! AuthAuthenticated || auth.user.activeCircleId == null) return;
    context.read<ChatBloc>().add(
          ChatSendRequested(
            circleId: auth.user.activeCircleId!,
            chatId: widget.chatId,
            senderId: auth.user.id,
            text: value,
          ),
        );
    _controller.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent + 80,
          duration: HaloMotion.base,
          curve: HaloMotion.easeOutQuint,
        );
      }
    });
  }

  FamilyMember? _member(FamilyState state) {
    if (widget.memberId == null || state is! FamilyLoaded) return null;
    for (final m in state.members) {
      if (m.id == widget.memberId) return m;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    final text = Theme.of(context).textTheme;

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, auth) => _ensureWatch(auth),
      builder: (context, auth) {
        _ensureWatch(auth);

        if (auth is! AuthAuthenticated || auth.user.activeCircleId == null) {
          return const Scaffold(
            body: EmptyView(
              title: 'Unavailable',
              subtitle: 'Sign in and join a circle to chat.',
              icon: Icons.lock_outline_rounded,
            ),
          );
        }

        final userId = auth.user.id;

        return BlocBuilder<FamilyBloc, FamilyState>(
          builder: (context, familyState) {
            final member = _member(familyState);
            final isGroup = widget.memberId == null;
            final title = member?.name ??
                (familyState is FamilyLoaded
                    ? familyState.circle?.name
                    : null) ??
                'Family';
            final subtitle = member?.statusLine ??
                '${familyState is FamilyLoaded ? familyState.members.length : 0} members';

            return Scaffold(
              appBar: AppBar(
                titleSpacing: 0,
                title: Row(
                  children: [
                    if (member != null)
                      HaloRingAvatar(member: member, size: 34)
                    else
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: t.aurora,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Text('🏠', style: TextStyle(fontSize: 15)),
                        ),
                      ),
                    const SizedBox(width: Sp.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: text.titleMedium),
                          Text(
                            subtitle,
                            style: text.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                actions: [
                  if (member != null)
                    IconButton(
                      tooltip: 'View on map',
                      onPressed: () => context.go(AppRoutes.homeMap),
                      icon: const Icon(Icons.location_on_rounded),
                    ),
                ],
              ),
              body: BlocBuilder<ChatBloc, ChatState>(
                builder: (context, chatState) {
                  if (chatState is ChatError) {
                    return ErrorView(
                      message: chatState.message,
                      onRetry: () {
                        _watchingKey = null;
                        _ensureWatch(auth);
                      },
                    );
                  }

                  final messages = chatState is ChatLoaded
                      ? chatState.messages
                      : const <ChatMessageEntity>[];

                  return Column(
                    children: [
                      Expanded(
                        child: messages.isEmpty
                            ? const EmptyView(
                                title: 'Start the conversation',
                                subtitle: 'Send a message to your circle.',
                                icon: Icons.chat_bubble_outline_rounded,
                              )
                            : ListView.builder(
                                controller: _scroll,
                                padding: const EdgeInsets.all(Sp.s16),
                                itemCount: messages.length,
                                itemBuilder: (context, i) {
                                  final m = messages[i];
                                  final mine = m.senderId == userId;
                                  FamilyMember? sender;
                                  if (familyState is FamilyLoaded) {
                                    for (final x in familyState.members) {
                                      if (x.id == m.senderId) {
                                        sender = x;
                                        break;
                                      }
                                    }
                                  }
                                  return Align(
                                    alignment: mine
                                        ? AlignmentDirectional.centerEnd
                                        : AlignmentDirectional.centerStart,
                                    child: Container(
                                      margin:
                                          const EdgeInsets.only(bottom: Sp.s8),
                                      constraints:
                                          const BoxConstraints(maxWidth: 280),
                                      padding: const EdgeInsets.fromLTRB(
                                        14,
                                        10,
                                        14,
                                        8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: mine
                                            ? t.primaryContainer
                                            : t.card,
                                        borderRadius:
                                            BorderRadiusDirectional.only(
                                          topStart:
                                              const Radius.circular(Rd.lg),
                                          topEnd: const Radius.circular(Rd.lg),
                                          bottomStart: Radius.circular(
                                            mine ? Rd.lg : 4,
                                          ),
                                          bottomEnd: Radius.circular(
                                            mine ? 4 : Rd.lg,
                                          ),
                                        ),
                                        boxShadow: mine ? null : t.e1,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          if (sender != null &&
                                              isGroup &&
                                              !mine)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                bottom: 2,
                                              ),
                                              child: Text(
                                                sender.name,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  color: sender.color,
                                                ),
                                              ),
                                            ),
                                          Text(
                                            m.text,
                                            style: TextStyle(
                                              fontSize: 15.5,
                                              height: 1.4,
                                              color: mine
                                                  ? t.onPrimaryContainer
                                                  : t.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                formatRelativeTime(m.sentAt),
                                                style: TextStyle(
                                                  fontSize: 10.5,
                                                  color: t.textTertiary,
                                                ),
                                              ),
                                              if (mine) ...[
                                                const SizedBox(width: 4),
                                                Icon(
                                                  Icons.done_all_rounded,
                                                  size: 13,
                                                  color: t.primary,
                                                ),
                                              ],
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                      SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            Sp.s12,
                            Sp.s8,
                            Sp.s12,
                            Sp.s12,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _controller,
                                  onSubmitted: (_) => _send(),
                                  textInputAction: TextInputAction.send,
                                  decoration: InputDecoration(
                                    hintText: 'Message…',
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: Sp.s16,
                                      vertical: Sp.s12,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(99),
                                      borderSide: BorderSide(
                                        color: t.border,
                                        width: 1.5,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(99),
                                      borderSide: BorderSide(
                                        color: t.border,
                                        width: 1.5,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(99),
                                      borderSide: BorderSide(
                                        color: t.primary,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: Sp.s8),
                              AnimatedScaleButton(
                                onTap: _send,
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    gradient: t.aurora,
                                    shape: BoxShape.circle,
                                    boxShadow: t.glow,
                                  ),
                                  child: const Icon(
                                    Icons.arrow_upward_rounded,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
