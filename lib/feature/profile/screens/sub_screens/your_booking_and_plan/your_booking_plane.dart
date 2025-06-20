import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/profile/provider/get_user_package_bookings_provider.dart';
import 'package:bookmytask/feature/profile/screens/sub_screens/book_package_services.dart';
import 'package:bookmytask/feature/profile/screens/sub_screens/your_booking_and_plan/plan_details.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/booking_list_widget.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/plan_list_widget.dart';
import 'package:bookmytask/feature/task/providers/fetch_booking_confirmed.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/dialogs/rating_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/widgets/symmetric_padding.dart';
import '../../../../home/providers/categories_provider.dart';
import '../../../widgets/booking_card.dart';
import '../../../widgets/wallet_card.dart';
import '../../../widgets/plan_card.dart';
import '../../../widgets/rating_modal_sheet.dart';
import '../../../widgets/wallet_card_section_widget.dart';

@RoutePage()
class YourBookingPlanePage extends StatefulWidget {
  const YourBookingPlanePage({super.key});

  @override
  State<YourBookingPlanePage> createState() => _YourBookingPlaneState();
}

class _YourBookingPlaneState extends State<YourBookingPlanePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SymmetricPadding(
          vertical: 24,
          horizontal: 16,
          child: Column(
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 16,
                      color: AppColors.secondary,
                    ),
                  ),
                  horizontalSpaceTiny,
                  Text(
                    "Your bookings & plans",
                    style: appTextTheme.titleSmall,
                  ),
                ],
              ),
              verticalSpaceMedium,
              const WalletCardSectionWidget(showRow: false,),
              verticalSpaceMedium,
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: TabBar(
                      controller: _tabController,
                      tabs: const [
                        Tab(text: 'Bookings'),
                        Tab(text: 'Plans'),
                      ],
                      labelColor: AppColors.primary,
                      unselectedLabelColor: const Color(0xFF6A6A6A),
                      indicator: BoxDecoration(
                        color: const Color(0xFFDFC9E4),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      indicatorSize: TabBarIndicatorSize.tab,
                      dividerColor: Colors.transparent,
                      labelStyle: appTextTheme.labelMedium,
                      unselectedLabelStyle: appTextTheme.labelMedium),
                ),
              ),
              verticalSpaceMedium,
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: const [
                    BookingsList(),
                    PlansList(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}