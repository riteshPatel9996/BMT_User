import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/task/widgets/cart_widget/pledge_to_dignity_modal_sheet.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';

class ServicePolicyModelSheet extends StatefulWidget {
   const ServicePolicyModelSheet({
     required this.title,
     this.width,
     this.height,
     super.key
   });
 final String title;
 final double? width;
 final double? height;

  @override
  State<ServicePolicyModelSheet> createState() =>
      _ServicePolicyModelSheetState();
}

class _ServicePolicyModelSheetState extends State<ServicePolicyModelSheet> {
  bool _isKeyboardVisible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
          setState(() {
            _isKeyboardVisible = keyboardHeight > 0;
          });
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    if ((keyboardHeight > 0) != _isKeyboardVisible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _isKeyboardVisible = keyboardHeight > 0;
          });
        }
      });
    }

    final initialSize = _isKeyboardVisible ? 0.75 : 0.6;

    if (kIsWeb) {
      final isDesktopView =
      ResponsiveBreakpoints.of(context).largerThan(TABLET);
      if (isDesktopView) {
        return CommonWebModalSheet(
          paddding: 0,
          child: Container(
            constraints: BoxConstraints(
              maxHeight: widget.height ?? MediaQuery.of(context).size.height * 0.7,
              maxWidth: widget.width ?? MediaQuery.of(context).size.width * 0.4,
              minWidth: 300,
              minHeight: 200,
            ),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.white,
            ),
            child: IntrinsicHeight(
              child: IntrinsicWidth(
                child: ServicePolicyContent(
                  title: widget.title,
                  scrollController: ScrollController(),
                  isKeyboardVisible: _isKeyboardVisible,
                ),
              ),
            ),
          ),
        );
      }
      return ServicePolicyContent(
          title: widget.title,
          scrollController: ScrollController());
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      body: DraggableScrollableSheet(
        initialChildSize: initialSize,
        minChildSize: 0.6,
        maxChildSize: 0.94,
        snapSizes: const [0.6, 0.75, 0.94],
        snap: true,
        builder: (context, scrollController) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -28,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    width: 48,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.thirdColor,
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
              ServicePolicyContent(
                scrollController: scrollController,
                isKeyboardVisible: _isKeyboardVisible,
                title: widget.title,
              ),
            ],
          );
        },
      ),
    );
  }
}

class ServicePolicyContent extends StatefulWidget {
  const ServicePolicyContent({
    required this.scrollController,
    required this.title,
    this.isKeyboardVisible = false,
    super.key,
  });

  final ScrollController scrollController;
  final bool isKeyboardVisible;
  final String title;

  @override
  State<ServicePolicyContent> createState() => _ServicePolicyContentState();
}

