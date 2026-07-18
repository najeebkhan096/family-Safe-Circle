import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/error/failures.dart';
import 'package:familysafecircle/features/map/domain/repositories/location_repository.dart';
import 'package:familysafecircle/features/permissions/domain/repositories/permission_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class MapEvent extends Equatable {
  const MapEvent();
  @override
  List<Object?> get props => [];
}

final class MapRecenterRequested extends MapEvent {
  const MapRecenterRequested();
}

final class MapMemberSelected extends MapEvent {
  const MapMemberSelected(this.member);
  final FamilyMember? member;
  @override
  List<Object?> get props => [member];
}

final class MapLocationUpdateRequested extends MapEvent {
  const MapLocationUpdateRequested({
    required this.circleId,
    required this.userId,
    this.allCircleIds = const [],
  });
  final String circleId;
  final String userId;
  final List<String> allCircleIds;
  @override
  List<Object?> get props => [circleId, userId, allCircleIds];
}

sealed class MapState extends Equatable {
  const MapState();
  @override
  List<Object?> get props => [];
}

final class MapInitial extends MapState {
  const MapInitial();
}

final class MapReady extends MapState {
  const MapReady({this.selected, this.myLocation});
  final FamilyMember? selected;
  final GeoPointEntity? myLocation;
  @override
  List<Object?> get props => [selected, myLocation];
}

final class MapFailure extends MapState {
  const MapFailure(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class MapBloc extends Bloc<MapEvent, MapState> {
  MapBloc(this._locationRepository, this._permissionRepository)
      : super(const MapInitial()) {
    on<MapRecenterRequested>(_onRecenter);
    on<MapMemberSelected>(_onSelect);
    on<MapLocationUpdateRequested>(_onUpdate);
  }

  final LocationRepository _locationRepository;
  final PermissionRepository _permissionRepository;

  void _onRecenter(MapRecenterRequested event, Emitter<MapState> emit) {
    if (state is MapReady) {
      emit(MapReady(myLocation: (state as MapReady).myLocation));
    } else {
      emit(const MapReady());
    }
  }

  void _onSelect(MapMemberSelected event, Emitter<MapState> emit) {
    final current = state is MapReady ? state as MapReady : const MapReady();
    emit(MapReady(selected: event.member, myLocation: current.myLocation));
  }

  Future<void> _onUpdate(
    MapLocationUpdateRequested event,
    Emitter<MapState> emit,
  ) async {
    if (state is! MapReady) {
      emit(const MapReady());
    }

    Either<Failure, GeoPointEntity> locResult;
    try {
      locResult = await _locationRepository
          .getCurrentLocation()
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      locResult = const Left(PermissionFailure('Location unavailable'));
    }

    await locResult.fold(
      (f) async {
        if (state is! MapReady) emit(const MapReady());
      },
      (loc) async {
        final targets = event.allCircleIds.isEmpty
            ? [event.circleId]
            : event.allCircleIds;

        final permsResult =
            await _permissionRepository.getPermissions(event.userId);
        final perms = permsResult.fold(
          (_) => const <CirclePermissionEntity>[],
          (p) => p,
        );
        final permMap = {for (final p in perms) p.circleId: p};

        for (final circleId in targets) {
          final perm = permMap[circleId];
          if (perm != null && !perm.isLive) continue;
          await _locationRepository.updateMemberLocation(
            circleId: circleId,
            userId: event.userId,
            location: loc,
            status: MemberStatus.online,
          );
        }
        final selected =
            state is MapReady ? (state as MapReady).selected : null;
        emit(MapReady(myLocation: loc, selected: selected));
      },
    );
  }
}
