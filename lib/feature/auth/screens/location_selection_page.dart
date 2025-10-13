import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/widgets/symmetric_padding.dart';
import '../widgets/location_bottom_sheet.dart';

@RoutePage()
class LocationSelectionPage extends StatelessWidget {
  const LocationSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            verticalSpaceMedium,
            SymmetricPadding.horizontal(
              child: Text(
                'Almost there...\nTell us where to send\nour taskman',
                style: appTextTheme.titleLarge?.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
            const Expanded(
              child: _MapPlaceholder(),
            ),
            SymmetricPadding.horizontal(
              child: ElevatedButton(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => const LocationBottomSheetPage(),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                child: Text(
                  'Detect my location',
                  style: appTextTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            verticalSpaceTiny,
            TextButton(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => const LocationBottomSheetPage(),
                );
              },
              child: Text(
                'Enter location manually',
                style: appTextTheme.bodyMedium
                    ?.copyWith(color: Colors.grey.shade700),
              ),
            ),
            TextButton(
              onPressed: () {
                context.router.replaceAll([BottomNavBarRoute(currentIndex: 0)]);
              },
              child: Text(
                'Setup later',
                style: appTextTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _MapPlaceholder extends StatelessWidget {
  const _MapPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Image.asset(AppPaths.map, fit: BoxFit.cover);
  }
}
