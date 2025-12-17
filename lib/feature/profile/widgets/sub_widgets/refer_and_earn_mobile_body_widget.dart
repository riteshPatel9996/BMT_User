import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/common_bar_model_sheet.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/profile/provider/fetch_wallet_balance_provider.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/cupons_refer_and_earn_modelsheet_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/common_faq_widget.dart';
import '../../provider/fetch_profile_faq_provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ReferAndEarnMobileBody extends ConsumerStatefulWidget {
  const ReferAndEarnMobileBody({super.key});

  @override
  ConsumerState<ReferAndEarnMobileBody> createState() =>
      _ReferAndEarnMobileBodyState();
}

class _ReferAndEarnMobileBodyState
    extends ConsumerState<ReferAndEarnMobileBody> {
  int? expandedIndex;

  @override
  Widget build(BuildContext context) {
    final walletBalanceAsync = ref.watch(walletBalanceProvider);
    final faqWallet = ref.watch(fetchProfileFAQWithSearchProvider((
    key: 'refer and earn',
    searchQuery: '',
    )));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () {
            CommonBarModelSheet.show(
              context: context,
              child: const ReferAndEarnSheet(),
            );
            // RatingModalSheet.referAndEarn(context);
          },
          child: Container(
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xffCACACA))),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  SvgPicture.asset(
                    SvgPaths.partner,
                    color: const Color(0xffCACACA),
                  ),
                  horizontalSpaceSmall,
                  Text(
                    "+91",
                    style: appTextTheme.titleSmall
                        ?.copyWith(color: const Color(0xffCACACA)),
                  ),
                  horizontalSpaceSmall,
                  Expanded(
                    child: Text("Enter your friend's phone number",
                        style: appTextTheme.titleSmall
                            ?.copyWith(color: AppColors.secondary)),
                  ),
                ],
              ),
            ),
          ),
        ),
        verticalSpaceMedium,
        Text(
          "It's like free money!",
          style: appTextTheme.titleMedium,
        ),
        verticalSpaceMedium,
        _buildBenefitRow(
          "Earn ₹50 cashback when a friend orders with your code!",
        ),
        verticalSpaceTiny,
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
             Padding(
              padding: EdgeInsets.only(left: 15.0),
              child: Text(
                "|",
                style: TextStyle(fontSize: kIsWeb ? 20 : 20.sp, color: Color(0xffFF9800)),
              ),
            ),
            horizontalSpaceMedium,
            Expanded(
              child: SizedBox(
                width: MediaQuery.of(context).size.width * .8,
                child: const Divider(
                  color: AppColors.greyColor2,
                  thickness: 1,
                  height: 0,
                ),
              ),
            ),
          ],
        ),
        verticalSpaceTiny,
        _buildBenefitRow(
          "They get ₹100 off + a free DIY kit on their first order",
        ),
        verticalSpaceTiny,
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
             Padding(
              padding: EdgeInsets.only(left: 15.0),
              child: Text(
                "|",
                style: TextStyle(fontSize: kIsWeb ? 20 : 20.sp, color: Color(0xffFF9800)),
              ),
            ),
            horizontalSpaceMedium,
            Expanded(
              child: SizedBox(
                width: MediaQuery.of(context).size.width * .8,
                child: const Divider(
                  height: 0,
                  color: AppColors.greyColor2,
                  thickness: 1,
                ),
              ),
            ),
          ],
        ),
        verticalSpaceTiny,
        _buildBenefitRow(
          "Bag upto ₹2500 on your first 25 successful referrals!",
        ),
        verticalSpaceMedium,
        Container(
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Your wallet balance",
                        style: appTextTheme.titleSmall
                            ?.copyWith(color: Colors.white),
                      ),
                      walletBalanceAsync.when(
                          data: (wallet) {
                            return Text(
                              "₹${(wallet.balance ?? 0) == 0 ? '0' : wallet.balance?.toStringAsFixed(1)}",
                              style: appTextTheme.titleLarge
                                  ?.copyWith(fontSize: kIsWeb ? 48 : 48.sp, color: Colors.white),
                            );
                          },
                          error: (er, st) => Text(
                              "Wallet balance not coming ${er.toString()}"),
                          loading: () => Text(
                                'Getting balance....',
                                style: appTextTheme.headlineSmall
                                    ?.copyWith(color: Colors.white),
                              )),
                    ],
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
        verticalSpaceMedium,
        faqWallet.when(
            data: (faqList) {
              if (faqList.isEmpty) {
                return const SizedBox.shrink();
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Frequently Asked Questions",
                    style: appTextTheme.bodyMedium?.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  verticalSpaceMedium,
                  ...faqList.asMap().entries.map((entry) {
                    final index = entry.key;
                    final faq = entry.value;

                    return Column(
                      children: [
                        ExpandableSection(
                          index: index,
                          expandedIndex: expandedIndex,
                          onToggle: (newIndex) {
                            setState(() {
                              expandedIndex = newIndex;
                            });
                          },
                          title: faq.question ?? "Question not available",
                          expandedText:
                          faq.answer ?? "Answer not available",
                        ),
                        if (index < faqList.length - 1)
                          const Divider(
                            color: Color(0xffCACACA),
                            thickness: 1,
                          ),
                      ],
                    );
                  }).toList(),
                ],
              );
            },
            error: (er, st) => Text(er.toString()),
            loading: () => const CircularProgressIndicator()),
      ],
    );
  }

  Widget _buildBenefitRow(String text) {
    return Row(
      children: [
        Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(width: 1, color: Color(0xffFF9800)),
              shape: BoxShape.circle,
            ),
            child: SvgPicture.asset(
              SvgPaths.logo,
              color: Color(0xffFF9800),
            )),
        horizontalSpaceSmall,
        Expanded(
          child: Text(
            text,
            style: appTextTheme.headlineSmall?.copyWith(
              color: const Color(0xff6A6A6A),
              fontWeight: FontWeight.w500,
              fontSize: kIsWeb ? 16 : 16.sp,
            ),
          ),
        ),
      ],
    );
  }
}
