import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';

class CommonBottomSheet extends StatelessWidget {
  final Widget child;

  const CommonBottomSheet({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 8,
            decoration: BoxDecoration(
              color: const Color(0xffEBEBEB),
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          verticalSpaceSmall,
          Container(
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              color: Colors.white,
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: child,
            ),
          )
        ],
      ),
    );
  }
}
