import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/error/failures.dart';
import 'package:familysafecircle/features/trips/domain/repositories/trips_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class TripsEvent extends Equatable {
  const TripsEvent();
  @override
  List<Object?> get props => [];
}

final class TripsWatchStarted extends TripsEvent {
  const TripsWatchStarted(this.circleId);
  final String circleId;
  @override
  List<Object?> get props => [circleId];
}

final class _TripsChanged extends TripsEvent {
  const _TripsChanged(this.result);
  final Either<Failure, List<TripEntity>> result;
  @override
  List<Object?> get props => [result];
}

sealed class TripsState extends Equatable {
  const TripsState();
  @override
  List<Object?> get props => [];
}

final class TripsInitial extends TripsState {
  const TripsInitial();
}

final class TripsLoading extends TripsState {
  const TripsLoading();
}

final class TripsLoaded extends TripsState {
  const TripsLoaded(this.trips);
  final List<TripEntity> trips;
  @override
  List<Object?> get props => [trips];
}

final class TripsError extends TripsState {
  const TripsError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class TripsBloc extends Bloc<TripsEvent, TripsState> {
  TripsBloc(this._repository) : super(const TripsInitial()) {
    on<TripsWatchStarted>(_onWatch);
    on<_TripsChanged>(_onChanged);
  }

  final TripsRepository _repository;
  StreamSubscription<Either<Failure, List<TripEntity>>>? _sub;

  Future<void> _onWatch(TripsWatchStarted event, Emitter<TripsState> emit) async {
    emit(const TripsLoading());
    await _sub?.cancel();
    _sub = _repository
        .watchTrips(event.circleId)
        .listen((result) => add(_TripsChanged(result)));
  }

  void _onChanged(_TripsChanged event, Emitter<TripsState> emit) {
    event.result.fold(
      (f) => emit(TripsError(f.message ?? 'Failed to load trips')),
      (trips) => emit(TripsLoaded(trips)),
    );
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
