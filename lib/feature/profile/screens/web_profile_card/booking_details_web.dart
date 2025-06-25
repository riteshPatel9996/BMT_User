import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/profile_sub_header_widget.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../home/widgets/top_nav_bar_web.dart';

class BookingDetailsWeb extends StatelessWidget {
  const BookingDetailsWeb({super.key});

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            children: [
              const TopNavBarWeb(),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      verticalSpaceSemiLarge,
                      const ProfileSubHeaderCommon(),
                      // BookingDetailsBody(
                      //   maxWidth: constraints.maxWidth,
                      // )
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

