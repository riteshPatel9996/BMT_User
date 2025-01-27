import 'package:bookmytask/feature/auth/screens/otp_verification_page.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/faq_widget.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/wallet_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../core/constants/paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_theme.dart';
import '../../../../core/utility/design_utility.dart';

class BmtWalletWeb extends StatefulWidget {
  const BmtWalletWeb({required this.maxWidth, super.key});
  final double maxWidth;

  @override
  State<BmtWalletWeb> createState() => _BmtWalletWebState();
}

class _BmtWalletWebState extends State<BmtWalletWeb> {
  final TextEditingController _amountController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 768;
    final isMediumScreen = screenWidth >= 768 && screenWidth < 1024;

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isSmallScreen ? 16 : 24,
          vertical: isSmallScreen ? 16 : 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WalletScreenWidgets(maxWidth: widget.maxWidth),
            verticalSpaceSemiLarge,
            Row(
              children: [
                Container(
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
                      SvgPicture.asset(SvgPaths.rupee),
                      horizontalSpaceSmall,
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Your wallet balance',
                            style: appTextTheme.titleSmall
                                ?.copyWith(color: Colors.white),
                          ),
                          Text(
                            '₹2,000',
                            style: appTextTheme.titleLarge?.copyWith(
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
                    padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6A1B9A),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IntrinsicHeight(
                      child: Row(
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SvgPicture.asset(SvgPaths.bookMyTaskClubGroupIcon,width: 115,height: 30,),
                                  horizontalSpaceRegular,
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text("You <could> have saved",style:  appTextTheme.titleSmall
                                          ?.copyWith(color: Colors.white),),
                                      Text("₹ 2,000",style:  appTextTheme.titleLarge
                                          ?.copyWith(color: Colors.white),),
                                    ],
                                  )
                                ],
                              ),
                              Text(
                                "Join now",
                                style: appTextTheme.headlineSmall
                                    ?.copyWith(color: Colors.white,decoration: TextDecoration.underline),
                              ),

                            ],
                          ),
                          horizontalSpaceRegular,
                          const VerticalDivider(
                            color: Colors.white,
                            thickness: 1,
                          ),
                          horizontalSpaceRegular,
                          const Expanded(child: OtpInput())
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            verticalSpaceSemiLarge,

            // Amount Input Section
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isSmallScreen ? double.infinity : 800,
              ),
              child: TextField(
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  suffixIcon: Padding(
                    padding: const EdgeInsets.only(right: 25.0),
                    child: ElevatedButton(
                      onPressed: () {},
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Text("Add money"),
                      ),
                    ),
                  ),
                  prefixIcon: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: SvgPicture.asset(
                      SvgPaths.rupeeIcon,
                      height: 25,
                      width: 25,
                      color: const Color(0xffCACACA),
                    ),
                  ),
                  hintText: "1000",
                  hintStyle: appTextTheme.displayMedium?.copyWith(
                    color: const Color(0xff6A6A6A),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                  ),
                ),
              ),
            ),
            verticalSpaceRegular,

            // Amount Buttons and Coupon Section
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isSmallScreen ? double.infinity : 800,
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                runSpacing: 16,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildAmountButton('₹500'),
                      _buildAmountButton('₹1000', isSelected: true),
                      _buildAmountButton('₹2000'),
                      _buildAmountButton('₹5000'),
                    ],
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
                        onPressed: () {},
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
            ),
            const SizedBox(height: 32),

            // FAQ Section
            Text(
              'Frequently Asked Questions',
              style: appTextTheme.titleMedium?.copyWith(color: const Color(0xff6A6A6A)),
            ),
            const SizedBox(height: 16),
            const FAQWidget(),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountButton(String amount, {bool isSelected = false}) {
    return ElevatedButton(
      onPressed: () {
        // Add your button logic here
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? Colors.grey[300] : Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        side: BorderSide(color: isSelected ? AppColors.secondary : const Color(0xffCACACA)),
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

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }
}