class _ServicePolicyContentState extends State<ServicePolicyContent> {
  @override
  Widget build(BuildContext context) {
    final isDesktopView =
    ResponsiveBreakpoints.of(context).largerThan(TABLET);
    return Container(
      padding:  EdgeInsets.symmetric(horizontal: isDesktopView ? 24:16, vertical: 24),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16), topRight: Radius.circular(16)),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.title,
            style: appTextTheme.titleMedium?.copyWith(
              color: AppColors.primary,
            ),
          ),
          verticalSpaceMedium,
          Flexible(
            child: SingleChildScrollView(
              controller: widget.scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "We understand in some cases you may need to cancle or reschedule a Scheduled Task, please refer our Terms of Service for details of the Cancellation and Rescheduling Policy.",
                    style: appTextTheme.displaySmall?.copyWith(
                        color: AppColors.secondary,
                        fontSize: isDesktopView ?14 :12
                    ),
                  ),
                  verticalSpaceMedium,
                  if(isDesktopView)  ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 2,
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Refunds",style: appTextTheme.displaySmall?.copyWith(
                                  color: AppColors.secondary,
                                  fontSize: isDesktopView ?14 :12,
                                  fontWeight: FontWeight.w500
                              ),)      ,
                              Text("A refund request shall be processed within 10 working days, after completion of verification and confirmation of approval of the refund as per our Refund Policy.",style: appTextTheme.displaySmall?.copyWith(
                                  color: AppColors.secondary,
                                  fontSize: isDesktopView ?14 :12
                              ),)    ,
                              verticalSpaceMedium,
                              Text("Warranty",style: appTextTheme.displaySmall?.copyWith(
                                  color: AppColors.secondary,
                                  fontSize: isDesktopView ?14 :12,
                                  fontWeight: FontWeight.w500
                              ),)      ,
                              Text("All services undertaken by BookMyTask which are covered in the Warranty Policy will carry a warranty period as may be specified by BookMyTask for the Services offered. Warranty is restricted to the labour service only and any materials or consumables used in the warranty will be chargeable.",style: appTextTheme.displaySmall?.copyWith(
                                  color: AppColors.secondary,
                                  fontSize: isDesktopView ?14 :12
                              ),),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 1,
                          child: _policyTable(context),
                        ),
                      ],
                    )
                  ] else ...[
                    verticalSpaceMedium,
                    Text("Refunds",style: appTextTheme.displaySmall?.copyWith(
                        color: AppColors.secondary,
                        fontSize: isDesktopView ?14 :12,
                        fontWeight: FontWeight.w500
                    ),)      ,
                    Text("A refund request shall be processed within 10 working days, after completion of verification and confirmation of approval of the refund as per our Refund Policy.",style: appTextTheme.displaySmall?.copyWith(
                        color: AppColors.secondary,
                        fontSize: isDesktopView ?14 :12
                    ),)    ,
                    verticalSpaceMedium,
                    Text("Warranty",style: appTextTheme.displaySmall?.copyWith(
                        color: AppColors.secondary,
                        fontSize: isDesktopView ?14 :12,
                        fontWeight: FontWeight.w500
                    ),)      ,
                    Text("All services undertaken by BookMyTask which are covered in the Warranty Policy will carry a warranty period as may be specified by BookMyTask for the Services offered. Warranty is restricted to the labour service only and any materials or consumables used in the warranty will be chargeable.",style: appTextTheme.displaySmall?.copyWith(
                        color: AppColors.secondary,
                        fontSize: isDesktopView ?14 :12
                    ),),
                    verticalSpaceMedium,
                  ]
                ],
              ),
            ),
          ),
          if (!isDesktopView) ...[
            InkWell(
            onTap: (){
              final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);

              Navigator.pop(context);
              if (kIsWeb && isDesktopView) {
                showDialog(
                  context: context,
                  builder: (context) => const PledgeToDignityModalSheet(),
                );
              } else {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => const PledgeToDignityModalSheet(),
                );
              }

            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              width: double.infinity,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: AppColors.primary
              ),
              child: Center(child: Text("Proceed",style: appTextTheme.bodyMedium?.copyWith(color: Colors.white),)),
            ),
            ),
          ]
        ],
      ),
    );
  }
  Widget _policyTable(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xffCACACA)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          _buildTableRow(context, 'Cancel or Reschedule Task', 'Charges',
              isHeader: true),
          _buildTableRow(
              context, '3 Hours prior to the scheduled time', 'Free'),
          _buildTableRow(context, 'Taskman not assigned', 'Free'),
          _buildTableRow(
              context, 'Within 3 Hours to the scheduled time', 'Upto INR 150'),
        ],
      ),
    );
  }

  Widget _buildTableRow(BuildContext context, String left, String right,
      {bool isHeader = false}) {
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    return Row(
      children: [
        Expanded(
          flex: 7,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xffCACACA)),
                right: BorderSide(color: Color(0xffCACACA)),
              ),
            ),
            child: Text(
              left,
              style: TextStyle(
                fontSize: isMobile ? 12 : 14,
                fontWeight: isHeader ? FontWeight.w500 : FontWeight.w400,
                color: AppColors.greyColor2,
              ),
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xffE0E0E0)),
              ),
            ),
            child: Text(
              right,
              style: TextStyle(
                fontSize: isMobile ? 14 : 16,
                fontWeight: isHeader ? FontWeight.w500 : FontWeight.w400,
                color: AppColors.greyColor2,
              ),
            ),
          ),
        ),
      ],
    );
  }

}
