import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/error/failures.dart';
import 'package:familysafecircle/features/permissions/domain/repositories/permission_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class PermissionEvent extends Equatable {
  const PermissionEvent();
  @override
  List<Object?> get props => [];
}

final class PermissionWatchStarted extends PermissionEvent {
  const PermissionWatchStarted(this.userId);
  final String userId;
  @override
  List<Object?> get props => [userId];
}

final class PermissionUpdateRequested extends PermissionEvent {
  const PermissionUpdateRequested(this.permission);
  final CirclePermissionEntity permission;
  @override
  List<Object?> get props => [permission];
}

final class _PermissionsChanged extends PermissionEvent {
  const _PermissionsChanged(this.result);
  final Either<Failure, List<CirclePermissionEntity>> result;
  @override
  List<Object?> get props => [result];
}

sealed class PermissionState extends Equatable {
  const PermissionState();
  @override
  List<Object?> get props => [];

  List<CirclePermissionEntity> get permissions => const [];

  bool isLiveFor(String circleId) {
    for (final p in permissions) {
      if (p.circleId == circleId) return p.isLive;
    }
    return true; // default share when unset (family-compat)
  }
}

final class PermissionInitial extends PermissionState {
  const PermissionInitial();
}

final class PermissionLoading extends PermissionState {
  const PermissionLoading();
}

final class PermissionLoaded extends PermissionState {
  const PermissionLoaded(this.items);
  final List<CirclePermissionEntity> items;
  @override
  List<CirclePermissionEntity> get permissions => items;
  @override
  List<Object?> get props => [items];
}

final class PermissionError extends PermissionState {
  const PermissionError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class PermissionBloc extends Bloc<PermissionEvent, PermissionState> {
  PermissionBloc(this._repository) : super(const PermissionInitial()) {
    on<PermissionWatchStarted>(_onWatch);
    on<PermissionUpdateRequested>(_onUpdate);
    on<_PermissionsChanged>(_onChanged);
  }

  final PermissionRepository _repository;
  StreamSubscription<Either<Failure, List<CirclePermissionEntity>>>? _sub;

  Future<void> _onWatch(
    PermissionWatchStarted event,
    Emitter<PermissionState> emit,
  ) async {
    emit(const PermissionLoading());
    await _sub?.cancel();
    _sub = _repository.watchPermissions(event.userId).listen(
          (r) => add(_PermissionsChanged(r)),
        );
  }

  void _onChanged(_PermissionsChanged event, Emitter<PermissionState> emit) {
    event.result.fold(
      (f) => emit(PermissionError(f.message ?? 'Failed to load permissions')),
      (list) => emit(PermissionLoaded(list)),
    );
  }

  Future<void> _onUpdate(
    PermissionUpdateRequested event,
    Emitter<PermissionState> emit,
  ) async {
    final result = await _repository.setPermission(event.permission);
    result.fold(
      (f) => emit(PermissionError(f.message ?? 'Update failed')),
      (_) {},
    );
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
