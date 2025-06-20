import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';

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
          onPressed: () {},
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
