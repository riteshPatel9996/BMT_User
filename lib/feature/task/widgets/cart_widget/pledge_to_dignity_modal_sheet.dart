import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';

class PledgeToDignityModalSheet extends StatefulWidget {
  const PledgeToDignityModalSheet({
    this.onPledgeAccepted,
    super.key
  });

  final VoidCallback? onPledgeAccepted;

  @override
  State<PledgeToDignityModalSheet> createState() =>
      _PledgeToDignityModalSheetState();
}

class _PledgeToDignityModalSheetState extends State<PledgeToDignityModalSheet> {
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
            width: MediaQuery.of(context).size.width * 0.4,
            height: MediaQuery.of(context).size.height * 0.7,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.white,
            ),
            child: PledgeToDignityContent(
              scrollController: ScrollController(),
              isKeyboardVisible: _isKeyboardVisible,
              onPledgeAccepted: widget.onPledgeAccepted,
            ),
          ),
        );
      }
      return PledgeToDignityContent(
        scrollController: ScrollController(),
        onPledgeAccepted: widget.onPledgeAccepted,
      );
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
              PledgeToDignityContent(
                scrollController: scrollController,
                isKeyboardVisible: _isKeyboardVisible,
                onPledgeAccepted: widget.onPledgeAccepted,
              ),
            ],
          );
        },
      ),
    );
  }
}

class PledgeToDignityContent extends StatefulWidget {
  const PledgeToDignityContent({
    required this.scrollController,
    this.isKeyboardVisible = false,
    this.onPledgeAccepted,
    super.key,
  });

  final ScrollController scrollController;
  final bool isKeyboardVisible;
  final VoidCallback? onPledgeAccepted;

  @override
  State<PledgeToDignityContent> createState() => _PledgeToDignityContentState();
}

class _PledgeToDignityContentState extends State<PledgeToDignityContent> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: kIsWeb ? 24:16, vertical: 24),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16), topRight: Radius.circular(16)),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Pledge to Dignity",
            style: appTextTheme.titleMedium?.copyWith(
              color: AppColors.primary,
            ),
          ),
          verticalSpaceMedium,
          Expanded(
            child: SingleChildScrollView(
              controller: widget.scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    """By Booking with BookMyTask, You Take the BMT Dignity Pledge.
                  
When you book a service with us, you’re not just hiring help—you’re joining a community that values respect, kindness, and professionalism. Here’s how we can all do our part:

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

At BMT, we’re committed to delivering exceptional service, and our Taskmen are at the heart of it all. They’re not just professionals—they’re mothers, fathers, siblings, and friends. Let’s treat them with the dignity and kindness they deserve.

Together, we can create a service experience that’s not just efficient but uplifting for everyone involved.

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
                // Call the pledge accepted callback when user clicks "I Pledge to Dignity!"
                widget.onPledgeAccepted?.call();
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
