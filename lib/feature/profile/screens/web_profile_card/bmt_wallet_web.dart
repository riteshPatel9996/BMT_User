import 'dart:ui';
import 'package:bookmytask/feature/profile/provider/fetch_profile_faq_provider.dart';
import 'package:bookmytask/feature/profile/provider/fetch_wallet_balance_provider.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/wallet_widget.dart';
import 'package:bookmytask/feature/profile/service/profile_service.dart';
import 'package:bookmytask/feature/profile/widgets/redeem_coupon_modal_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../core/constants/paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_theme.dart';
import '../../../../core/utility/design_utility.dart';

class BmtWalletWeb extends ConsumerStatefulWidget {
  final VoidCallback? onWalletTap;
  final VoidCallback? onReferEarnTap;
  
  const BmtWalletWeb({super.key, this.onWalletTap, this.onReferEarnTap});

  @override
  ConsumerState<BmtWalletWeb> createState() => _BmtWalletWebState();
}

class _BmtWalletWebState extends ConsumerState<BmtWalletWeb> {
  final TextEditingController _amountController = TextEditingController();
  double selectedAmount = 1000; // Default amount
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _amountController.text = selectedAmount.toInt().toString(); // Convert to int to remove .0
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    
    // Watch providers for real data with safe error handling
    final walletBalanceAsync = ref.watch(walletBalanceProvider);
    final faqWallet = ref.watch(fetchProfileFAQWithSearchProvider((
      key: 'wallet',
      searchQuery: '',
    )));

    // Safe wallet balance extraction
    String walletBalanceText = '₹0';
    bool isLoadingBalance = false;
    

