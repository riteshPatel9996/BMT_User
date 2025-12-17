import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/wallet_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../core/constants/paths.dart';
import '../../../../core/theme/text_theme.dart';
import '../../../../core/utility/design_utility.dart';
import '../../../../core/services/appsflyer_service.dart';
import '../../../../core/widgets/common_faq_widget.dart';
import '../../../../core/widgets/common_success_widget.dart';
import '../../provider/fetch_profile_faq_provider.dart';
import '../../repository/profile_repository.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ReferAndEarnWeb extends ConsumerStatefulWidget {
  final VoidCallback? onWalletTap;
  final VoidCallback? onReferEarnTap;
  
  const ReferAndEarnWeb({super.key, this.onWalletTap, this.onReferEarnTap});

  @override
  ConsumerState<ReferAndEarnWeb> createState() => _ReferAndEarnWebState();
}

class _ReferAndEarnWebState extends ConsumerState<ReferAndEarnWeb> {
  final TextEditingController _phoneController = TextEditingController();
  int? expandedIndex;
  bool _isInviting = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  // Handle invite button tap
  void _handleInvite() async {
    final phoneNumber = _phoneController.text.trim();
    
    if (phoneNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a phone number'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validate phone number format
    if (!RegExp(r'^[0-9]{10}$').hasMatch(phoneNumber)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid 10-digit phone number'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isInviting = true;
    });

    try {
      // Step 1: Generate referral code from API
      final referralCodeResult = await ref
          .read(profileRepositoryProvider)
          .generateReferralCode();

      await referralCodeResult.fold(
        (failure) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Failed to generate referral code: ${failure.message}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        (referralCode) async {
          // Format: https://bookmytask.onelink.me/ay0F/0558u769?af_sub1=REFERRAL_CODE
          final referralUrl = AppsFlyerService.getShortReferralUrlForSms(referralCode);

          // Step 3: Send referral SMS via API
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
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            (smsId) {
              // Track the referral share event
              AppsFlyerService.trackReferralShare(referralCode);

              if (mounted) {
                // Clear the input
                _phoneController.clear();
                // Show success dialog
                showDialog(
                  context: context,
                  builder: (context) => SizedBox(
                    child: CommonSuccessWidget(
                      successText: "Your invitation has been sent successfully!",
                    ),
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
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isInviting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final faqWallet = ref.watch(fetchProfileFAQWithSearchProvider((
    key: 'refer and earn',
    searchQuery: '',
    )));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        isMobile || isTablet ? verticalSpaceRegular : const SizedBox.shrink(),
          WalletScreenWidgets(
            onWalletTap: widget.onWalletTap,
            onReferEarnTap: widget.onReferEarnTap,
          ),
        verticalSpaceSemiLarge,
        isMobile
            ? isMobileView(isMobile)
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      width: 432,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: <Color>[
                          Color(0xffFFBB00),
                          Color(0xffFF9800),
                        ]),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              SvgPicture.asset(SvgPaths.rupee),
                              horizontalSpaceRegular,
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Earned through referrals",
                                      style: appTextTheme.titleSmall
                                          ?.copyWith(color: Colors.white),
                                    ),
                                    Text(
                                      "₹ 0",
                                      style: appTextTheme.titleLarge?.copyWith(
                                          fontSize: kIsWeb ? 48 : 48.sp, color: Colors.white),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          verticalSpaceRegular,
                          const Divider(
                            color: Colors.white,
                            thickness: 1,
                            height: 0,
                          ),
                          verticalSpaceSmall,
                          Text(
                            "Cash in every time you bring a buddy to our task master tribe. Use your earnings for any service booking!",
                            style: appTextTheme.bodySmall
                                ?.copyWith(color: Colors.white),
                          )
                        ],
                      ),
                    ),
                  ),
                  horizontalSpaceMedium,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "It's like free money!",
                          style: appTextTheme.titleMedium,
                        ),
                        verticalSpaceMedium,
                        _buildBenefitRow(
                          "Earn ₹50 cashback when a friend orders with your code!",
                        ),
                        _buildDivider(),
                        _buildBenefitRow(
                          "They get ₹100 off + a free DIY kit on their first order",
                        ),
                        _buildDivider(),
                        _buildBenefitRow(
                          "Bag upto ₹2500 on your first 25 successful referrals!",
                        ),

                        verticalSpaceMedium,
                        // Phone Input Field
                      ],
                    ),
                  ),
                ],
              ),
        verticalSpaceMedium,
        TextField(
          style: appTextTheme.displayMedium?.copyWith(
            color: Colors.black,
          ),
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          enabled: !_isInviting,
          decoration: InputDecoration(
            suffixIcon: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 20),
              child: _isInviting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xffFF9800)),
                      ),
                    )
                  : GestureDetector(
                      onTap: _handleInvite,
                      child: Text(
                        "Invite",
                        style: appTextTheme.titleMedium
                            ?.copyWith(
                              decoration: TextDecoration.underline,
                              color: const Color(0xffFF9800),
                            ),
                      ),
                    ),
            ),
            prefixIcon: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    SvgPaths.partner,
                    height: 32,
                    width: 32,
                    color: const Color(0xffCACACA),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "+91",
                    style: appTextTheme.titleMedium
                        ?.copyWith(color: const Color(0xffCACACA)),
                  ),
                ],
              ),
            ),
            hintText: "Enter your friend's phone number",
            hintStyle: appTextTheme.displayMedium?.copyWith(
              fontSize: isMobile
                  ? 18
                  : isTablet
                      ? 22
                      : 24,
              color: const Color(0xff6A6A6A),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
            ),
          ),
        ),
        verticalSpaceLarge,
        faqWallet.when(
          data: (faqList) {
            return CommonFaqWidget(
              faqList: faqList,
              title: 'Frequently Asked Questions',
              titleStyle: appTextTheme.titleMedium?.copyWith(
                fontSize: isMobile ? 20 : isTablet ? 22 : 24,
                color: const Color(0xff6A6A6A),
              ),
              useExpansionTile: true,
              dividerColor: const Color(0xffCACACA),
              dividerThickness: 1.0,
            );
          },
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (error, stack) => Text(
            "Error loading FAQs: ${error.toString()}",
            style: const TextStyle(color: Colors.red),
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return  Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 12.0, top: 4, bottom: 4),
          child: Text(
            "|",
            style: TextStyle(fontSize: kIsWeb ? 10 : 10.sp, color: Color(0xffFF9800)),
          ),
        ),
        SizedBox(
          width: 20,
        ),
        Expanded(
          child: Divider(
            height: 0,
            color: Color(0xffCACACA),
            thickness: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildBenefitRow(String text) {
    return Row(
      children: [
        Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              border: Border.all(width: 1, color: const Color(0xffFF9800)),
              shape: BoxShape.circle,
            ),
            child: SvgPicture.asset(
              SvgPaths.logo,
              height: 12,
              width: 12,
              color: const Color(0xffFF9800),
            )),
        horizontalSpaceSmall,
        Expanded(
          child: Text(
            text,
            style: appTextTheme.headlineSmall?.copyWith(
              color: const Color(0xff6A6A6A),
            ),
          ),
        ),
      ],
    );
  }

  isMobileView(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 432,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: <Color>[
              Color(0xffFFBB00),
              Color(0xffFF9800),
            ]),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  SvgPicture.asset(SvgPaths.rupee),
                  horizontalSpaceRegular,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Earned through referrals",
                          style: appTextTheme.titleSmall
                              ?.copyWith(color: Colors.white),
                        ),
                        Text(
                          "₹ 0",
                          style: appTextTheme.titleLarge
                              ?.copyWith(fontSize: kIsWeb ? 48 : 48.sp, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              verticalSpaceRegular,
              const Divider(
                color: Colors.white,
                thickness: 1,
                height: 0,
              ),
              verticalSpaceSmall,
              Text(
                "Cash in every time you bring a buddy to our task master tribe. Use your earnings for any service booking!",
                style: appTextTheme.bodySmall?.copyWith(color: Colors.white),
              )
            ],
          ),
        ),
        verticalSpaceRegular,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "It's like free money!",
              style: appTextTheme.titleMedium,
            ),
            verticalSpaceMedium,
            _buildBenefitRow(
              "Earn ₹50 cashback when a friend orders with your code!",
            ),
            _buildDivider(),
            _buildBenefitRow(
              "They get ₹100 off + a free DIY kit on their first order",
            ),
            _buildDivider(),
            _buildBenefitRow(
              "Bag upto ₹2500 on your first 25 successful referrals!",
            ),
            verticalSpaceMedium,
            // Phone Input Field
          ],
        ),
      ],
    );
  }
}
