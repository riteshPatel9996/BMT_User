import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ServicesBottomSheet extends ConsumerWidget {
  const ServicesBottomSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          // Handle bar at the top of the bottom sheet
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
           Text(
            'All Services',
            style: TextStyle(
              fontSize: kIsWeb ? 18 : 18.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          // Content area for services
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              height: 300, // Fixed height for the bottom sheet content
              child: Center(
                child: Text(
                  'Services content will go here',
                  style: TextStyle(
                    color: Colors.grey[600],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 30),
          // 'V' figure in a circle at the bottom (for visual indication only)
          Container(
            margin: const EdgeInsets.only(bottom: 20),
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary, width: 2),
            ),
            child: Center(
              child: Transform.rotate(
                angle: 3.14, // 180 degrees in radians
                child: const Icon(
                  Icons.expand_less,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
} 