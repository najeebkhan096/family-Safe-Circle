import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/error/failures.dart';
import 'package:familysafecircle/features/chat/domain/repositories/chat_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class ChatEvent extends Equatable {
  const ChatEvent();
  @override
  List<Object?> get props => [];
}

final class ChatWatchStarted extends ChatEvent {
  const ChatWatchStarted({required this.circleId, required this.chatId});
  final String circleId;
  final String chatId;
  @override
  List<Object?> get props => [circleId, chatId];
}

final class ChatSendRequested extends ChatEvent {
  const ChatSendRequested({
    required this.circleId,
    required this.chatId,
    required this.senderId,
    required this.text,
  });
  final String circleId;
  final String chatId;
  final String senderId;
  final String text;
  @override
  List<Object?> get props => [circleId, chatId, senderId, text];
}

final class _ChatMessagesChanged extends ChatEvent {
  const _ChatMessagesChanged(this.result);
  final Either<Failure, List<ChatMessageEntity>> result;
  @override
  List<Object?> get props => [result];
}

sealed class ChatState extends Equatable {
  const ChatState();
  @override
  List<Object?> get props => [];
}

final class ChatInitial extends ChatState {
  const ChatInitial();
}

final class ChatLoading extends ChatState {
  const ChatLoading();
}

final class ChatLoaded extends ChatState {
  const ChatLoaded(this.messages);
  final List<ChatMessageEntity> messages;
  @override
  List<Object?> get props => [messages];
}

final class ChatError extends ChatState {
  const ChatError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  ChatBloc(this._repository) : super(const ChatInitial()) {
    on<ChatWatchStarted>(_onWatch);
    on<ChatSendRequested>(_onSend);
    on<_ChatMessagesChanged>(_onMessagesChanged);
  }

  final ChatRepository _repository;
  StreamSubscription<Either<Failure, List<ChatMessageEntity>>>? _sub;
  String? _activeChatKey;

  Future<void> _onWatch(ChatWatchStarted event, Emitter<ChatState> emit) async {
    final key = '${event.circleId}:${event.chatId}';
    if (_activeChatKey == key && state is ChatLoaded) {
      // Already watching this thread — keep current messages.
      return;
    }
    _activeChatKey = key;

    // Show an empty thread immediately so the composer is usable while
    // Firestore catches up (avoids infinite "Loading messages…").
    emit(const ChatLoaded([]));

    await _sub?.cancel();
    _sub = _repository
        .watchMessages(circleId: event.circleId, chatId: event.chatId)
        .listen(
          (result) => add(_ChatMessagesChanged(result)),
          onError: (Object e) => add(
            _ChatMessagesChanged(Left(UnexpectedFailure(e.toString()))),
          ),
        );
  }

  void _onMessagesChanged(
    _ChatMessagesChanged event,
    Emitter<ChatState> emit,
  ) {
    event.result.fold(
      (f) => emit(ChatError(f.message ?? 'Failed to load chat')),
      (messages) => emit(ChatLoaded(messages)),
    );
  }

  Future<void> _onSend(ChatSendRequested event, Emitter<ChatState> emit) async {
    final text = event.text.trim();
    if (text.isEmpty) return;

    // Optimistic append so send feels instant.
    if (state is ChatLoaded) {
      final current = (state as ChatLoaded).messages;
      emit(
        ChatLoaded([
          ...current,
          ChatMessageEntity(
            id: 'local-${DateTime.now().microsecondsSinceEpoch}',
            chatId: event.chatId,
            senderId: event.senderId,
            text: text,
            sentAt: DateTime.now(),
          ),
        ]),
      );
    }

    final result = await _repository.sendMessage(
      circleId: event.circleId,
      chatId: event.chatId,
      senderId: event.senderId,
      text: text,
    );
    result.fold(
      (f) => emit(ChatError(f.message ?? 'Failed to send message')),
      (_) {},
    );
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
