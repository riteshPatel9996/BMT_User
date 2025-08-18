import 'package:flutter/material.dart';

class StepperProgressWidget extends StatelessWidget {
  const StepperProgressWidget({
    super.key,
    this.onBack,
    required this.totalSteps,
    required this.currentStep,
    this.scrollController,
  });

  final Function()? onBack;
  final int totalSteps;
  final int currentStep;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final isWideScreen = MediaQuery.of(context).size.width > 600;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (currentStep > 0 && onBack != null)
          InkWell(
            onTap: onBack,
            child: const Icon(Icons.keyboard_arrow_left, color: Colors.black54),
          ),
        Expanded(
          child: totalSteps > (isWideScreen ? 8 : 5)
              ? SingleChildScrollView(
                  controller: scrollController,
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(totalSteps, (index) {
                      bool isActive = index <= currentStep;
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.radio_button_checked,
                            size: 16,
                            color: isActive
                                ? Colors.orange
                                : const Color(0xffEBEBEB),
                          ),
                          if (index != totalSteps - 1)
                            Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: 40,
                              height: 2,
                              color: const Color(0xffD9D9D9),
                            ),
                        ],
                      );
                    }),
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(totalSteps, (index) {
                    bool isActive = index <= currentStep;
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.radio_button_checked,
                          size: 16,
                          color: isActive
                              ? Colors.orange
                              : const Color(0xffEBEBEB),
                        ),
                        if (index != totalSteps - 1)
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: 40,
                            height: 2,
                            color: const Color(0xffD9D9D9),
                          ),
                      ],
                    );
                  }),
                ),
        ),
      ],
    );
  }
}
