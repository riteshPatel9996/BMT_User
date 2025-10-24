import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../core/widgets/cached_video_player.dart';
import '../../models/home_data_model.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';

class TestimonialSectionData extends StatelessWidget {
  const TestimonialSectionData({required this.section, super.key});
  final HomeSectionModel section;

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    final items = section.items;
    if (items == null || items.isEmpty) {
      return const SizedBox.shrink();
    }

    return isDesktop
        ? Container(
            height: 460,
            width: screenWidth(context) * .27,
            decoration: BoxDecoration(
              color: const Color(0xfff2f2f2).withOpacity(0.5),
              borderRadius: const BorderRadius.all(Radius.circular(8)),
            ),
            child: TestimonialCard(
              name: items.first.data?.name ?? 'name',
              description: items.first.data?.description ?? 'Great service!',
              imageUrl: items.first.data?.imageUrl ?? "",
              videoUrl: items.first.data?.videoUrl ?? "",
              rating: items.first.data?.rating ?? 5,
            ))
        : SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: items.map((item) {
                  final data = item.data;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Container(
                        width: 223,
                        decoration: BoxDecoration(
                          color: const Color(0xfff2f2f2).withOpacity(0.5),
                          borderRadius:
                              const BorderRadius.all(Radius.circular(8)),
                        ),
                        child: TestimonialCard(
                          name: data?.name ?? 'name',
                          description: data?.description ?? 'Great service!',
                          imageUrl: data?.imageUrl ?? "",
                          videoUrl: data?.videoUrl ?? "",
                          rating: data?.rating ?? 5,
                        )),
                  );
                }).toList(),
              ),
            ),
          );
  }
}

class TestimonialCard extends StatelessWidget {
  const TestimonialCard(
      {super.key,
      required this.name,
      required this.description,
      required this.imageUrl,
      required this.videoUrl,
      required this.rating});
  final String name;
  final String description;
  final String imageUrl;
  final String videoUrl;
  final int rating;

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveBreakpoints.of(context).largerThan(TABLET);

    return InkWell(
      onTap: () {
        print("tapped");
        if (videoUrl.isNotEmpty || imageUrl.isNotEmpty) {
          context.router.push(MediaViewerRoute(
            videoUrl: videoUrl,
            imageUrl: imageUrl,
          ));
        }
      },
      child: IgnorePointer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
                width: double.infinity,
                // padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                height: isDesktop ? 373 : 245,
                decoration: const BoxDecoration(
                  color: Color(0xfff2f2f2),
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
                child: videoUrl.isNotEmpty
                    ? Stack(
                        children: [
                          ClipRRect(
                            borderRadius:
                                const BorderRadius.all(Radius.circular(8)),
                            child: SizedBox(
                              width: double.infinity,
                              height: double.infinity,
                              child: CachedVideoPlayer(
                                videoUrl: videoUrl,
                                autoPlay: true,
                                looping: true,
                                muted: true,
                                fit: BoxFit.cover,
                                placeholder: Container(
                                  decoration: BoxDecoration(
                                    image: imageUrl.isNotEmpty
                                        ? DecorationImage(
                                            image: CachedNetworkImageProvider(
                                                imageUrl),
                                            fit: BoxFit.cover,
                                          )
                                        : const DecorationImage(
                                            image:
                                                AssetImage(AppPaths.profileImg),
                                            fit: BoxFit.cover,
                                          ),
                                  ),
                                  child: const Center(
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  ),
                                ),
                                errorWidget: Container(
                                  decoration: BoxDecoration(
                                    image: imageUrl.isNotEmpty
                                        ? DecorationImage(
                                            image: CachedNetworkImageProvider(
                                                imageUrl),
                                            fit: BoxFit.cover,
                                          )
                                        : const DecorationImage(
                                            image:
                                                AssetImage(AppPaths.profileImg),
                                            fit: BoxFit.cover,
                                          ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: isDesktop ? 20 : 10,
                            left: isDesktop ? 20 : 8,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: List.generate(
                                5,
                                (index) => Icon(
                                  Icons.star,
                                  color: index < rating
                                      ? AppColors.orangeColor
                                      : AppColors.thirdColor,
                                  size: isDesktop ? 24 : 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: const BorderRadius.all(Radius.circular(8)),
                        child: imageUrl.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: imageUrl,
                                fit: BoxFit.cover,
                              )
                            : Image.asset(
                                AppPaths.profileImg,
                                fit: BoxFit.cover,
                              ))),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: appTextTheme.labelMedium?.copyWith(
                        color: AppColors.primary, fontSize: isDesktop ? 24 : 18),
                  ),
                  verticalSpaceTiny,
                  Text(
                    description,
                    style: appTextTheme.headlineSmall?.copyWith(
                        color: AppColors.secondary,
                        fontWeight: isDesktop ? FontWeight.w500 : FontWeight.w400,
                        fontSize: isDesktop ? 16 : 14),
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
