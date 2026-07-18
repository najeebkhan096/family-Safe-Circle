import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:familysafecircle/features/auth/domain/repositories/auth_repository.dart';

class OnboardingCubit extends Cubit<bool> {
  OnboardingCubit(this._repository) : super(false);

  final AuthRepository _repository;

  Future<void> complete() async {
    await _repository.completeOnboarding();
    emit(true);
  }
}
