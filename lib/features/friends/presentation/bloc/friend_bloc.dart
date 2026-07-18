import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/error/failures.dart';
import 'package:familysafecircle/features/friends/domain/repositories/friend_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class FriendEvent extends Equatable {
  const FriendEvent();
  @override
  List<Object?> get props => [];
}

final class FriendWatchStarted extends FriendEvent {
  const FriendWatchStarted(this.userId);
  final String userId;
  @override
  List<Object?> get props => [userId];
}

final class FriendRequestSendRequested extends FriendEvent {
  const FriendRequestSendRequested({
    required this.fromUserId,
    required this.fromName,
    required this.toEmailOrId,
  });
  final String fromUserId;
  final String fromName;
  final String toEmailOrId;
  @override
  List<Object?> get props => [fromUserId, fromName, toEmailOrId];
}

final class FriendRequestAcceptRequested extends FriendEvent {
  const FriendRequestAcceptRequested(this.request);
  final FriendRequestEntity request;
  @override
  List<Object?> get props => [request];
}

final class FriendRequestRejectRequested extends FriendEvent {
  const FriendRequestRejectRequested(this.requestId);
  final String requestId;
  @override
  List<Object?> get props => [requestId];
}

final class FriendRemoveRequested extends FriendEvent {
  const FriendRemoveRequested({required this.userId, required this.friendId});
  final String userId;
  final String friendId;
  @override
  List<Object?> get props => [userId, friendId];
}

final class _FriendsChanged extends FriendEvent {
  const _FriendsChanged(this.result);
  final Either<Failure, List<FriendshipEntity>> result;
  @override
  List<Object?> get props => [result];
}

final class _IncomingChanged extends FriendEvent {
  const _IncomingChanged(this.result);
  final Either<Failure, List<FriendRequestEntity>> result;
  @override
  List<Object?> get props => [result];
}

sealed class FriendState extends Equatable {
  const FriendState();
  @override
  List<Object?> get props => [];

  List<FriendshipEntity> get friends => const [];
  List<FriendRequestEntity> get incoming => const [];
}

final class FriendInitial extends FriendState {
  const FriendInitial();
}

final class FriendLoading extends FriendState {
  const FriendLoading();
}

final class FriendLoaded extends FriendState {
  const FriendLoaded({
    required this.friendsList,
    required this.incomingRequests,
  });
  final List<FriendshipEntity> friendsList;
  final List<FriendRequestEntity> incomingRequests;

  @override
  List<FriendshipEntity> get friends => friendsList;
  @override
  List<FriendRequestEntity> get incoming => incomingRequests;

  @override
  List<Object?> get props => [friendsList, incomingRequests];
}

final class FriendEmpty extends FriendState {
  const FriendEmpty();
}

final class FriendError extends FriendState {
  const FriendError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class FriendBloc extends Bloc<FriendEvent, FriendState> {
  FriendBloc(this._repository) : super(const FriendInitial()) {
    on<FriendWatchStarted>(_onWatch);
    on<FriendRequestSendRequested>(_onSend);
    on<FriendRequestAcceptRequested>(_onAccept);
    on<FriendRequestRejectRequested>(_onReject);
    on<FriendRemoveRequested>(_onRemove);
    on<_FriendsChanged>(_onFriendsChanged);
    on<_IncomingChanged>(_onIncomingChanged);
  }

  final FriendRepository _repository;
  StreamSubscription<Either<Failure, List<FriendshipEntity>>>? _friendsSub;
  StreamSubscription<Either<Failure, List<FriendRequestEntity>>>? _incomingSub;
  List<FriendshipEntity> _friends = const [];
  List<FriendRequestEntity> _incoming = const [];
  String? _userId;

  Future<void> _onWatch(
    FriendWatchStarted event,
    Emitter<FriendState> emit,
  ) async {
    _userId = event.userId;
    emit(const FriendLoading());
    await _friendsSub?.cancel();
    await _incomingSub?.cancel();
    _friendsSub = _repository.watchFriends(event.userId).listen(
          (r) => add(_FriendsChanged(r)),
        );
    _incomingSub = _repository.watchIncomingRequests(event.userId).listen(
          (r) => add(_IncomingChanged(r)),
        );
  }

  void _onFriendsChanged(_FriendsChanged event, Emitter<FriendState> emit) {
    event.result.fold(
      (f) => emit(FriendError(f.message ?? 'Failed to load friends')),
      (list) {
        _friends = list;
        _emitLoaded(emit);
      },
    );
  }

  void _onIncomingChanged(_IncomingChanged event, Emitter<FriendState> emit) {
    event.result.fold(
      (f) => emit(FriendError(f.message ?? 'Failed to load requests')),
      (list) {
        _incoming = list;
        _emitLoaded(emit);
      },
    );
  }

  void _emitLoaded(Emitter<FriendState> emit) {
    if (_friends.isEmpty && _incoming.isEmpty) {
      emit(const FriendEmpty());
    } else {
      emit(FriendLoaded(friendsList: _friends, incomingRequests: _incoming));
    }
  }

  Future<void> _onSend(
    FriendRequestSendRequested event,
    Emitter<FriendState> emit,
  ) async {
    final result = await _repository.sendRequest(
      fromUserId: event.fromUserId,
      fromName: event.fromName,
      toEmailOrId: event.toEmailOrId,
    );
    result.fold(
      (f) => emit(FriendError(f.message ?? 'Failed to send request')),
      (_) {
        if (_userId != null) add(FriendWatchStarted(_userId!));
      },
    );
  }

  Future<void> _onAccept(
    FriendRequestAcceptRequested event,
    Emitter<FriendState> emit,
  ) async {
    final result = await _repository.acceptRequest(event.request);
    result.fold(
      (f) => emit(FriendError(f.message ?? 'Failed to accept')),
      (_) {
        if (_userId != null) add(FriendWatchStarted(_userId!));
      },
    );
  }

  Future<void> _onReject(
    FriendRequestRejectRequested event,
    Emitter<FriendState> emit,
  ) async {
    await _repository.rejectRequest(event.requestId);
    if (_userId != null) add(FriendWatchStarted(_userId!));
  }

  Future<void> _onRemove(
    FriendRemoveRequested event,
    Emitter<FriendState> emit,
  ) async {
    await _repository.removeFriend(
      userId: event.userId,
      friendId: event.friendId,
    );
    if (_userId != null) add(FriendWatchStarted(_userId!));
  }

  @override
  Future<void> close() {
    _friendsSub?.cancel();
    _incomingSub?.cancel();
    return super.close();
  }
}
