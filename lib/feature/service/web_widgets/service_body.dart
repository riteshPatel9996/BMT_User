import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/feature/task/screens/web/web_task_details_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';

class ServiceBody extends StatefulWidget {
  ServiceBody({required this.maxWidth, super.key});
  double maxWidth;

  @override
  State<ServiceBody> createState() => _ServiceBodyState();
}

class _ServiceBodyState extends State<ServiceBody> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth <= 600;
    final isTablet = screenWidth > 600 && screenWidth <= 900;

    double horizontalPadding;
    if (screenWidth > 1200) {
      horizontalPadding = screenWidth * 0.12;
    } else if (screenWidth > 900) {
      horizontalPadding = screenWidth * 0.08;
    } else if (screenWidth > 600) {
      horizontalPadding = screenWidth * 0.06;
    } else {
      horizontalPadding = screenWidth * 0.04;
    }

    return Center(
      child: Container(
        width: widget.maxWidth,
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        child: isMobile
            ? _buildMobileLayout()
            : isTablet
                ? _buildTabletLayout()
                : _buildDesktopLayout(),
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildNavItem(Icons.star_border, "Best Seller", 0),
              horizontalSpaceMedium,
              _buildNavItem(Icons.check_circle_outline, "Small Tasks", 1),
              horizontalSpaceMedium,
              _buildNavItem(Icons.checklist, "Big Tasks", 2),
              horizontalSpaceMedium,
              _buildNavItem(Icons.percent, "Best Deals", 3),
              horizontalSpaceMedium,
              _buildNavItem(Icons.home_outlined, "Home\nAutomation", 4),
            ],
          ),
        ),
        verticalSpaceMedium,
        _buildServiceSection(),
      ],
    );
  }

  Widget _buildTabletLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            _buildNavItem(Icons.star_border, "Best Seller", 0),
            verticalSpaceMedium,
            _buildNavItem(Icons.check_circle_outline, "Small Tasks", 1),
            verticalSpaceMedium,
            _buildNavItem(Icons.checklist, "Big Tasks", 2),
            verticalSpaceMedium,
            _buildNavItem(Icons.percent, "Best Deals", 3),
            verticalSpaceMedium,
            _buildNavItem(Icons.home_outlined, "Home\nAutomation", 4),
          ],
        ),
        horizontalSpaceMedium,
        Expanded(
          child: _buildServiceSection(),
        ),
      ],
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            _buildNavItem(Icons.star_border, "Best Seller", 0),
            verticalSpaceMedium,
            _buildNavItem(Icons.check_circle_outline, "Small Tasks", 1),
            verticalSpaceMedium,
            _buildNavItem(Icons.checklist, "Big Tasks", 2),
            verticalSpaceMedium,
            _buildNavItem(Icons.percent, "Best Deals", 3),
            verticalSpaceMedium,
            _buildNavItem(Icons.home_outlined, "Home\nAutomation", 4),
          ],
        ),
        horizontalSpaceMedium,
        Expanded(
          child: _buildServiceSection(),
        ),
      ],
    );
  }

  Widget _buildServiceSection() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth <= 600;
    final isTablet = screenWidth > 600 && screenWidth <= 900;

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                children: [
                  Row(
                    children: [
                      SvgPicture.asset(
                        SvgPaths.bookmarkIcon,
                        color: AppColors.primary,
                        height: isMobile ? 14 : 16,
                        width: isMobile ? 14 : 16,
                      ),
                      horizontalSpaceSmall,
                      Text(
                        "Bestseller",
                        style: (isMobile
                                ? appTextTheme.bodySmall
                                : appTextTheme.displaySmall)
                            ?.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                      horizontalSpaceSmall,
                      Expanded(
                        child: Container(
                          height: 1,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  verticalSpaceMedium,
                  _buildServiceCard(
                    title: "Electrical Service",
                    price: "250",
                    duration: "1 hour",
                    points: [
                      "Inspection & estimation of time & Spares for electrical work.",
                      "Electrical works of any kind like repairs, installation or new work.",
                      "Billed on actual hours utilised and basic consumables included.",
                    ],
                  ),
                  verticalSpaceMedium,
                  _buildServiceCard(
                    title: "Inspection Visit",
                    price: "150",
                    duration: "30 minutes",
                    points: [
                      "Inspection and consultation for electrical work.",
                      "Basic diagnostic of the work to be performed.",
                      "Estimation of time and spares required for the work.",
                    ],
                  ),
                  verticalSpaceMedium,
                  Row(
                    children: [
                      const Icon(
                        Icons.check,
                        color: AppColors.primary,
                        size: 16,
                      ),
                      horizontalSpaceSmall,
                      Text("Small Tasks",
                          style: appTextTheme.displaySmall?.copyWith(
                            color: AppColors.primary,
                          )),
                      horizontalSpaceSmall,
                      Expanded(
                        child: Container(
                          height: 1,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  verticalSpaceMedium,
                  _buildServiceCard(
                    title: "Inspection Visit",
                    price: "150",
                    duration: "30 minutes",
                    points: [
                      "Inspection and consultation for electrical work.",
                      "Basic diagnostic of the work to be performed.",
                      "Estimation of time and spares required for the work.",
                    ],
                  ),
                  verticalSpaceMedium,
                  Row(
                    children: [
                      const Icon(
                        Icons.done_all_rounded,
                        color: AppColors.primary,
                        size: 16,
                      ),
                      horizontalSpaceSmall,
                      Text("Big Tasks",
                          style: appTextTheme.displaySmall?.copyWith(
                            color: AppColors.primary,
                          )),
                      horizontalSpaceSmall,
                      Expanded(
                        child: Container(
                          height: 1,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  verticalSpaceMedium,
                  Align(
                    alignment: Alignment.topLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        "Flat 25% off",
                        style: appTextTheme.bodySmall?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  verticalSpaceSmall,
                  _buildServiceCard(
                    title: "Electrical Service",
                    price: "250",
                    duration: "1 hour",
                    points: [
                      "Inspection & estimation of time & Spares for electrical work.",
                      "Electrical works of any kind like repairs, installation or new work.",
                      "Billed on actual hours utilised and basic consumables included.",
                    ],
                  ),
                  verticalSpaceMedium,
                  Row(
                    children: [
                      const Icon(
                        Icons.percent,
                        color: AppColors.primary,
                        size: 16,
                      ),
                      horizontalSpaceSmall,
                      Text("Best Deals",
                          style: appTextTheme.displaySmall?.copyWith(
                            color: AppColors.primary,
                          )),
                      horizontalSpaceSmall,
                      Expanded(
                        child: Container(
                          height: 1,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  verticalSpaceMedium,
                  _buildServiceCard(
                    title: "Full Day Service",
                    price: "1500",
                    duration: "8 hours",
                    points: [
                      "Inspection & estimation of time & Spares for electrical work.",
                      "Electrical works of any kind like repairs, installation or new work.",
                      "Billed for 8 Hours of Service and basic consumables included.",
                    ],
                  ),
                ],
              ),
            ),
            if (!isMobile) ...[
              horizontalSpaceMedium,
              if (!isTablet)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Electrician in Mumbai",
                        style: appTextTheme.titleMedium?.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                      verticalSpaceMediumLarge,
                      Container(
                        height: 310,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          image: const DecorationImage(
                            fit: BoxFit.cover,
                            image: AssetImage(AppPaths.carPersonIcon),
                          ),
                        ),
                      ),
                      verticalSpaceLarge,
                      _bmtassurance(),
                      _clubcard(),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _clubcard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xff61007D),
            Color(0xffB000E3),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SvgPicture.asset(
                SvgPaths.bookMyTaskClubIcon,
                width: 182,
                height: 45,
              ),
              verticalSpaceSmall,
              Text(
                "Join now ",
                style: appTextTheme.headlineSmall?.copyWith(
                    decoration: TextDecoration.underline, color: Colors.white),
              ),
            ],
          ),
          horizontalSpaceRegular,
          Expanded(
            child: GridView.builder(
              shrinkWrap: true,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 8,
              ),
              itemCount: 4,
              itemBuilder: (context, index) {
                return Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: const DecorationImage(
                      image: AssetImage(
                        AppPaths.carPersonIcon,
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _bmtassurance() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.primary),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "BMT assurance",
                style: appTextTheme.bodyMedium?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              horizontalSpaceMedium,
              Expanded(
                child: Column(
                  children: [
                    _buildAssuranceRow(
                      icon: SvgPaths.eventAvailableIcon,
                      text1: '30 days service warranty*',
                    ),
                    verticalSpaceSmall,
                    _buildAssuranceRow(
                      icon: SvgPaths.secureBookingProcessIcon,
                      text1: 'Secure booking process',
                    ),
                    verticalSpaceSmall,
                    _buildAssuranceRow(
                      icon: SvgPaths.taskInsuranceIcon,
                      text1: 'Task insurance*',
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    _buildAssuranceRow(
                      icon: SvgPaths.currencyRupeeIcon,
                      text1: 'Transparent pricing',
                    ),
                    verticalSpaceSmall,
                    _buildAssuranceRow(
                      icon: SvgPaths.familyStarIcon,
                      text1: '100% task satisfaction',
                    ),
                    verticalSpaceSmall,
                    _buildAssuranceRow(
                      icon: SvgPaths.verifiedBySecurity,
                      text1: 'Verified by Securitas',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        verticalSpaceSmall,
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            "*Term and conditions apply",
            style: appTextTheme.bodySmall?.copyWith(
              color: AppColors.secondary,
              fontSize: 10,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAssuranceRow({
    required String icon,
    required String text1,
  }) {
    return Row(
      children: [
        SvgPicture.asset(
          icon,
          height: 20,
          width: 18,
        ),
        horizontalSpaceSmall,
        Expanded(
          child: Text(text1,
              style: appTextTheme.displaySmall
                  ?.copyWith(color: AppColors.secondary)),
        ),
      ],
    );
  }

  Widget _buildNavItem(IconData icon, String text, int index) {
    bool isSelected = selectedIndex == index;
    return Column(
      children: [
        InkWell(
          onTap: () {
            setState(() {
              selectedIndex = index;
            });
          },
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color:
                    isSelected ? Colors.transparent : const Color(0xffCACACA),
              ),
              color: isSelected ? const Color(0xffCACACA) : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : const Color(0xffCACACA),
                size: 24,
              ),
            ),
          ),
        ),
        verticalSpaceSmall,
        Text(
          text,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildServiceCard({
    required String title,
    required String price,
    required String duration,
    required List<String> points,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xffCACACA)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xffF2F2F2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              title,
              style: appTextTheme.titleMedium?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          verticalSpaceMedium,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                  image: const DecorationImage(
                    fit: BoxFit.cover,
                    image: AssetImage(
                      AppPaths.carPersonIcon,
                    ),
                  ),
                ),
              ),
              horizontalSpaceRegular,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ...points.map((point) => Column(
                          children: [
                            _buildServicePoint(point),
                            verticalSpaceSmall,
                          ],
                        )),
                    InkWell(
                      onTap: (){
                        Navigator.push(context, MaterialPageRoute(builder: (context)=> const WebTaskDetailsPage()));
                      },
                      child: Align(
                        alignment: Alignment.topRight,
                        child: Text(
                          "View details",
                          style: appTextTheme.titleSmall?.copyWith(
                              fontSize: 14,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.primary),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ],
          ),
          verticalSpaceRegular,
          const Divider(
            color: AppColors.secondary,
          ),
          verticalSpaceRegular,
          Row(
            children: [
              Text(
                "₹$price / $duration",
                style: appTextTheme.bodyMedium?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              const Spacer(),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    "Book now",
                    style: appTextTheme.bodyMedium?.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              horizontalSpaceSmall,
              Expanded(
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    "Add task",
                    style: appTextTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildServicePoint(String text) {
    return Row(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
              shape: BoxShape.circle, color: AppColors.secondary),
        ),
        horizontalSpaceSmall,
        Flexible(
          child: SelectableText(
            text,
            style: appTextTheme.headlineSmall
                ?.copyWith(color: AppColors.secondary),
          ),
        ),
      ],
    );
  }
}



