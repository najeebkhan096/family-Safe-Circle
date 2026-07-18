import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:familysafecircle/core/error/failures.dart';
import 'package:familysafecircle/features/family/domain/repositories/family_repository.dart';
import 'package:familysafecircle/features/trips/domain/repositories/trips_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();
  @override
  List<Object?> get props => [];
}

final class HomeStarted extends HomeEvent {
  const HomeStarted({required this.circleId, required this.user});
  final String circleId;
  final UserProfile user;
  @override
  List<Object?> get props => [circleId, user];
}

final class _HomeMembersChanged extends HomeEvent {
  const _HomeMembersChanged(this.result);
  final Either<Failure, List<FamilyMember>> result;
  @override
  List<Object?> get props => [result];
}

final class _HomeTripsChanged extends HomeEvent {
  const _HomeTripsChanged(this.result);
  final Either<Failure, List<TripEntity>> result;
  @override
  List<Object?> get props => [result];
}

sealed class HomeState extends Equatable {
  const HomeState();
  @override
  List<Object?> get props => [];
}

final class HomeInitial extends HomeState {
  const HomeInitial();
}

final class HomeLoading extends HomeState {
  const HomeLoading();
}

final class HomeLoaded extends HomeState {
  const HomeLoaded({
    required this.user,
    required this.members,
    required this.trips,
    this.circle,
  });
  final UserProfile user;
  final List<FamilyMember> members;
  final List<TripEntity> trips;
  final CircleEntity? circle;
  @override
  List<Object?> get props => [user, members, trips, circle];
}

final class HomeError extends HomeState {
  const HomeError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc(this._familyRepository, this._tripsRepository)
      : super(const HomeInitial()) {
    on<HomeStarted>(_onStarted);
    on<_HomeMembersChanged>(_onMembersChanged);
    on<_HomeTripsChanged>(_onTripsChanged);
  }

  final FamilyRepository _familyRepository;
  final TripsRepository _tripsRepository;
  StreamSubscription<Either<Failure, List<FamilyMember>>>? _membersSub;
  StreamSubscription<Either<Failure, List<TripEntity>>>? _tripsSub;
  List<FamilyMember> _members = [];
  List<TripEntity> _trips = [];
  CircleEntity? _circle;
  UserProfile? _user;

  Future<void> _onStarted(HomeStarted event, Emitter<HomeState> emit) async {
    emit(const HomeLoading());
    _user = event.user;
    _members = [];
    _trips = [];

    final circleResult = await _familyRepository.getCircle(event.circleId);
    _circle = circleResult.fold((_) => null, (c) => c);

    await _membersSub?.cancel();
    await _tripsSub?.cancel();

    _membersSub = _familyRepository.watchMembers(event.circleId).listen(
          (result) => add(_HomeMembersChanged(result)),
        );

    _tripsSub = _tripsRepository.watchTrips(event.circleId).listen(
          (result) => add(_HomeTripsChanged(result)),
        );
  }

  void _onMembersChanged(
    _HomeMembersChanged event,
    Emitter<HomeState> emit,
  ) {
    event.result.fold(
      (f) => emit(HomeError(f.message ?? 'Failed to load home')),
      (members) {
        _members = members;
        _emitLoaded(emit);
      },
    );
  }

  void _onTripsChanged(
    _HomeTripsChanged event,
    Emitter<HomeState> emit,
  ) {
    event.result.fold(
      (_) {},
      (trips) {
        _trips = trips;
        _emitLoaded(emit);
      },
    );
  }

  void _emitLoaded(Emitter<HomeState> emit) {
    final user = _user;
    if (user == null) return;
    emit(
      HomeLoaded(
        user: user,
        members: _members,
        trips: _trips,
        circle: _circle,
      ),
    );
  }

  @override
  Future<void> close() {
    _membersSub?.cancel();
    _tripsSub?.cancel();
    return super.close();
  }
}
