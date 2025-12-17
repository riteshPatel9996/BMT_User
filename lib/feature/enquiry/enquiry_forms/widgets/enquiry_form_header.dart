import 'package:bookmytask/core/extensions/string.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EnquiryFormHeader extends StatelessWidget {
  const EnquiryFormHeader({
    super.key,
    required this.serviceName,
    required this.serviceDescription,
    required this.scrollController,
    required this.child,
  });

  final String serviceName;
  final String serviceDescription;
  final ScrollController scrollController;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(MOBILE);

    final withoutExpanded = isMobile || isTablet;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          (kIsWeb && !withoutExpanded)
              ? Flexible(
                  child: _FormHeaderContent(
                    scrollController: scrollController,
                    serviceName: serviceName,
                    serviceDescription: serviceDescription,
                    child: child,
                  ),
                )
              : _FormHeaderContent(
                  scrollController: scrollController,
                  serviceName: serviceName,
                  serviceDescription: serviceDescription,
                  child: child,
                ),
        ],
      ),
    );
  }
}

class _FormHeaderContent extends StatelessWidget {
  const _FormHeaderContent({
    super.key,
    required this.scrollController,
    required this.serviceName,
    required this.serviceDescription,
    required this.child,
  });

  final ScrollController scrollController;
  final String serviceName;
  final String serviceDescription;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: scrollController,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          verticalSpaceSmall,
          Text(
            serviceName.toTitleCase(),
            style: appTextTheme.titleMedium
                ?.copyWith(color: AppColors.secondary, fontSize: kIsWeb ? 22 : 22.sp),
          ),
          verticalSpaceMoreThanRegular,
          Text(
            serviceDescription,
            style: appTextTheme.bodySmall?.copyWith(
              color: AppColors.secondary,
              fontSize: kIsWeb ? 12 : 12.sp,
            ),
          ),
          verticalSpaceMoreThanRegular,
          child,
        ],
      ),
    );
  }
}
