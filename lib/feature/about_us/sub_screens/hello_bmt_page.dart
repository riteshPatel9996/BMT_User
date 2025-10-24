import 'package:auto_route/annotations.dart';
import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/feature/about_us/widgets/hello_bmt_body_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../../../core/constants/paths.dart';
import '../../../../../../core/theme/text_theme.dart';
import '../../../../../../core/utility/design_utility.dart';
import '../../../../../../core/widgets/symmetric_padding.dart';
import '../../../core/router/app_router.gr.dart';
import '../../task/widgets/cart_icon_with_count.dart';

@RoutePage()
class HelloBMTPage extends StatefulWidget {
  const HelloBMTPage({super.key});

  @override
  State<HelloBMTPage> createState() => _HelloBMTPageState();
}

class _HelloBMTPageState extends State<HelloBMTPage> {
  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return kIsWeb
        ? MobileHelloBMTBody(isTablet: isTablet,isMobile :isMobile)
        : Scaffold(
            body: SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(  horizontal: 16,),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      verticalSpaceMedium,
                      const CommonAppBar(title: 'Hello BMT!'),
                      verticalSpaceSmall,
                      MobileHelloBMTBody(isTablet: isTablet,isMobile: isMobile,)
                    ],
                  ),
                ),
              ),
            ),
          );
  }
}



class CommonAppBar extends StatelessWidget {
  const CommonAppBar({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: () => Navigator.pop(context),
          child: const Icon(
            size: 20,
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xff6A6A6A),
          ),
        ),
        horizontalSpaceTiny,
        Text(
          title,
          style: appTextTheme.titleSmall,
        ),
        const Spacer(),
        const CartIconWithCount(),
        horizontalSpaceSmall,
        InkWell(
          onTap: () {
            context.router.push(BottomNavBarRoute(currentIndex: 2));
          },
          child: const Icon(
            Icons.person_outline,
            color: AppColors.secondary,
          ),
        ),
      ],
    );
  }
  }