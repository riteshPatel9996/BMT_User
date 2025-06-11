import 'package:bookmytask/feature/home/widgets/app_promotion.dart';
import 'package:flutter/material.dart';
import 'package:auto_route/annotations.dart';
import '../../../core/utility/design_utility.dart';
import '../../home/widgets/top_nav_bar_web.dart';
import '../../home/widgets/web_footer_section.dart';
import '../../profile/screens/web_profile_card/widgets/profile_sub_header_widget.dart';
import '../web_widgets/service_booking_body.dart';

@RoutePage()
class WebServiceBookingPage extends StatelessWidget {
  const WebServiceBookingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
        body: Column(
      children: [
        const TopNavBarWeb(),
        verticalSpaceMediumLarge,
        const ProfileSubHeaderCommon(),
        verticalSpaceMediumLarge,
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ServiceBookingBody(),
                verticalSpaceLarge100,
                verticalSpaceLarge200,
                const AppPromotion(),
                verticalSpaceLarge100,
                const WebFooterSection()
              ],
            ),
          ),
        ),
      ],
    ));
  }
}
