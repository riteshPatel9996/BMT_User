import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:flutter/material.dart';
import '../utility/design_utility.dart';

class LabeledWidget extends StatelessWidget {
  const LabeledWidget(
      {super.key,
        required this.label,
        required this.child,
        this.color = Colors.grey});

  final String label;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: appTextTheme.displaySmall?.copyWith(color: const Color(0XFF6A6A6A)),
        ),
        verticalSpaceSmall,
        child,
      ],
    );
  }
}
