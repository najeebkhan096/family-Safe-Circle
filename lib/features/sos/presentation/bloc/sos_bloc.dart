import 'package:equatable/equatable.dart';
import 'package:familysafecircle/core/domain/entities.dart' show GeoPointEntity, SosEvent;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:familysafecircle/features/sos/domain/repositories/sos_repository.dart';

enum SosPhase { idle, countdown, sent }

sealed class SosBlocEvent extends Equatable {
  const SosBlocEvent();
  @override
  List<Object?> get props => [];
}

final class SosArmRequested extends SosBlocEvent {
  const SosArmRequested();
}

final class SosTick extends SosBlocEvent {
  const SosTick();
}

final class SosCancelRequested extends SosBlocEvent {
  const SosCancelRequested();
}

final class SosSendRequested extends SosBlocEvent {
  const SosSendRequested({required this.circleId, required this.memberId, this.location});
  final String circleId;
  final String memberId;
  final GeoPointEntity? location;
  @override
  List<Object?> get props => [circleId, memberId, location];
}

final class SosResolveRequested extends SosBlocEvent {
  const SosResolveRequested({required this.circleId, required this.sosId, required this.resolvedBy});
  final String circleId;
  final String sosId;
  final String resolvedBy;
  @override
  List<Object?> get props => [circleId, sosId, resolvedBy];
}

sealed class SosState extends Equatable {
  const SosState({this.phase = SosPhase.idle, this.countdown = 5, this.activeEvent});
  final SosPhase phase;
  final int countdown;
  final SosEvent? activeEvent;
  @override
  List<Object?> get props => [phase, countdown, activeEvent];
}

final class SosInitial extends SosState {
  const SosInitial();
}

final class SosActive extends SosState {
  const SosActive({required super.phase, super.countdown = 5, super.activeEvent});
}

final class SosFailureState extends SosState {
  const SosFailureState(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}

class SosBloc extends Bloc<SosBlocEvent, SosState> {
  SosBloc(this._repository) : super(const SosInitial()) {
    on<SosArmRequested>(_onArm);
    on<SosTick>(_onTick);
    on<SosCancelRequested>(_onCancel);
    on<SosSendRequested>(_onSend);
    on<SosResolveRequested>(_onResolve);
  }

  final SosRepository _repository;

  void _onArm(SosArmRequested event, Emitter<SosState> emit) {
    emit(const SosActive(phase: SosPhase.countdown, countdown: 5));
  }

  void _onTick(SosTick event, Emitter<SosState> emit) {
    if (state is! SosActive || state.phase != SosPhase.countdown) return;
    final current = state as SosActive;
    if (current.countdown <= 1) {
      emit(const SosActive(phase: SosPhase.sent));
    } else {
      emit(SosActive(phase: SosPhase.countdown, countdown: current.countdown - 1));
    }
  }

  void _onCancel(SosCancelRequested event, Emitter<SosState> emit) {
    emit(const SosInitial());
  }

  Future<void> _onSend(SosSendRequested event, Emitter<SosState> emit) async {
    final result = await _repository.triggerSos(
      circleId: event.circleId,
      memberId: event.memberId,
      location: event.location,
    );
    result.fold(
      (f) => emit(SosFailureState(f.message ?? 'SOS failed')),
      (sos) => emit(SosActive(phase: SosPhase.sent, activeEvent: sos)),
    );
  }

  Future<void> _onResolve(SosResolveRequested event, Emitter<SosState> emit) async {
    await _repository.resolveSos(
      circleId: event.circleId,
      sosId: event.sosId,
      resolvedBy: event.resolvedBy,
    );
    emit(const SosInitial());
  }
}
