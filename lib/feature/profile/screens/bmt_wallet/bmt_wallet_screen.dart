import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/utility/common_bar_model_sheet.dart';
import 'package:bookmytask/feature/bmt_club/provider/user_details_provider.dart';
import 'package:bookmytask/feature/profile/provider/fetch_profile_faq_provider.dart';
import 'package:bookmytask/feature/profile/provider/fetch_wallet_balance_provider.dart';
import 'package:bookmytask/feature/profile/service/profile_service.dart';
import 'package:bookmytask/feature/profile/widgets/contact_details_widget.dart';
import 'package:bookmytask/feature/profile/widgets/redeem_coupon_modal_sheet.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../../core/widgets/symmetric_padding.dart';
import '../../widgets/wallet_card.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

@RoutePage()
class BmtWalletPage extends ConsumerStatefulWidget {
  const BmtWalletPage({super.key});

  @override
  ConsumerState<BmtWalletPage> createState() => _BmtWalletState();
}

class _BmtWalletState extends ConsumerState<BmtWalletPage> {
  int? expandedIndex;
  final TextEditingController _amountController = TextEditingController();
  final FocusNode _amountFocusNode = FocusNode();
  double selectedAmount = 1000; // Default amount
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _amountController.text =
        selectedAmount.toInt().toString();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _amountFocusNode.dispose();
    super.dispose();
  }

  void _dismissKeyboard() {
    FocusScope.of(context).unfocus();
  }

  void _selectAmount(double amount) {
    setState(() {
      selectedAmount = amount;
      _amountController.text =
          amount.toInt().toString();
    });
  }

  Future<void> _addMoneyToWallet() async {
    if (isLoading) return;

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid amount'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      await ref.read(profileServiceProvider).addMoneyToWallet(
            amount: amount,
            context: context,
          );

      // Clear the text field after successful payment initiation
      _amountController.clear();
      setState(() {
        selectedAmount = 0; // Reset selected amount
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final walletBalance = ref.watch(walletBalanceProvider);
    final userDetailsAsync = ref.watch(userDetailsProvider);
    final faqWallet = ref.watch(fetchProfileFAQWithSearchProvider((
      key: 'wallet',
      searchQuery: '',
    )));

    return GestureDetector(
      onTap: _dismissKeyboard,
      behavior: HitTestBehavior.opaque,
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: SymmetricPadding(
              vertical: 24,
              horizontal: 16,
              child:
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back_ios_new_rounded),
                  ),
                  Text(
                    "BMT Wallet",
                    style: appTextTheme.titleSmall,
                  ),
                ],
              ),
              verticalSpaceMedium,
              Row(
                children: [
                  Expanded(
                    child: userDetailsAsync.when(
                      data: (userDetails) => WalletCard(
                          onPressed: () {
                            context.router.push(const BmtClubRoute());
                          },
                          startColor: const Color(0xff61007D),
                          endColor: const Color(0xffB000E3),
                          subtitle:
                              "Savings ₹${(userDetails?.totalClubMembershipSavings ?? 0) == 0 ? '0' : userDetails?.totalClubMembershipSavings?.toStringAsFixed(1)}",
                          action: "Explore benefits",
                          icon: Icons.chevron_right,
                          isTrue: true,
                          isPrice: false,
                          isTitle: false),
                      loading: () => WalletCard(
                          onPressed: () {
                            context.router.push(const BmtClubRoute());
                          },
                          startColor: const Color(0xff61007D),
                          endColor: const Color(0xffB000E3),
                          subtitle: "Savings Loading...",
                          action: "Explore benefits",
                          icon: Icons.chevron_right,
                          isTrue: true,
                          isPrice: false,
                          isTitle: false),
                      error: (error, stackTrace) => WalletCard(
                          onPressed: () {
                            context.router.push(const BmtClubRoute());
                          },
                          startColor: const Color(0xff61007D),
                          endColor: const Color(0xffB000E3),
                          subtitle: "Savings ₹0",
                          action: "Explore benefits",
                          icon: Icons.chevron_right,
                          isTrue: true,
                          isPrice: false,
                          isTitle: false),
                    ),
                  ),
                  horizontalSpaceSmall,
                  Expanded(
                    child: userDetailsAsync.when(
                      data: (userDetails) => WalletCard(
                        onPressed: (){
                          context.router.push(const ReferAndEarnRoute());
                        },
                        startColor: const Color(0xffF2F2F2),
                        endColor: const Color(0xffF2F2F2),
                        title: "Earned via referrals",
                        subtitle:
                            "₹${(userDetails?.totalReferralEarnings ?? 0) == 0 ? '0' : userDetails?.totalReferralEarnings?.toStringAsFixed(1)}",
                        action: "Start earning",
                        icon: Icons.chevron_right,
                        isTrue: false,
                        isTitle: true,
                        isPrice: false,
                      ),
                      loading: () => WalletCard(
                        onPressed: (){
                          context.router.push(const ReferAndEarnRoute());
                        },
                        startColor: const Color(0xffF2F2F2),
                        endColor: const Color(0xffF2F2F2),
                        title: "Earned via referrals",
                        subtitle: "Loading...",
                        action: "Start earning",
                        icon: Icons.chevron_right,
                        isTrue: false,
                        isTitle: true,
                        isPrice: false,
                      ),
                      error: (error, stackTrace) => WalletCard(
                        onPressed: (){
                          context.router.push(const ReferAndEarnRoute());
                        },
                        startColor: const Color(0xffF2F2F2),
                        endColor: const Color(0xffF2F2F2),
                        title: "Earned via referrals",
                        subtitle: "₹0",
                        action: "Start earning",
                        icon: Icons.chevron_right,
                        isTrue: false,
                        isTitle: true,
                        isPrice: false,
                      ),
                    ),
                  ),
                ],
              ),
              verticalSpaceMedium,
              // Amount Input Section
              TextField(
                controller: _amountController,
                focusNode: _amountFocusNode,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _dismissKeyboard(),
                decoration: InputDecoration(
                  prefixIcon: const Icon(
                    Icons.currency_rupee,
                    color: Color(0XFFCACACA),
                  ),
                  hintText: '1000',
                  hintStyle: appTextTheme.titleSmall
                      ?.copyWith(color: const Color(0xff6A6A6A)),
                  suffixIcon: GestureDetector(
                    onTap: _addMoneyToWallet,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 13),
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
                              'Add money',
                              style: appTextTheme.headlineSmall
                                  ?.copyWith(color: Colors.white),
                            ),
                    ),
                  ),
                ),
              ),
              verticalSpaceRegular,
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAmountChip("₹200", 200),
                    _buildAmountChip("₹500", 500),
                    _buildAmountChip("₹1000", 1000),
                    _buildAmountChip("₹2000", 2000),
                  ],
                ),
              ),
              verticalSpaceRegular,
              Row(
                children: [
                  // Text(
                  //   "Got a sweet deal? ",
                  //   style: appTextTheme.titleSmall
                  //       ?.copyWith(color: Color(0xff6A6A6A)),
                  // ),
                  InkWell(
                    onTap: () {
                      CommonBarModelSheet.show(
                        context: context,
                        child: const RedeemCouponModalSheet(),
                      );
                    },
                    child: Text(
                      "Cash in your coupon now!",
                      style: appTextTheme.titleSmall?.copyWith(
                        color: AppColors.primary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
              verticalSpaceMedium,
              walletBalance.when(
                  data: (wallet) {
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: <Color>[
                          Color(0xffFFBB00),
                          Color(0xffFF9800),
                        ]),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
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
                              Text(
                                "₹${(wallet.balance ?? 0).toStringAsFixed(0)}",
                                style: appTextTheme.titleLarge?.copyWith(
                                    fontSize: kIsWeb ? 48 : 48.sp, color: Colors.white),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                  error: (er, st) => Text(er.toString()),
                  loading: () => CircularProgressIndicator()),
              verticalSpaceMedium,
              const ClubCard(),
              verticalSpaceMedium,
              // FAQ Section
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
              verticalSpaceMedium
            ]),
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildAmountChip(String amount, double amountValue) {
    final isSelected = selectedAmount == amountValue;
    return GestureDetector(
      onTap: () => _selectAmount(amountValue),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
        decoration: BoxDecoration(
          border: Border.all(
              color: isSelected ? AppColors.greyColor2 : AppColors.thirdColor),
          borderRadius: BorderRadius.circular(8),
          color: isSelected ? const Color(0xFFF2F2F2) : Colors.white,
        ),
        child: Text(
          amount,
          style: appTextTheme.titleSmall
              ?.copyWith(fontSize: kIsWeb ? 14 : 14.sp, color: Color(0xff6A6A6A)),
        ),
      ),
    );
  }
}

/// ExpandableSection widget for FAQ sections
class ExpandableSection extends StatelessWidget {
  final int index;
  final int? expandedIndex;
  final ValueChanged<int?> onToggle;
  final String title;
  final String expandedText;

  const ExpandableSection({
    Key? key,
    required this.index,
    required this.expandedIndex,
    required this.onToggle,
    required this.title,
    required this.expandedText,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isExpanded = expandedIndex == index;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => onToggle(isExpanded ? null : index),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: appTextTheme.headlineSmall?.copyWith(
                      color: const Color(0xff2A2A2A),
                    ),
                  ),
                ),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: const Color(0xff6A6A6A),
                ),
              ],
            ),
          ),
        ),
        if (isExpanded) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Text(
              expandedText,
              style: appTextTheme.headlineSmall?.copyWith(
                color: const Color(0xff6A6A6A),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
