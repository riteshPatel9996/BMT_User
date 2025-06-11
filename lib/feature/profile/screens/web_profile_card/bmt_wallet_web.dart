import 'dart:ui';

import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/faq_widget.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/wallet_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../core/constants/paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_theme.dart';
import '../../../../core/utility/design_utility.dart';

class BmtWalletWeb extends StatefulWidget {
  const BmtWalletWeb({super.key});

  @override
  State<BmtWalletWeb> createState() => _BmtWalletWebState();
}

class _BmtWalletWebState extends State<BmtWalletWeb> {
  final TextEditingController _amountController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          isMobile || isTablet ? verticalSpaceRegular : const SizedBox.shrink(),
          const WalletScreenWidgets(),
          verticalSpaceSemiLarge,
           isMobile || isTablet ? isMobileView(isMobile,isTablet) :isDesktop(isMobile,isTablet),
          verticalSpaceSemiLarge,
          TextField(
            style: appTextTheme.titleMedium?.copyWith(
          color: Colors.black,
                    ),
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              contentPadding: EdgeInsets.zero,
              suffixIcon: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14.0,vertical: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16,vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8)
                  ),
                  child:Text("Add money",style: appTextTheme.labelMedium?.copyWith(color: Colors.white),),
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
                    _buildAmountButton('₹500'),
                    _buildAmountButton('₹1000', isSelected: true),
                    _buildAmountButton('₹2000'),
                    _buildAmountButton('₹5000'),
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
          const FAQWidget(),
        ],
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
        side: BorderSide(
            color: isSelected ? AppColors.secondary : const Color(0xffCACACA)),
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

  isDesktop(bool isMobile ,bool isTablet){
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
                  Text(
                    '₹2,000',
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

  isMobileView(bool isMobile ,bool isTablet){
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
                  Text(
                    '₹2,000',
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
