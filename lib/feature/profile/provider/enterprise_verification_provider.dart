
import 'package:bookmytask/feature/profile/model/enterprise_verification_model.dart' hide BillingShippingAddressModel;
import 'package:bookmytask/feature/profile/repository/profile_repository.dart';
import 'package:bookmytask/feature/user/provider/fetch_user_provider.dart';
import 'package:bookmytask/feature/profile/model/billing_shipping_address_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum EnterpriseVerificationStatus {
  none,
  pending,
  verified,
  error,
}

class EnterpriseVerificationState {
  final EnterpriseVerificationStatus status;
  final bool isLoading;
  final String? message;
  final String? requestId;
  final EnterpriseVerificationModel? verificationData;

  const EnterpriseVerificationState({
    this.status = EnterpriseVerificationStatus.none,
    this.isLoading = false,
    this.message,
    this.requestId,
    this.verificationData,
  });

  EnterpriseVerificationState copyWith({
    EnterpriseVerificationStatus? status,
    bool? isLoading,
    String? message,
    String? requestId,
    EnterpriseVerificationModel? verificationData,
  }) {
    return EnterpriseVerificationState(
      status: status ?? this.status,
      isLoading: isLoading ?? this.isLoading,
      message: message ?? this.message,
      requestId: requestId ?? this.requestId,
      verificationData: verificationData ?? this.verificationData,
    );
  }
}

class EnterpriseVerificationNotifier extends StateNotifier<EnterpriseVerificationState> {
  final ProfileRepository _profileRepository;
  final Ref _ref;

  EnterpriseVerificationNotifier(this._profileRepository, this._ref)
      : super(const EnterpriseVerificationState());

  Future<void> fetchEnterpriseStatus() async {
    state = state.copyWith(isLoading: true);
    
    try {
      final userAsync = _ref.read(fetchCurrentUserProvider);
      final user = await userAsync.when(
        data: (user) => user,
        loading: () => throw Exception('User not loaded'),
        error: (error, stack) => throw Exception('User loading error: $error'),
      );

      final result = await _profileRepository.fetchLatestEnterpriseStatus(user?.id ?? '');
      
      result.fold(
        (failure) {
          state = state.copyWith(
            isLoading: false,
            status: EnterpriseVerificationStatus.none,
            message: 'No verification request found',
          );
        },
        (status) {
          final verificationStatus = _mapStringToStatus(status);
          state = state.copyWith(
            isLoading: false,
            status: verificationStatus,
            message: _getStatusMessage(verificationStatus),
          );
        },
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        status: EnterpriseVerificationStatus.none,
        message: 'Error fetching verification status: $e',
      );
    }
  }

  Future<void> submitEnterpriseVerification({
    required String businessName,
    required String businessContactNumber,
    required String gstNumber,
    required String msmeNumber,
    required BillingShippingAddressModel billingAddress,
    BillingShippingAddressModel? shippingAddress,
  }) async {
    state = state.copyWith(isLoading: true);
    
    final result = await _profileRepository.submitEnterpriseVerification(
      businessName: businessName,
      businessContactNumber: businessContactNumber,
      gstNumber: gstNumber,
      msmeNumber: msmeNumber,
      billingAddress: billingAddress,
      shippingAddress: shippingAddress,
    );

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          status: EnterpriseVerificationStatus.error,
          message: failure.message,
        );
      },
      (success) {
        state = state.copyWith(
          isLoading: false,
          status: EnterpriseVerificationStatus.pending,
          message: 'Your enterprise request has been submitted and is under verification. We will let you know once the verification is done.',
          requestId: success['request_id']?.toString(),
        );
      },
    );
  }

  EnterpriseVerificationStatus _mapStringToStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return EnterpriseVerificationStatus.pending;
      case 'verified':
        return EnterpriseVerificationStatus.verified;
      case 'rejected':
        return EnterpriseVerificationStatus.error;
      default:
        return EnterpriseVerificationStatus.none;
    }
  }

  String _getStatusMessage(EnterpriseVerificationStatus status) {
    switch (status) {
      case EnterpriseVerificationStatus.pending:
        return 'Your enterprise request has been submitted and is under verification. We will let you know once the verification is done.';
      case EnterpriseVerificationStatus.verified:
        return 'Congratulations! Your enterprise has been verified successfully.';
      case EnterpriseVerificationStatus.error:
        return 'Your verification request was rejected. Please contact support for more information.';
      case EnterpriseVerificationStatus.none:
        return 'No verification request found.';
    }
  }
}

final enterpriseVerificationProvider = StateNotifierProvider<EnterpriseVerificationNotifier, EnterpriseVerificationState>((ref) {
  final profileRepository = ref.watch(profileRepositoryProvider);
  return EnterpriseVerificationNotifier(profileRepository, ref);
});

