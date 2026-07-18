import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/error/failures.dart';
import 'package:familysafecircle/features/places/domain/repositories/places_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class GeofenceEvent extends Equatable {
  const GeofenceEvent();
  @override
  List<Object?> get props => [];
}

final class GeofenceWatchStarted extends GeofenceEvent {
  const GeofenceWatchStarted(this.circleId);
  final String circleId;
  @override
  List<Object?> get props => [circleId];
}

final class GeofenceSaveRequested extends GeofenceEvent {
  const GeofenceSaveRequested(this.place);
  final SavedPlaceEntity place;
  @override
  List<Object?> get props => [place];
}

final class GeofenceDeleteRequested extends GeofenceEvent {
  const GeofenceDeleteRequested({required this.circleId, required this.placeId});
  final String circleId;
  final String placeId;
  @override
  List<Object?> get props => [circleId, placeId];
}

final class _GeofencePlacesChanged extends GeofenceEvent {
  const _GeofencePlacesChanged(this.result);
  final Either<Failure, List<SavedPlaceEntity>> result;
  @override
  List<Object?> get props => [result];
}

sealed class GeofenceState extends Equatable {
  const GeofenceState();
  @override
  List<Object?> get props => [];
}

final class GeofenceInitial extends GeofenceState {
  const GeofenceInitial();
}

final class GeofenceLoading extends GeofenceState {
  const GeofenceLoading();
}

final class GeofenceLoaded extends GeofenceState {
  const GeofenceLoaded(this.places);
  final List<SavedPlaceEntity> places;
  @override
  List<Object?> get props => [places];
}

final class GeofenceError extends GeofenceState {
  const GeofenceError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class GeofenceBloc extends Bloc<GeofenceEvent, GeofenceState> {
  GeofenceBloc(this._repository) : super(const GeofenceInitial()) {
    on<GeofenceWatchStarted>(_onWatch);
    on<GeofenceSaveRequested>(_onSave);
    on<GeofenceDeleteRequested>(_onDelete);
    on<_GeofencePlacesChanged>(_onPlacesChanged);
  }

  final PlacesRepository _repository;
  StreamSubscription<Either<Failure, List<SavedPlaceEntity>>>? _sub;

  Future<void> _onWatch(
    GeofenceWatchStarted event,
    Emitter<GeofenceState> emit,
  ) async {
    emit(const GeofenceLoading());
    await _sub?.cancel();
    _sub = _repository
        .watchPlaces(event.circleId)
        .listen((result) => add(_GeofencePlacesChanged(result)));
  }

  void _onPlacesChanged(
    _GeofencePlacesChanged event,
    Emitter<GeofenceState> emit,
  ) {
    event.result.fold(
      (f) => emit(GeofenceError(f.message ?? 'Failed to load places')),
      (places) => emit(GeofenceLoaded(places)),
    );
  }

  Future<void> _onSave(
    GeofenceSaveRequested event,
    Emitter<GeofenceState> emit,
  ) async {
    final result = event.place.id.isEmpty
        ? await _repository.createPlace(event.place)
        : await _repository.updatePlace(event.place);
    result.fold(
      (f) => emit(GeofenceError(f.message ?? 'Save failed')),
      (_) => add(GeofenceWatchStarted(event.place.circleId)),
    );
  }

  Future<void> _onDelete(
    GeofenceDeleteRequested event,
    Emitter<GeofenceState> emit,
  ) async {
    final result = await _repository.deletePlace(
      circleId: event.circleId,
      placeId: event.placeId,
    );
    result.fold(
      (f) => emit(GeofenceError(f.message ?? 'Delete failed')),
      (_) => add(GeofenceWatchStarted(event.circleId)),
    );
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
