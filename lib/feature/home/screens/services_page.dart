import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/home/widgets/scrollable_services_widget.dart';
import 'package:bookmytask/feature/request_a_service/request_a_service_form.dart';
import 'package:bookmytask/feature/request_a_service/request_service_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import '../../../core/constants/paths.dart';
import '../../../core/provider/guest_login_provider.dart';
import '../../../core/router/app_router.gr.dart';

@RoutePage()
class ServicesPage extends ConsumerWidget {
  const ServicesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        actions: [
          Row(
            children: [
              Text(
                'Mumbai',
                style: appTextTheme.titleSmall?.copyWith(
                  fontSize: 14,
                  color: AppColors.greyColor2,
                  fontWeight: FontWeight.w400,
                ),
              ),
              horizontalSpaceSmall,
              SvgPicture.asset(
                SvgPaths.arrowDownIcon,
                height: 7,
                width: 12,
                color: AppColors.secondary,
              ),
            ],
          ),
          horizontalSpaceMedium,
          SvgPicture.asset(SvgPaths.searchGreyIcon),
          horizontalSpaceRegular,
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Expanded(
                child:
                    SingleChildScrollView(child: ScrollableServicesWidget())),
            SymmetricPadding.horizontal(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0XFFF2F2F2), width: 1),
                  gradient: const LinearGradient(colors: [
                    Color(0xffFFBB00),
                    Color(0xffFF9800),
                  ],),
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0xFFE9E9E9),
                      spreadRadius: 0,
                      blurRadius: 1,
                      offset: Offset(2, 2),
                    ),
                  ],
                ),
                child: TextButton(
                  onPressed: () {
                    if (AuthGuard.requireAuth(context, ref)) {
                      context.router.push(const RequestServiceRoute());
                    }
                  },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                    ),
                    foregroundColor: Colors.grey[800], // Text color
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: Text(
                    'Request a service',
                    style: appTextTheme.titleSmall?.copyWith(
                      color:Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            verticalSpaceRegular,
          ],
        ),
      ),
    );
  }
}
