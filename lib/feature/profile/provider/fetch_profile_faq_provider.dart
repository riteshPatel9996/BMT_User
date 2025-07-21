import 'package:bookmytask/feature/profile/repository/profile_repository.dart';
import 'package:bookmytask/feature/task/models/faq_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final fetchProfileFAQWithSearchProvider = FutureProvider.family<List<FaqModel>, ({String key, String searchQuery})>((ref, params) async {
  final result = await ref.watch(profileRepositoryProvider).fetchFAQsByKeyWithSearch(params.key, params.searchQuery);
  return result.fold(
    (failure) {
      throw Exception(failure.message);
    },
    (faq) => faq,
  );
});



enum FaqCategory {
  accountRelated('account related'),
  gettingYourTaskDone('getting your task done'),
  paymentAndBilling('payment & billing'),
  clubMembership('club membership'),
  bmtAssurance('bmt assurance'),
  wallet('wallet'),
  referAndEarn('refer and earn');

  const FaqCategory(this.key);
  final String key;

  String get displayName {
    switch (this) {
      case FaqCategory.accountRelated:
        return 'Account related';
      case FaqCategory.gettingYourTaskDone:
        return 'Getting your task done';
      case FaqCategory.paymentAndBilling:
        return 'Payments & billing related';
      case FaqCategory.clubMembership:
        return 'Club membership';
      case FaqCategory.bmtAssurance:
        return 'BMT Assurance';
      case FaqCategory.wallet:
        return 'Wallet';
      case FaqCategory.referAndEarn:
        return 'Refer and earn';
    }
  }
}