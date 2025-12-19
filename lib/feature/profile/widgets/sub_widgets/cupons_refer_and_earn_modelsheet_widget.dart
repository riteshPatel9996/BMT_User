
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/services/appsflyer_service.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/profile/repository/profile_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_contacts/flutter_contacts.dart';


// class RatingModalSheet extends StatelessWidget {
//
//   const RatingModalSheet({
//     super.key,
//   });
//
//   static Future<void> show(BuildContext context,) {
//     return showModalBottomSheet<void>(
//       context: context,
//       isScrollControlled: true,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(
//           top: Radius.circular(20),
//         ),
//       ),
//       builder: (BuildContext context) => const RatingModalSheet(),
//     );
//   }

  // static Future<void> couponCode(BuildContext context,) {
  //   return showModalBottomSheet<void>(
  //     context: context,
  //     isScrollControlled: true,
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(
  //         top: Radius.circular(20),
  //       ),
  //     ),
  //     builder: (BuildContext context) => Padding(
  //       padding: EdgeInsets.only(
  //         bottom: MediaQuery.of(context).viewInsets.bottom,
  //       ),
  //       child: const CouponCodeSheet(),
  //     ),
  //   );
  // }

  // static Future<void> successCouponCode(BuildContext context, {String couponCode = 'BMT200', double amount = 200}) {
  //   return showModalBottomSheet<void>(
  //     context: context,
  //     isScrollControlled: true,
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(
  //         top: Radius.circular(20),
  //       ),
  //     ),
  //     builder: (BuildContext context) => Padding(
  //       padding: EdgeInsets.only(
  //         bottom: MediaQuery.of(context).viewInsets.bottom,
  //       ),
  //       child: CouponSuccessSheet(
  //         couponCode: couponCode,
  //         amount: amount,
  //       ),
  //     ),
  //   );
  // }

  // static Future<void> referAndEarn(BuildContext context,) {
  //   return showModalBottomSheet<void>(
  //     context: context,
  //     isScrollControlled: true,
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(
  //         top: Radius.circular(20),
  //       ),
  //     ),
  //     builder: (BuildContext context) => Padding(
  //       padding: EdgeInsets.only(
  //         bottom: MediaQuery.of(context).viewInsets.bottom,
  //       ),
  //       child:  ReferAndEarnSheet(),
  //     ),
  //   );
  // }
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [],
//     );
//   }
// }


class ReferAndEarnSheet extends ConsumerStatefulWidget {
  const ReferAndEarnSheet({super.key});

  @override
  ConsumerState<ReferAndEarnSheet> createState() => _ReferAndEarnSheetState();
}

class _ReferAndEarnSheetState extends ConsumerState<ReferAndEarnSheet> {
  final TextEditingController _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickContact() async {
    try {
      if (!await FlutterContacts.requestPermission(readonly: true)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Contact permission denied')),
          );
        }
        return;
      }

      final contact = await FlutterContacts.openExternalPick();
      
      if (contact != null && contact.phones.isNotEmpty) {
        String phoneNumber = contact.phones.first.number;
        phoneNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
        
        if (phoneNumber.startsWith('+91')) {
          phoneNumber = phoneNumber.substring(3); 
        }
        if (phoneNumber.startsWith('0') && phoneNumber.length == 11) {
          phoneNumber = phoneNumber.substring(1);
        }
        
        _phoneController.text = phoneNumber;
        
        if (_formKey.currentState != null) {
          _formKey.currentState!.validate();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking contact: $e')),
        );
      }
    }
  }

  Future<void> _handleInvite() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final phoneNumber = _phoneController.text.trim();

    setState(() {
      _isLoading = true;
    });

    try {
      final referralCodeResult = await ref
          .read(profileRepositoryProvider)
          .generateReferralCode();

      await referralCodeResult.fold(
        (failure) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Failed to generate referral code: ${failure.message}'),
              ),
            );
          }
        },
        (referralCode) async {
          // Format: https://bookmytask.onelink.me/ay0F/0558u769?af_sub1=REFERRAL_CODE
          final referralUrl = AppsFlyerService.getShortReferralUrlForSms(referralCode);

          final smsResult = await ref
              .read(profileRepositoryProvider)
              .sendReferralSms(
                phone: phoneNumber,
                referralUrl: referralUrl,
              );

          smsResult.fold(
            (failure) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to send invitation: ${failure.message}'),
                  ),
                );
              }
            },
            (smsId) {
              // Track the referral share event
              AppsFlyerService.trackReferralShare(referralCode);

              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Invitation sent successfully!'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
          );
        },
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('An error occurred: ${e.toString()}'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Refer & earn',
                      style: appTextTheme.titleMedium,
                    ),
                    kIsWeb ? const SizedBox.shrink() : InkWell(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: const Icon(
                        Icons.cancel,
                        color: AppColors.secondary,
                        size: 30,
                      ),
                    ),
                  ],
                ),
                verticalSpaceMedium,
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  validator: (value) => AppUtils.phoneValidation(value),
                  decoration: InputDecoration(
                    suffixIcon: kIsWeb
                        ? null
                        : InkWell(
                            onTap: _pickContact,
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: SvgPicture.asset(SvgPaths.contacts),
                            ),
                          ),
                    prefixIcon: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.asset(
                            SvgPaths.partner,
                            color: const Color(0xffCACACA),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "+91",
                            style: appTextTheme.titleSmall
                                ?.copyWith(color: const Color(0xffCACACA)),
                          ),
                        ],
                      ),
                    ),
                    hintText: "Enter your friend's phone number",
                    hintStyle: appTextTheme.titleSmall?.copyWith(
                      color: const Color(0xff6A6A6A),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.red),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.red, width: 2),
                    ),
                    counterText: '',
                  ),
                ),
                verticalSpaceMedium,
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleInvite,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            "Invite!",
                            style: appTextTheme.bodyMedium?.copyWith(color: Colors.white),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


