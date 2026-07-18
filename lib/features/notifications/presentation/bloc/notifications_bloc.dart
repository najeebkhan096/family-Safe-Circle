import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/error/failures.dart';
import 'package:familysafecircle/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class NotificationsEvent extends Equatable {
  const NotificationsEvent();
  @override
  List<Object?> get props => [];
}

final class NotificationsWatchStarted extends NotificationsEvent {
  const NotificationsWatchStarted(this.userId);
  final String userId;
  @override
  List<Object?> get props => [userId];
}

final class NotificationsMarkAllRead extends NotificationsEvent {
  const NotificationsMarkAllRead(this.userId);
  final String userId;
  @override
  List<Object?> get props => [userId];
}

final class NotificationsMarkRead extends NotificationsEvent {
  const NotificationsMarkRead({
    required this.userId,
    required this.notificationId,
  });
  final String userId;
  final String notificationId;
  @override
  List<Object?> get props => [userId, notificationId];
}

final class NotificationsDeleteRequested extends NotificationsEvent {
  const NotificationsDeleteRequested({
    required this.userId,
    required this.notificationId,
  });
  final String userId;
  final String notificationId;
  @override
  List<Object?> get props => [userId, notificationId];
}

final class _NotificationsChanged extends NotificationsEvent {
  const _NotificationsChanged(this.result);
  final Either<Failure, List<AppNotificationEntity>> result;
  @override
  List<Object?> get props => [result];
}

sealed class NotificationsState extends Equatable {
  const NotificationsState();
  @override
  List<Object?> get props => [];

  int get unreadCount => 0;
}

final class NotificationsInitial extends NotificationsState {
  const NotificationsInitial();
}

final class NotificationsLoading extends NotificationsState {
  const NotificationsLoading();
}

final class NotificationsLoaded extends NotificationsState {
  const NotificationsLoaded(this.notifications);
  final List<AppNotificationEntity> notifications;

  @override
  int get unreadCount => notifications.where((n) => !n.isRead).length;

  @override
  List<Object?> get props => [notifications];
}

final class NotificationsError extends NotificationsState {
  const NotificationsError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  NotificationsBloc(this._repository) : super(const NotificationsInitial()) {
    on<NotificationsWatchStarted>(_onWatch);
    on<NotificationsMarkAllRead>(_onMarkAll);
    on<NotificationsMarkRead>(_onMarkRead);
    on<NotificationsDeleteRequested>(_onDelete);
    on<_NotificationsChanged>(_onChanged);
  }

  final NotificationsRepository _repository;
  StreamSubscription<Either<Failure, List<AppNotificationEntity>>>? _sub;
  String? _userId;

  Future<void> _onWatch(
    NotificationsWatchStarted event,
    Emitter<NotificationsState> emit,
  ) async {
    if (_userId == event.userId && state is NotificationsLoaded) return;
    _userId = event.userId;
    emit(const NotificationsLoaded([]));
    await _sub?.cancel();
    _sub = _repository.watchNotifications(event.userId).listen(
          (result) => add(_NotificationsChanged(result)),
          onError: (Object e) => add(
            _NotificationsChanged(Left(UnexpectedFailure(e.toString()))),
          ),
        );
  }

  void _onChanged(
    _NotificationsChanged event,
    Emitter<NotificationsState> emit,
  ) {
    event.result.fold(
      (f) => emit(
        NotificationsError(f.message ?? 'Failed to load notifications'),
      ),
      (items) => emit(NotificationsLoaded(items)),
    );
  }

  Future<void> _onMarkAll(
    NotificationsMarkAllRead event,
    Emitter<NotificationsState> emit,
  ) async {
    await _repository.markAllRead(event.userId);
  }

  Future<void> _onMarkRead(
    NotificationsMarkRead event,
    Emitter<NotificationsState> emit,
  ) async {
    await _repository.markRead(
      userId: event.userId,
      notificationId: event.notificationId,
    );
  }

  Future<void> _onDelete(
    NotificationsDeleteRequested event,
    Emitter<NotificationsState> emit,
  ) async {
    await _repository.deleteNotification(
      userId: event.userId,
      notificationId: event.notificationId,
    );
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
