import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/widgets/service_item_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AnotherServicesListings extends ConsumerWidget {
  const AnotherServicesListings({super.key, required this.width});
  final double width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = [
      {
        'icon': Icons.cleaning_services,
        'name': 'Signage\nCleaning & Maintenance'
      },
      {'icon': Icons.build, 'name': 'Carpentry'},
      {'icon': Icons.electrical_services, 'name': 'Electrical'},
      {'icon': Icons.cleaning_services, 'name': 'Deep Cleaning'},
      {'icon': Icons.plumbing, 'name': 'Plumbing'},
      {'icon': Icons.yard, 'name': 'Gardner\nAt Home'},
      {'icon': Icons.pets, 'name': 'Pet Services'},
      {'icon': Icons.build, 'name': 'Carpentry'},
      {'icon': Icons.electrical_services, 'name': 'Electrical'},
      {'icon': Icons.cleaning_services, 'name': 'Deep Cleaning'},
      {'icon': Icons.plumbing, 'name': 'Plumbing'},
      {'icon': Icons.yard, 'name': 'Gardner\nAt Home'},
      {'icon': Icons.pets, 'name': 'Pet Services'},
    ];

    final horizontalPadding = width * 0.1;
    final ScrollController scrollController = ScrollController();
    final bool isMobile = MediaQuery.of(context).size.width < 600;
    final isMobileDevice = ref.watch(checkDeviceProvider);

    return Padding(
      padding:
          EdgeInsets.symmetric(horizontal: isMobile ? 8.0 : horizontalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          verticalSpaceMedium,
          Text('Looking for something else?', style: appTextTheme.titleMedium),
          verticalSpaceMedium,
          SizedBox(
            height: 130,
            child: ListView.separated(
              controller: scrollController,
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (context, index) {
                return ServiceItemCard(
                  categories: categories,
                  index: index,
                );
              },
              separatorBuilder: (BuildContext context, int index) {
                return horizontalSpaceSmall;
              },
            ),
          ),
        ],
      ),
    );
  }
}
