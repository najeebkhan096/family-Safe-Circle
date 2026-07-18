import 'package:equatable/equatable.dart';
import 'package:familysafecircle/features/location_history/domain/entities/location_point.dart';
import 'package:familysafecircle/features/location_history/domain/repositories/location_history_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

export 'package:familysafecircle/features/location_history/domain/entities/location_point.dart';

sealed class LocationHistoryEvent extends Equatable {
  const LocationHistoryEvent();
  @override
  List<Object?> get props => [];
}

final class LocationHistoryLoadRequested extends LocationHistoryEvent {
  const LocationHistoryLoadRequested({
    required this.circleId,
    required this.memberId,
    required this.day,
  });
  final String circleId;
  final String memberId;
  final DateTime day;
  @override
  List<Object?> get props => [circleId, memberId, day];
}

sealed class LocationHistoryState extends Equatable {
  const LocationHistoryState();
  @override
  List<Object?> get props => [];
}

final class LocationHistoryInitial extends LocationHistoryState {
  const LocationHistoryInitial();
}

final class LocationHistoryLoading extends LocationHistoryState {
  const LocationHistoryLoading();
}

final class LocationHistoryLoaded extends LocationHistoryState {
  const LocationHistoryLoaded(this.points, {required this.day});
  final List<LocationPoint> points;
  final DateTime day;
  @override
  List<Object?> get props => [points, day];
}

final class LocationHistoryError extends LocationHistoryState {
  const LocationHistoryError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class LocationHistoryBloc
    extends Bloc<LocationHistoryEvent, LocationHistoryState> {
  LocationHistoryBloc(this._repository) : super(const LocationHistoryInitial()) {
    on<LocationHistoryLoadRequested>(_onLoad);
  }

  final LocationHistoryRepository _repository;

  Future<void> _onLoad(
    LocationHistoryLoadRequested event,
    Emitter<LocationHistoryState> emit,
  ) async {
    emit(const LocationHistoryLoading());
    final result = await _repository.getHistory(
      circleId: event.circleId,
      memberId: event.memberId,
      day: event.day,
    );
    result.fold(
      (f) => emit(LocationHistoryError(f.message ?? 'Could not load history')),
      (points) => emit(LocationHistoryLoaded(points, day: event.day)),
    );
  }
}
