import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/error/failures.dart';
import 'package:familysafecircle/features/family/domain/repositories/family_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class FamilyEvent extends Equatable {
  const FamilyEvent();
  @override
  List<Object?> get props => [];
}

final class FamilyWatchStarted extends FamilyEvent {
  const FamilyWatchStarted(this.circleId);
  final String circleId;
  @override
  List<Object?> get props => [circleId];
}

final class FamilyMembersChanged extends FamilyEvent {
  const FamilyMembersChanged(this.result, {this.circle});
  final Either<Failure, List<FamilyMember>> result;
  final CircleEntity? circle;
  @override
  List<Object?> get props => [result, circle];
}

final class _FamilyCircleLoaded extends FamilyEvent {
  const _FamilyCircleLoaded(this.circle);
  final CircleEntity? circle;
  @override
  List<Object?> get props => [circle];
}

final class _FamilyWatchTimedOut extends FamilyEvent {
  const _FamilyWatchTimedOut();
}

sealed class FamilyState extends Equatable {
  const FamilyState();
  @override
  List<Object?> get props => [];
}

final class FamilyInitial extends FamilyState {
  const FamilyInitial();
}

final class FamilyLoading extends FamilyState {
  const FamilyLoading();
}

final class FamilyLoaded extends FamilyState {
  const FamilyLoaded({required this.members, this.circle});
  final List<FamilyMember> members;
  final CircleEntity? circle;
  @override
  List<Object?> get props => [members, circle];
}

final class FamilyError extends FamilyState {
  const FamilyError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class FamilyBloc extends Bloc<FamilyEvent, FamilyState> {
  FamilyBloc(this._repository) : super(const FamilyInitial()) {
    on<FamilyWatchStarted>(_onWatch);
    on<FamilyMembersChanged>(_onMembersChanged);
    on<_FamilyCircleLoaded>(_onCircleLoaded);
    on<_FamilyWatchTimedOut>(_onTimedOut);
  }

  final FamilyRepository _repository;
  StreamSubscription<Either<Failure, List<FamilyMember>>>? _sub;
  Timer? _watchTimeout;
  String? _activeCircleId;
  CircleEntity? _circle;
  List<FamilyMember> _members = const [];
  var _receivedMembers = false;

  Future<void> _onWatch(
    FamilyWatchStarted event,
    Emitter<FamilyState> emit,
  ) async {
    final circleId = event.circleId.trim();
    if (circleId.isEmpty) {
      emit(const FamilyError('No circle selected'));
      return;
    }

    if (_activeCircleId == circleId && state is FamilyLoaded && _receivedMembers) {
      return;
    }

    if (_activeCircleId == circleId && state is FamilyLoading) {
      return;
    }

    _activeCircleId = circleId;
    _members = const [];
    _circle = null;
    _receivedMembers = false;
    emit(const FamilyLoading());

    await _sub?.cancel();
    _watchTimeout?.cancel();

    _sub = _repository.watchMembers(circleId).listen(
      (result) => add(FamilyMembersChanged(result, circle: _circle)),
      onError: (Object e) => add(
        FamilyMembersChanged(
          Left(UnexpectedFailure(e.toString())),
          circle: _circle,
        ),
      ),
    );

    _watchTimeout = Timer(const Duration(seconds: 12), () {
      if (!_receivedMembers && _activeCircleId == circleId) {
        add(const _FamilyWatchTimedOut());
      }
    });

    unawaited(_loadCircle(circleId));
  }

  Future<void> _loadCircle(String circleId) async {
    try {
      final circleResult = await _repository
          .getCircle(circleId)
          .timeout(const Duration(seconds: 12));
      final circle = circleResult.fold((_) => null, (c) => c);
      if (_activeCircleId == circleId) {
        add(_FamilyCircleLoaded(circle));
      }
    } catch (_) {
      if (_activeCircleId == circleId) {
        add(const _FamilyCircleLoaded(null));
      }
    }
  }

  void _onMembersChanged(
    FamilyMembersChanged event,
    Emitter<FamilyState> emit,
  ) {
    event.result.fold(
      (f) {
        _watchTimeout?.cancel();
        emit(FamilyError(f.message ?? 'Failed to load members'));
      },
      (members) {
        _receivedMembers = true;
        _watchTimeout?.cancel();
        _members = members;
        emit(FamilyLoaded(members: members, circle: event.circle ?? _circle));
      },
    );
  }

  void _onCircleLoaded(
    _FamilyCircleLoaded event,
    Emitter<FamilyState> emit,
  ) {
    _circle = event.circle;
    if (state is FamilyError) return;
    if (state is FamilyLoaded) {
      emit(FamilyLoaded(members: _members, circle: _circle));
    }
  }

  void _onTimedOut(
    _FamilyWatchTimedOut event,
    Emitter<FamilyState> emit,
  ) {
    if (_receivedMembers || state is FamilyError) return;
    // Unblock UI with whatever we have (often empty) rather than spinning forever.
    emit(FamilyLoaded(members: _members, circle: _circle));
  }

  @override
  Future<void> close() {
    _watchTimeout?.cancel();
    _sub?.cancel();
    return super.close();
  }
}
