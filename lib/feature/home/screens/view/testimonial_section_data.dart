import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../models/home_data_model.dart';

class TestimonialSectionData extends StatelessWidget {
  const TestimonialSectionData({required this.section, super.key});
  final HomeSectionModel section;

  @override
  Widget build(BuildContext context) {
    final items = section.items;
    if (items == null || items.isEmpty) {
      return const SizedBox.shrink();
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: items.map((item) {
            final data = item.data;

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _buildTestimonialCard(
                name: data?.name ?? 'name',
                description: data?.description ?? 'Great service!',
                imageUrl: data?.imageUrl ?? "",
                videoUrl: data?.videoUrl ?? "",
                rating: data?.rating ?? 5,
                context: context,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTestimonialCard({
    required String name,
    required String description,
    required String imageUrl,
    required String videoUrl,
    required int rating,
    required BuildContext context,
  }) {
    return GestureDetector(
      onTap: (){},
      child: Container(
        decoration:  BoxDecoration(
          color: const Color(0xfff2f2f2).withOpacity(0.5),
          borderRadius: const BorderRadius.all(Radius.circular(8)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              width: 222,
              height: 245,
              decoration: BoxDecoration(
                color: const Color(0xfff2f2f2),
                borderRadius: const BorderRadius.all(Radius.circular(8)),
                image: imageUrl.isNotEmpty
                    ? DecorationImage(
                        image: CachedNetworkImageProvider(imageUrl),
                        fit: BoxFit.cover,
                      )
                    : const DecorationImage(
                        image: AssetImage(AppPaths.profileImg),
                        fit: BoxFit.cover,
                      ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: List.generate(
                  5,
                  (index) => Icon(
                    Icons.star,
                    color: index < rating
                        ? AppColors.orangeColor
                        : AppColors.thirdColor,
                    size: 16,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: appTextTheme.labelMedium?.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  verticalSpaceTiny,
                  Text(
                    description,
                    style: appTextTheme.headlineSmall?.copyWith(
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
