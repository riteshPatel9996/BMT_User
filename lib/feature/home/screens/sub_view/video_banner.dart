import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/widgets/cached_video_player.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../core/utility/design_utility.dart';
import '../../models/home_data_model.dart';

class HomeVideoBanner extends StatefulWidget {
  const HomeVideoBanner({required this.isDesktop,required this.section, super.key});
  final HomeSectionModel section;
  final bool isDesktop;

  @override
  State<HomeVideoBanner> createState() => _HomeVideoBannerState();
}

class _HomeVideoBannerState extends State<HomeVideoBanner> {

  String? _getVideoUrl() {
    final items = widget.section.items;
    if (items?.isNotEmpty == true) {
      return items!.first.data?.videoUrl;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return widget.isDesktop ?
    Container(
      width: screenWidth(context) *.27,
      height: 460,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey[300],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: _buildVideoContent(),
      ),
    )
        : Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: double.infinity,
        height: 205,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Colors.grey[300],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: _buildVideoContent(),
        ),
      ),
    );
  }

  Widget _buildVideoContent() {
    final videoUrl = _getVideoUrl();

    if (videoUrl == null || videoUrl.isEmpty) {
      return _buildErrorWidget();
    }

    return Stack(
      children: [
        Positioned.fill(
          child: CachedVideoPlayer(
            videoUrl: videoUrl,
            autoPlay: true,
            looping: true,
            muted: true,
            fit: BoxFit.cover,
            placeholder: _buildLoadingWidget(),
            errorWidget: _buildErrorWidget(),
          ),
        ),
        _buildTextOverlay(),
      ],
    );
  }

  Widget _buildTextOverlay() {
    final isDesktop = ResponsiveBreakpoints.of(context).largerThan(TABLET);

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: RichText(
          text: TextSpan(
            style: appTextTheme.titleMedium?.copyWith(
              color: AppColors.orangeColor,
              fontSize: isDesktop? 32:24,
              height: 1.2,
            ),
            children: [
              const TextSpan(text: 'Our experts complete '),
              TextSpan(
                text: '200+ hours of training ',
                style: appTextTheme.titleMedium?.copyWith(
                  fontSize: isDesktop? 32:24,
                  color: Colors.white,
                ),
              ),
              const TextSpan(text: 'to master every task for you'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingWidget() {
    return Container(
      color: AppColors.thirdColor,
      child: const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Container(
      color: AppColors.thirdColor,
      child: Center(
        child: Text(
          'Failed to load video',
          style: appTextTheme.labelMedium?.copyWith(color: AppColors.secondary),
        ),
      ),
    );
  }
}
