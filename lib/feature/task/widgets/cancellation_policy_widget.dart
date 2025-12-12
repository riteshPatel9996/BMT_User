import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/common_bar_model_sheet.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/task/widgets/service_policy_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';

class CancellationPolicyWidget extends StatelessWidget {
  const CancellationPolicyWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cancellation & reschedule policy',
          style:
              appTextTheme.titleSmall?.copyWith(color: const Color(0xff6A6A6A)),
        ),
        verticalSpaceRegular,
        Text(
          "You can cancel or reschedule for free if you do it more than 3 hours before the service or if a task man hasn't been assigned yet. If not, a fee will apply.",
          style: appTextTheme.headlineSmall?.copyWith(
            color: const Color(0xFF6A6A6A),
          ),
        ),
        TextButton(
          onPressed: () {
            final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);
            
            if (kIsWeb && isDesktopView) {
              showDialog(
                context: context,
                builder: (context) => const CancellationPolicyWebDialog(),
              );
            } else {
              CommonBarModelSheet.show(
                context: context,
                child: const CancellationPolicyContent(),
              );
            }
          },
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
          ),
          child: Text(
            'Learn more',
            style: appTextTheme.headlineSmall?.copyWith(
                color: const Color(0xFF6A6A6A),
                decoration: TextDecoration.underline),
          ),
        ),
      ],
    );
  }
}

class CancellationPolicyContent extends StatelessWidget {
  const CancellationPolicyContent({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final maxContentHeight = screenHeight * 0.7;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16), topRight: Radius.circular(16)),
        color: Colors.white,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: maxContentHeight,
            ),
            child:  const SingleChildScrollView(
              child: ServicePolicyWidget(isCart: true,),
            ),
          ),
        ],
      ),
    );
  }
}

class CancellationPolicyWebDialog extends StatelessWidget {
  const CancellationPolicyWebDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);

    // For web, make it responsive to content with proper constraints
    return CommonWebModalSheet(
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
          maxWidth: isTablet
              ? MediaQuery.of(context).size.width * 0.6
              : MediaQuery.of(context).size.width * 0.4,
          minWidth: 300, // Ensure minimum width
          minHeight: 200, // Ensure minimum height
        ),
        child: const ServicePolicyWidgetWeb(),
      ),
    );
  }
}
