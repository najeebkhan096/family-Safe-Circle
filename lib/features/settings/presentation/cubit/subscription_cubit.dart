import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:familysafecircle/core/constants/firestore_paths.dart';
import 'package:familysafecircle/core/domain/entities.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SubscriptionState extends Equatable {
  const SubscriptionState({this.tier = SubscriptionTier.free, this.loading = false, this.error});
  final SubscriptionTier tier;
  final bool loading;
  final String? error;
  @override
  List<Object?> get props => [tier, loading, error];
}

class SubscriptionCubit extends Cubit<SubscriptionState> {
  SubscriptionCubit({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        super(const SubscriptionState());

  final FirebaseFirestore _firestore;

  void load(UserProfile user) {
    emit(SubscriptionState(tier: user.subscriptionTier));
  }

  Future<void> upgradeToPremium(String userId) async {
    emit(state.copyWith(loading: true));
    // TODO: Wire in_app_purchase flow and validate receipt via Cloud Function.
    try {
      await _firestore.doc(FirestorePaths.user(userId)).set(
        {'subscriptionTier': SubscriptionTier.premium.name},
        SetOptions(merge: true),
      );
      emit(const SubscriptionState(tier: SubscriptionTier.premium));
    } catch (e) {
      emit(SubscriptionState(tier: state.tier, error: e.toString()));
    }
  }
}

extension on SubscriptionState {
  SubscriptionState copyWith({SubscriptionTier? tier, bool? loading, String? error}) {
    return SubscriptionState(
      tier: tier ?? this.tier,
      loading: loading ?? this.loading,
      error: error,
    );
  }
}
