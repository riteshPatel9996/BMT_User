import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/feature/home/widgets/discount_sercvices_widget.dart';
import 'package:bookmytask/feature/service/web_widgets/bmt_assurance.dart';
import 'package:bookmytask/feature/service/web_widgets/club_category_card.dart';
import 'package:bookmytask/feature/task/screens/web/web_task_details_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../home/widgets/app_promotion.dart';
import '../../task/widgets/task_category_filter.dart';

class ServiceBody extends StatefulWidget {
  ServiceBody({super.key});

  @override
  State<ServiceBody> createState() => _ServiceBodyState();
}

class _ServiceBodyState extends State<ServiceBody> {
  int selectedIndex = 0;

  final List<Map<String, dynamic>> bestSellerCard = [
    {
      "cardTitle": "Inspection Visit",
      "price": "₹150 / 30 minutes",
      "image": AppPaths.tableImg,
      "bulletPoints": [
        "Inspection & estimation of time & Spares for electrical work.",
        "Electrical works of any kind like repairs, installation or new work.",
        "Billed on actual hours utilised and basic consumables included."
      ],
    },
    {
      "cardTitle": "Minor Repair",
      "price": "₹200 / 45 minutes",
      "image": AppPaths.tableImg,
      "bulletPoints": [
        "Repair of switches, sockets, and minor fixtures.",
        "Quick troubleshooting and fixes.",
        "Includes basic consumables.",
      ],
    },
    {
      "cardTitle": "Fan Installation",
      "price": "₹250 / 1 hour",
      "image": AppPaths.tableImg,
      "bulletPoints": [
        "Installation of ceiling or wall fans.",
        "Wiring and mounting included.",
        "Safety check post-installation.",
      ],
    },
  ];
  final List<Map<String, dynamic>> smallTasksCards = [
    {
      "cardTitle": "Inspection Visit",
      "price": "₹150 / 30 minutes",
      "image": AppPaths.card,
      "bulletPoints": [
        "Inspection and consultation for electrical work.",
        "Basic diagnostic of the work to be performed.",
        "Estimation of time and spares required for the work.",
      ],
    },
    {
      "cardTitle": "Minor Repair",
      "price": "₹200 / 45 minutes",
      "image": AppPaths.card3x,
      "bulletPoints": [
        "Repair of switches, sockets, and minor fixtures.",
        "Quick troubleshooting and fixes.",
        "Includes basic consumables.",
      ],
    },
    {
      "cardTitle": "Fan Installation",
      "price": "₹250 / 1 hour",
      "image": AppPaths.card4x,
      "bulletPoints": [
        "Installation of ceiling or wall fans.",
        "Wiring and mounting included.",
        "Safety check post-installation.",
      ],
    },
  ];
  final List<Map<String, dynamic>> bigTasksCards = [
    {
      "cardTitle": "Inspection Visit",
      "price": "₹150 / 30 minutes",
      "image": AppPaths.card,
      "bulletPoints": [
        "Inspection and consultation for electrical work.",
        "Basic diagnostic of the work to be performed.",
        "Estimation of time and spares required for the work.",
      ],
    },
    {
      "cardTitle": "Minor Repair",
      "price": "₹200 / 45 minutes",
      "image": AppPaths.card3x,
      "bulletPoints": [
        "Repair of switches, sockets, and minor fixtures.",
        "Quick troubleshooting and fixes.",
        "Includes basic consumables.",
      ],
    },
    {
      "cardTitle": "Fan Installation",
      "price": "₹250 / 1 hour",
      "image": AppPaths.card4x,
      "bulletPoints": [
        "Installation of ceiling or wall fans.",
        "Wiring and mounting included.",
        "Safety check post-installation.",
      ],
    },
  ];
  final List<Map<String, dynamic>> bestDealCards = [
    {
      "cardTitle": "Inspection Visit",
      "price": "₹150 / 30 minutes",
      "image": AppPaths.card,
      "bulletPoints": [
        "Inspection and consultation for electrical work.",
        "Basic diagnostic of the work to be performed.",
        "Estimation of time and spares required for the work.",
      ],
    },
    {
      "cardTitle": "Minor Repair",
      "price": "₹200 / 45 minutes",
      "image": AppPaths.card3x,
      "bulletPoints": [
        "Repair of switches, sockets, and minor fixtures.",
        "Quick troubleshooting and fixes.",
        "Includes basic consumables.",
      ],
    },
    {
      "cardTitle": "Fan Installation",
      "price": "₹250 / 1 hour",
      "image": AppPaths.card4x,
      "bulletPoints": [
        "Installation of ceiling or wall fans.",
        "Wiring and mounting included.",
        "Safety check post-installation.",
      ],
    },
  ];
  final List<Map<String, dynamic>> homeAuthenticCards = [
    {
      "cardTitle": "Inspection Visit",
      "price": "Free Demo",
      "image": AppPaths.card,
      "bulletPoints": [
        "Transform your Home with our Ultimate Home Automation Solution.",
        "Experience smart living without any additional wiring or modification.",
        "Free Application & 5 years Warranty - Life full of convenience & Comfort."
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final screenWidth = MediaQuery.of(context).size.width;

    return isTablet
        ? _buildTabletLayout()
        : _buildDesktopLayout(isMobile, isTablet);
  }

  Widget _buildTabletLayout() {
    return Column(
      children: [
        const TaskCategoryFilterWidget(),
        verticalSpaceRegular,
        _buildServiceSection(),
      ],
    );
  }

  Widget _buildDesktopLayout(bool isMobile, bool isTablet) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
              horizontal: isMobile
                  ? 16
                  : isTablet
                      ? 0
                      : 121),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Column(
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
              ),
              horizontalSpaceMedium,
              Expanded(
                child: _buildServiceSection(),
              ),
            ],
          ),
        ),
        verticalSpaceLarge120,
        Align(
          alignment: Alignment.center,
          child: Text(
            "Looking for Something Else?",
            textAlign: TextAlign.center,
            style: appTextTheme.titleLarge?.copyWith(fontSize: 32),
          ),
        ),
        verticalSpaceMediumLarge,
        Padding(
          padding: EdgeInsets.symmetric(
              horizontal: isMobile
                  ? 16
                  : isTablet
                  ? 0
                  : 121),
          child: const DiscountServicesWidget(),
        ),
        verticalSpaceLarge120,
        const AppPromotion(),
        verticalSpaceLarge120,
      ],
    );
  }

  Widget _buildServiceSection() {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final screenWidth = MediaQuery.of(context).size.width;

    // Get the appropriate list based on selected index
    List<Map<String, dynamic>> selectedCards;
    String navTitle = "";

    switch (selectedIndex) {
      case 0:
        selectedCards = bestSellerCard;
        navTitle = "Best Seller";
        break;
      case 1:
        selectedCards = smallTasksCards;
        navTitle = "Small Tasks";
        break;
      case 2:
        selectedCards = bigTasksCards;
        navTitle = "Big Tasks";
        break;
      case 3:
        selectedCards = bestDealCards;
        navTitle = "Best Deals";
        break;
      case 4:
        selectedCards =
            homeAuthenticCards; // Fallback to bestSeller for Home Automation
        navTitle = "Home Automation";
        break;
      default:
        selectedCards = bestSellerCard;
        navTitle = "Best Seller";
    }

    return Row(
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
                    height: 16,
                    width: 16,
                  ),
                  horizontalSpaceTiny,
                  Text(
                    navTitle,
                    style: (appTextTheme.displaySmall)?.copyWith(
                      fontSize: 12,
                      color: AppColors.primary,
                    ),
                  ),
                  horizontalSpaceSmall,
                  const Expanded(
                      child: Padding(
                    padding: EdgeInsets.only(top: 8.0, bottom: 8),
                    child: Divider(
                      color: AppColors.primary,
                    ),
                  )),
                ],
              ),
              verticalSpaceMedium,
              // Build cards for the selected category
              ...selectedCards
                  .map((cardData) => Column(
                        children: [
                          _buildServiceCardWithTitle(cardData),
                          verticalSpaceMedium,
                        ],
                      ))
                  .toList(),
            ],
          ),
        ),
        horizontalSpaceMedium,
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Electrician in Mumbai",
                style: appTextTheme.titleMedium?.copyWith(
                  fontSize: 24,
                  color: AppColors.primary,
                ),
              ),
              verticalSpaceMediumLarge,
              Container(
                height: 307,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  image: const DecorationImage(
                    fit: BoxFit.cover,
                    image: AssetImage(AppPaths.carPersonIcon),
                  ),
                ),
              ),
              verticalSpaceMedium,
              const BmTaskAssuranceCardWeb(),
              verticalSpaceMedium,
              const ClubCardCategory(),
            ],
          ),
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
              padding: const EdgeInsets.all(8),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : const Color(0xff6A6A6A),
                size: 24,
              ),
            ),
          ),
        ),
        verticalSpaceSmall,
        Text(
          text,
          style: appTextTheme.displaySmall
              ?.copyWith(color: const Color(0xff6A6A6A)),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildServiceCardWithTitle(Map<String, dynamic> data) {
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
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              data["cardTitle"] ?? '',
              style: appTextTheme.bodyMedium
                  ?.copyWith(color: AppColors.primary, fontSize: 18),
            ),
          ),
          verticalSpaceRegular,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                  image: DecorationImage(
                    fit: BoxFit.cover,
                    image: AssetImage(
                      data["image"],
                    ),
                  ),
                ),
              ),
              horizontalSpaceRegular,
              Expanded(
                  child: Column(
                children: [
                  _buildServicePoint(data["bulletPoints"]),
                  verticalSpaceSmall,
                  Align(
                    alignment: Alignment.bottomRight,
                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    const WebTaskDetailsPage()));
                      },
                      child: Text(
                        "View details",
                        style: appTextTheme.titleSmall?.copyWith(
                            fontSize: 14, decoration: TextDecoration.underline),
                      ),
                    ),
                  )
                ],
              )),
            ],
          ),
          verticalSpaceRegular,
          const Divider(
            height: 0,
            color: AppColors.secondary,
          ),
          verticalSpaceRegular,
          Row(
            children: [
              Flexible(
                child: Text(
                  data["price"] ?? '',
                  style: appTextTheme.bodyMedium?.copyWith(
                    fontSize: 18,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const Spacer(),
              horizontalSpaceSmall,
              InkWell(
                onTap: () {
                  context.router.push(WebServiceBookingRoute());
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                      border: Border.all(
                        color: AppColors.primary,
                      ),
                      borderRadius: BorderRadius.circular(8)),
                  child: Text(
                    "Book now",
                    style: appTextTheme.labelMedium?.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              horizontalSpaceSmall,
              InkWell(
                onTap: () {
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8)),
                  child: Text(
                    "Add task",
                    style: appTextTheme.labelMedium?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              )
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildServicePoint(List<String> points) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: points.map((point) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 6), // align bullet vertically
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SelectableText(
                point,
                style: appTextTheme.headlineSmall?.copyWith(
                  fontSize: 14,
                  color: AppColors.secondary,
                ),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }
}
