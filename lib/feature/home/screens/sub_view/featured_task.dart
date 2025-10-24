import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:auto_route/auto_route.dart';
import '../../models/home_data_model.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';

class FeaturedTask extends ConsumerWidget {
  const FeaturedTask({
    super.key,
    required this.section,
    required this.isDesktop,
  });

  final HomeSectionModel section;
  final bool isDesktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = section.items;
    if (items == null || items.isEmpty) {
      return const SizedBox.shrink();
    }
    final firstItem = items.first;
    final data = firstItem.data;
    final title = section.title ?? 'Featured Task';
    final name = data?.name ?? 'Service';
    final imageUrl = data?.imageUrl ?? '';
    final discountText = data?.discountText ?? 'Special Offer';
    final originalPrice = data?.originalPrice?.toInt() ?? 0;
    final discountedPrice = data?.discountedPrice?.toInt() ?? 0;
    final priceUnit = data?.priceUnit ?? 'HOUR';

    return isDesktop
        ? GestureDetector(
            onTap: () => _navigateToTaskCategory(context),
            child: Container(
              width: screenWidth(context) * .27,
              height: 460,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Featured Task and Discount header
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          color: AppColors.orangeColor,
                          child: Text('Featured Task',
                              style: appTextTheme.bodyMedium),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          color: AppColors.primary,
                          child: Text(discountText,
                              style: appTextTheme.bodyMedium),
                        ),
                      ),
                    ],
                  ),
                  // Service content
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xffB000E3),
                          Color(0xff61007D),
                        ],
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: appTextTheme.titleLarge?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                    text: 'Starting at ',
                                    style: appTextTheme.labelMedium),
                                TextSpan(
                                  text: '₹$originalPrice ',
                                  style: appTextTheme.labelMedium?.copyWith(
                                    color: AppColors.orangeColor,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                                TextSpan(
                                  text:
                                      '₹$discountedPrice an ${priceUnit.toLowerCase()}',
                                  style: appTextTheme.bodyMedium
                                      ?.copyWith(fontWeight: FontWeight.w400),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Image section
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: CachedNetworkImage(
                            imageUrl: imageUrl,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: Colors.grey[300],
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: Colors.grey[300],
                              child: const Icon(Icons.error),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          top: 80,
                          child: SvgPicture.asset(
                            SvgPaths.bookMyTaskClub,
                            width: null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          )
        : GestureDetector(
            onTap: () => _navigateToTaskCategory(context),
            child: SymmetricPadding.horizontal(
              child: Container(
                clipBehavior: Clip.antiAlias,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0XFFB000E3),
                      Color(0XFF61007D),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: IntrinsicHeight(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                          flex: 3,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.only(
                                  bottomRight: Radius.circular(8)),
                              image: DecorationImage(
                                image: CachedNetworkImageProvider(imageUrl),
                                fit: BoxFit.cover,
                              ),
                            ),
                          )),
                      Flexible(
                          flex: 2,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 8,
                                ),
                                color: AppColors.orangeColor,
                                child: Text(title,
                                    style: appTextTheme.bodyMedium
                                        ?.copyWith(fontSize: 14)),
                              ),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 8,
                                ),
                                color: const Color(0XFF61007D),
                                child: Text(discountText,
                                    style: appTextTheme.titleSmall?.copyWith(
                                        fontSize: 14, color: Colors.white)),
                              ),
                              verticalSpaceSemiLarge,
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(name,
                                        style: appTextTheme.bodyMedium
                                            ?.copyWith(
                                                fontSize: 18,
                                                color: Colors.white)),
                                    verticalSpaceRegular,
                                    RichText(
                                      text: TextSpan(
                                        children: [
                                          TextSpan(
                                              text: 'Starting at ',
                                              style: appTextTheme.headlineSmall
                                                  ?.copyWith(
                                                      fontSize: 14,
                                                      color: AppColors
                                                          .orangeColor)),
                                          TextSpan(
                                            text: '₹$originalPrice ',
                                            style: appTextTheme.headlineSmall
                                                ?.copyWith(
                                                    color:
                                                        AppColors.orangeColor,
                                                    fontSize: 14,
                                                    decoration: TextDecoration
                                                        .lineThrough),
                                          ),
                                        ],
                                      ),
                                    ),
                                    verticalSpaceSuperTiny,
                                    Text(
                                        '₹$discountedPrice an ${priceUnit.toLowerCase()}',
                                        style: appTextTheme.headlineSmall
                                            ?.copyWith(
                                                fontSize: 14,
                                                color: Colors.white)),
                                    verticalSpaceRegular
                                  ],
                                ),
                              ),
                            ],
                          )),
                    ],
                  ),
                ),
              ),
            ),
          );
  }

  void _navigateToTaskCategory(BuildContext context) {
    final items = section.items;
    if (items == null || items.isEmpty) return;

    final firstItem = items.first;
    final data = firstItem.data;

    final serviceIdString = data?.action?.value;
    if (serviceIdString == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Service ID not available')),
      );
      return;
    }

    final serviceId = int.tryParse(serviceIdString);
    if (serviceId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid Service ID')),
      );
      return;
    }

    // Get category ID from the action
    final categoryIds = data?.action?.categoryIds;
    final categoryId = (categoryIds != null && categoryIds.isNotEmpty)
        ? categoryIds.first
        : 1; // Default category ID

    // Debug logging
    debugPrint('FeaturedTask: Service ID = $serviceId');
    debugPrint('FeaturedTask: Category ID = $categoryId');

    // Navigate to TaskCategoriesPage with the specific serviceId
    context.router.push(TaskCategoriesRoute(
      categoryId: categoryId,
      serviceId: serviceId,
    ));
  }
}
