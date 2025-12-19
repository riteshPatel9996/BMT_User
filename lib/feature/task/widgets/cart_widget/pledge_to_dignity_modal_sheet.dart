import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';

class PledgeToDignityModalSheet extends StatelessWidget {
  const PledgeToDignityModalSheet({
    super.key
  });

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      final isDesktopView =
          ResponsiveBreakpoints.of(context).largerThan(TABLET);
      if (isDesktopView) {
        return CommonWebModalSheet(
          paddding: 0,
          child: Container(
            width: MediaQuery.of(context).size.width * 0.4,
            height: MediaQuery.of(context).size.height * 0.7,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.white,
            ),
            child: PledgeToDignityContent(
              scrollController: ScrollController(),
            ),
          ),
        );
      }
      return PledgeToDignityContent(
        scrollController: ScrollController(),
      );
    }

    // For mobile, return content that will be used with CommonBarModelSheet
    return PledgeToDignityContent(
      scrollController: ScrollController(),
    );
  }
}

class PledgeToDignityContent extends StatelessWidget {
  const PledgeToDignityContent({
    required this.scrollController,
    super.key,
  });

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final maxContentHeight = screenHeight * 0.7;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: kIsWeb ? 24:16, vertical: 24),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16), topRight: Radius.circular(16)),
        color: Colors.white,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Pledge to Dignity",
                style: appTextTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              kIsWeb ? const SizedBox.shrink() : InkWell(
                onTap: () {
                  Navigator.pop(context);
                },
                child: const Icon(
                  Icons.cancel,
                  color: AppColors.secondary,
                  size: 30,
                ),
              ),
            ],
          ),
          verticalSpaceMedium,
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: kIsWeb ? double.infinity : maxContentHeight,
            ),
            child: SingleChildScrollView(
              controller: scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    """By Booking with BookMyTask, You Take the BMT Dignity Pledge.
                  
When you book a service with us, you're not just hiring help—you're joining a community that values respect, kindness, and professionalism. Here's how we can all do our part:

✨ Respect Always
Treat our Taskmen with the same respect you'd expect yourself.

🗣️ Clear & Courteous Communication: 
Speak kindly and explain tasks clearly.

🏡 Safe Work Environment: 
Ensure a secure and respectful space for them to work in.

🚫 No Abuse: 
Refrain from using offensive language or behaviour.

👏 Appreciate Hard Work: 
Recognise the dedication and effort our Taskmen bring to every task.

Respect for All, By All.

At BMT, we're committed to delivering exceptional service, and our Taskmen are at the heart of it all. They're not just professionals—they're mothers, fathers, siblings, and friends. Let's treat them with the dignity and kindness they deserve.

Together, we can create a service experience that's not just efficient but uplifting for everyone involved.

Thank you for being a part of the BMT family and helping us lead with compassion and care. 💙
                       """,
                    style: appTextTheme.displaySmall?.copyWith(
                      color: AppColors.secondary,
                      fontSize: kIsWeb ?14 :12
                    ),
                  ),
                  verticalSpaceMedium,
                ],
              ),
            ),
          ),
          InkWell(
              onTap: (){
                Navigator.pop(context);
              },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: AppColors.primary
              ),
              child: Center(child: Text("I Pledge to Dignity!",style: appTextTheme.bodyMedium?.copyWith(color: Colors.white),)),
            ),
          )
        ],
      ),
    );
  }
}