    try {
      if (walletBalanceAsync.hasValue) {
        final wallet = walletBalanceAsync.value;
        if (wallet != null && wallet.balance != null) {
          walletBalanceText = '₹${wallet.balance!.toInt()}';
        }
      } else if (walletBalanceAsync.isLoading) {
        isLoadingBalance = true;
      } else {
        print('❌ Wallet balance has no value and is not loading');
      }
    } catch (e) {
      print('🔴 Error extracting wallet balance: $e');
      walletBalanceText = '₹0';
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          isMobile || isTablet ? verticalSpaceRegular : const SizedBox.shrink(),
          WalletScreenWidgets(
            onWalletTap: widget.onWalletTap,
            onReferEarnTap: widget.onReferEarnTap,
          ),
          verticalSpaceSemiLarge,
           isMobile || isTablet ? isMobileView(isMobile,isTablet, walletBalanceText, isLoadingBalance) :isDesktop(isMobile,isTablet, walletBalanceText, isLoadingBalance),
          verticalSpaceSemiLarge,
          TextField(
            controller: _amountController,
            style: appTextTheme.titleMedium?.copyWith(
          color: Colors.black,
                    ),
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              contentPadding: EdgeInsets.zero,
              suffixIcon: GestureDetector(
                onTap: _addMoneyToWallet,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14.0,vertical: 16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16,vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8)
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text("Add money",style: appTextTheme.labelMedium?.copyWith(color: Colors.white),),
                  ),
                ),
              ),
              prefixIcon: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SvgPicture.asset(
                  SvgPaths.rupeeIcon,
                  height: 25,
                  width: 25,
                  color: const Color(0xffCACACA),
                ),
              ),
              hintText: "1000",
              hintStyle: appTextTheme.titleMedium?.copyWith(
                color: const Color(0xff6A6A6A),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8), // More curved edges
                borderSide: const BorderSide(color: Color(0xFFCACACA)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFCACACA)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFCACACA)),
              ),
            ),
          ),
          verticalSpaceRegular,

          // Amount Buttons and Coupon Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Wrap(
                  
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildAmountButton('₹500', 500),
                    _buildAmountButton('₹1000', 1000, isSelected: true),
                    _buildAmountButton('₹2000', 2000),
                    _buildAmountButton('₹5000', 5000),
                  ],
                ),
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      'Got a sweet deal?',
                      style: appTextTheme.bodyMedium?.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => const RedeemCouponModalSheet(),
                      );
                    },
                    child: Text(
                      'Cash in your coupon now!',
                      style: appTextTheme.bodyMedium?.copyWith(
                        color: AppColors.primary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
verticalSpaceSemiLarge,
          // FAQ Section
          Text(
            'Frequently Asked Questions',
            style: appTextTheme.titleMedium
                ?.copyWith(
                fontSize:  isMobile ? 20:isTablet ? 22:24,
                color: const Color(0xff6A6A6A)),
          ),
          verticalSpaceMedium,
          faqWallet.when(
            data: (faqList) {
              if (faqList.isEmpty) {
                return const SizedBox.shrink();
              }

              return Column(
                children: [
                  ...faqList.asMap().entries.map((entry) {
                    final index = entry.key;
                    final faq = entry.value;
                    
                    return Column(
                      children: [
                        _buildFAQItem(
                          question: faq.question ?? "Question not available",
                          answer: faq.answer ?? "Answer not available",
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
            loading: () => const Center(
              child: CircularProgressIndicator(),
            ),
            error: (error, stack) => Text(
              "Error loading FAQs: ${error.toString()}",
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountButton(String amount, double value, {bool isSelected = false}) {
    final isCurrentlySelected = selectedAmount == value;
    return ElevatedButton(
      onPressed: () {
        _selectAmount(value);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isCurrentlySelected ? Colors.grey[300] : Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        side: BorderSide(
            color: isCurrentlySelected ? AppColors.secondary : const Color(0xffCACACA)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 24),
      ),
      child: Text(
        amount,
        style: appTextTheme.bodyMedium?.copyWith(color: AppColors.secondary),
      ),
    );
  }

  Widget _buildFAQItem({required String question, required String answer}) {
    return ExpansionTile(
      title: Text(
        question,
        style: appTextTheme.bodyMedium?.copyWith(
          color: const Color(0xff2A2A2A),
          fontWeight: FontWeight.w500,
        ),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Text(
            answer,
            style: appTextTheme.bodyMedium?.copyWith(
              color: const Color(0xff6A6A6A),
            ),
          ),
        ),
      ],
    );
  }

  void _selectAmount(double amount) {
    setState(() {
      selectedAmount = amount;
      _amountController.text = amount.toInt().toString(); // Convert to int to remove .0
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
    } catch (e) {
      print('🔴 Error in wallet top-up: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  isDesktop(bool isMobile ,bool isTablet, String walletBalanceText, bool isLoadingBalance){
    return Row(
      children: [
        Container(
          height: 92,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [
              Color(0xffFFBB00),
              Color(0xffFF9800),
            ]),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(vertical: 4,horizontal: 4),
                width: 56,
                height: 56,
                child: SvgPicture.asset(
                  SvgPaths.rupee,
                  height: isMobile
                      ? 44
                      : isTablet
                      ? 50
                      : 56,
                  width: isMobile
                      ? 44
                      : isTablet
                      ? 50
                      : 56,
                ),
              ),
              horizontalSpaceSmall,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Your wallet balance',
                    style: appTextTheme.titleSmall?.copyWith(
                        fontSize: isMobile
                            ? 12
                            : isTablet
                            ? 14
                            : 16,
                        color: Colors.white),
                  ),
                  // Dynamic wallet balance display
                  isLoadingBalance 
                    ? SizedBox(
                        width: isMobile ? 24 : isTablet ? 28 : 32,
                        height: isMobile ? 24 : isTablet ? 28 : 32,
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        walletBalanceText,
                        style: appTextTheme.titleLarge?.copyWith(
                          fontSize: isMobile
                              ? 24
                              : isTablet
                              ? 28
                              : 32,
                          color: Colors.white,
                        ),
                      ),
                ],
              ),
            ],
          ),
        ),
        horizontalSpaceRegular,
        Expanded(
          child: Container(
            height: 92,
            padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF61007D),
                  Color(0xFFB000E3),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SvgPicture.asset(
                        SvgPaths.bookMyTaskClubGroupIcon,
                        width: 115,
                      ),
                      verticalSpaceLessThanRegular,
                      Text(
                        "Join now",
                        style: appTextTheme.headlineSmall?.copyWith(
                            fontSize: isMobile ? 12 : 14,
                            color: Colors.white,
                            decoration: TextDecoration.underline),
                      ),
                    ],
                  ),
                  horizontalSpaceRegular,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "You <could> have saved",
                        style: appTextTheme.titleSmall?.copyWith(
                          color: Colors.white,
                          fontSize: isMobile
                              ? 12
                              : isTablet
                              ? 14
                              : 16,
                        ),
                      ),
                      Text(
                        "₹ 2,000",
                        style: appTextTheme.titleLarge?.copyWith(
                            fontSize: isMobile
                                ? 24
                                : isTablet
                                ? 28
                                : 32,
                            color: Colors.white),
                      ),
                    ],
                  ),
                  horizontalSpaceRegular,
                  const VerticalDivider(
                    color: Colors.white,
                    thickness: 1,
                  ),
                  horizontalSpaceRegular,
                  Flexible(
                    child:  ScrollConfiguration(
                      behavior: const ScrollBehavior().copyWith(
                        dragDevices: {
                          PointerDeviceKind.touch,
                          PointerDeviceKind.mouse,
                          PointerDeviceKind.trackpad,
                        },
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: List.generate(8, (index) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 10.0),
                              child: Container(
                                height: 60,
                                width: 60,
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.white),
                                  borderRadius: BorderRadius.circular(8),
                                  image: const DecorationImage(
                                    image: AssetImage(AppPaths.livingHome), // dynamic image list
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  isMobileView(bool isMobile ,bool isTablet, String walletBalanceText, bool isLoadingBalance){
    return Column(
      children: [
        Container(
          height: 92,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [
              Color(0xffFFBB00),
              Color(0xffFF9800),
            ]),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              SvgPicture.asset(
                SvgPaths.rupee,
                height: isMobile
                    ? 44
                    : isTablet
                    ? 50
                    : 56,
                width: isMobile
                    ? 44
                    : isTablet
                    ? 50
                    : 56,
              ),
              horizontalSpaceSmall,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Your wallet balance',
                    style: appTextTheme.titleSmall?.copyWith(
                        fontSize: isMobile
                            ? 12
                            : isTablet
                            ? 14
                            : 16,
                        color: Colors.white),
                  ),
                  // Dynamic wallet balance display
                  isLoadingBalance 
                    ? SizedBox(
                        width: isMobile ? 24 : isTablet ? 28 : 32,
                        height: isMobile ? 24 : isTablet ? 28 : 32,
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        walletBalanceText,
                        style: appTextTheme.titleLarge?.copyWith(
                          fontSize: isMobile
                              ? 24
                              : isTablet
                              ? 28
                              : 32,
                          color: Colors.white,
                        ),
                      ),
                ],
              ),
            ],
          ),
        ),
        verticalSpaceRegular,
        Container(
          height: 92,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF61007D),
                Color(0xFFB000E3),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SvgPicture.asset(
                      SvgPaths.bookMyTaskClubGroupIcon,
                      width: isMobile? 85 : isTablet ? 100: 115,
                    ),
                    Text(
                      "Join now",
                      style: appTextTheme.headlineSmall?.copyWith(
                          fontSize: isMobile ? 12 : 14,
                          color: Colors.white,
                          decoration: TextDecoration.underline),
                    ),
                  ],
                ),
                isMobile ? horizontalSpaceSmall: horizontalSpaceRegular,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "You <could> have saved",
                      style: appTextTheme.titleSmall?.copyWith(
                        color: Colors.white,
                        fontSize: isMobile
                            ? 12
                            : isTablet
                            ? 14
                            : 16,
                      ),
                    ),
                    Text(
                      "₹ 2,000",
                      style: appTextTheme.titleLarge?.copyWith(
                          fontSize: isMobile
                              ? 24
                              : isTablet
                              ? 28
                              : 32,
                          color: Colors.white),
                    ),
                  ],
                ),
                isMobile ? horizontalSpaceSmall: horizontalSpaceRegular,
                const VerticalDivider(
                  color: Colors.white,
                  thickness: 1,
                ),
                isMobile ? horizontalSpaceSmall: horizontalSpaceRegular,
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: List.generate(8, (index) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 10.0),
                          child: Container(
                            height: 60,
                            width: 60,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              image: const DecorationImage(
                                image: AssetImage(AppPaths.livingHome), // dynamic image list
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ],
    );
  }


}
