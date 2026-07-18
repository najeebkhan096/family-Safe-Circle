import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/error/failures.dart';
import 'package:familysafecircle/features/circles/domain/repositories/circle_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class CircleEvent extends Equatable {
  const CircleEvent();
  @override
  List<Object?> get props => [];
}

final class CircleWatchStarted extends CircleEvent {
  const CircleWatchStarted(this.circleIds);
  final List<String> circleIds;
  @override
  List<Object?> get props => [circleIds];
}

final class CircleCreateRequested extends CircleEvent {
  const CircleCreateRequested({
    required this.name,
    required this.ownerId,
    required this.memberName,
    required this.type,
    this.imageUrl,
    this.colorKey,
  });
  final String name;
  final String ownerId;
  final String memberName;
  final CircleType type;
  final String? imageUrl;
  final String? colorKey;
  @override
  List<Object?> get props => [name, ownerId, memberName, type, imageUrl, colorKey];
}

final class CircleLeaveRequested extends CircleEvent {
  const CircleLeaveRequested({required this.circleId, required this.userId});
  final String circleId;
  final String userId;
  @override
  List<Object?> get props => [circleId, userId];
}

final class _CirclesChanged extends CircleEvent {
  const _CirclesChanged(this.result);
  final Either<Failure, List<CircleEntity>> result;
  @override
  List<Object?> get props => [result];
}

final class _CircleWatchTimedOut extends CircleEvent {
  const _CircleWatchTimedOut();
}

sealed class CircleState extends Equatable {
  const CircleState();
  @override
  List<Object?> get props => [];
}

final class CircleInitial extends CircleState {
  const CircleInitial();
}

final class CircleLoading extends CircleState {
  const CircleLoading();
}

final class CircleLoaded extends CircleState {
  const CircleLoaded(this.circles);
  final List<CircleEntity> circles;
  @override
  List<Object?> get props => [circles];
}

final class CircleEmpty extends CircleState {
  const CircleEmpty();
}

final class CircleCreated extends CircleState {
  const CircleCreated(this.circle);
  final CircleEntity circle;
  @override
  List<Object?> get props => [circle];
}

final class CircleError extends CircleState {
  const CircleError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class CircleBloc extends Bloc<CircleEvent, CircleState> {
  CircleBloc(this._repository) : super(const CircleInitial()) {
    on<CircleWatchStarted>(_onWatch);
    on<CircleCreateRequested>(_onCreate);
    on<CircleLeaveRequested>(_onLeave);
    on<_CirclesChanged>(_onChanged);
    on<_CircleWatchTimedOut>(_onTimedOut);
  }

  final CircleRepository _repository;
  StreamSubscription<Either<Failure, List<CircleEntity>>>? _sub;
  Timer? _timeout;
  List<String> _ids = const [];
  var _received = false;
  List<CircleEntity> _lastCircles = const [];

  Future<void> _onWatch(
    CircleWatchStarted event,
    Emitter<CircleState> emit,
  ) async {
    _ids = event.circleIds.where((id) => id.trim().isNotEmpty).toList();
    if (_ids.isEmpty) {
      _timeout?.cancel();
      await _sub?.cancel();
      emit(const CircleEmpty());
      return;
    }

    // Already showing data for the same set — keep UI stable while refreshing.
    if (state is CircleLoaded && _received) {
      final currentIds = (state as CircleLoaded).circles.map((c) => c.id).toSet();
      if (currentIds.length == _ids.length && currentIds.containsAll(_ids)) {
        // Soft refresh without full-screen loading.
      } else {
        emit(const CircleLoading());
      }
    } else if (state is! CircleLoaded) {
      emit(const CircleLoading());
    }

    _received = false;
    await _sub?.cancel();
    _timeout?.cancel();

    for (final id in _ids) {
      unawaited(_repository.ensureCircleType(id));
    }

    _sub = _repository.watchUserCircles(_ids).listen(
      (result) => add(_CirclesChanged(result)),
      onError: (Object e) => add(
        _CirclesChanged(Left(UnexpectedFailure(e.toString()))),
      ),
    );

    _timeout = Timer(const Duration(seconds: 10), () {
      if (!_received) add(const _CircleWatchTimedOut());
    });
  }

  void _onChanged(_CirclesChanged event, Emitter<CircleState> emit) {
    event.result.fold(
      (f) {
        _timeout?.cancel();
        // Prefer last good data over a hard error spinner.
        if (_lastCircles.isNotEmpty) {
          _received = true;
          emit(CircleLoaded(_lastCircles));
        } else {
          emit(CircleError(f.message ?? 'Failed to load circles'));
        }
      },
      (circles) {
        _received = true;
        _timeout?.cancel();
        _lastCircles = circles;
        if (circles.isEmpty) {
          emit(const CircleEmpty());
        } else {
          emit(CircleLoaded(circles));
        }
      },
    );
  }

  void _onTimedOut(_CircleWatchTimedOut event, Emitter<CircleState> emit) {
    if (_received || state is CircleError) return;
    if (_lastCircles.isNotEmpty) {
      emit(CircleLoaded(_lastCircles));
      return;
    }
    // Unblock UI — empty list with retry available via pull/retry.
    emit(const CircleEmpty());
  }

  Future<void> _onCreate(
    CircleCreateRequested event,
    Emitter<CircleState> emit,
  ) async {
    emit(const CircleLoading());
    final result = await _repository.createCircle(
      name: event.name,
      ownerId: event.ownerId,
      memberName: event.memberName,
      type: event.type,
      imageUrl: event.imageUrl,
      colorKey: event.colorKey,
    );
    result.fold(
      (f) => emit(CircleError(f.message ?? 'Failed to create circle')),
      (circle) {
        _lastCircles = [..._lastCircles, circle];
        emit(CircleCreated(circle));
        final next = {..._ids, circle.id}.toList();
        add(CircleWatchStarted(next));
      },
    );
  }

  Future<void> _onLeave(
    CircleLeaveRequested event,
    Emitter<CircleState> emit,
  ) async {
    final result = await _repository.leaveCircle(
      circleId: event.circleId,
      userId: event.userId,
    );
    result.fold(
      (f) => emit(CircleError(f.message ?? 'Failed to leave circle')),
      (_) {
        final next = _ids.where((id) => id != event.circleId).toList();
        add(CircleWatchStarted(next));
      },
    );
  }

  @override
  Future<void> close() {
    _timeout?.cancel();
    _sub?.cancel();
    return super.close();
  }
}
