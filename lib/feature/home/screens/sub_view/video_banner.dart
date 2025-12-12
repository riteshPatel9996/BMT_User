import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../../../core/utility/design_utility.dart';
import '../../../../core/widgets/banner_video_player.dart';
import '../../../../core/widgets/banner_video_player_web.dart';
import '../../../../core/widgets/shimmer_base.dart';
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
        child: _videoContent(),
      ),
    )
        : Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: _videoContent(),
      ),
    );
  }

  Widget _videoContent() {
    final videoUrl = _getVideoUrl();
    if (videoUrl == null || videoUrl.isEmpty) {
      return _buildErrorWidget();
    }
    if (kIsWeb) {
      return BannerVideoPlayerWeb(
        videoUrl: videoUrl,
        autoPlay: true,
        looping: true,
        muted: true,
        fit: BoxFit.cover,
        placeholder: _buildLoadingWidget(),
        errorWidget: _buildErrorWidget(),
      );
    } else {
      return BannerVideoPlayer(
        videoUrl: videoUrl,
        autoPlay: true,
        looping: true,
        muted: true,
        fit: BoxFit.contain,
        placeholder: _buildLoadingWidget(),
        errorWidget: _buildErrorWidget(),
      );
    }
  }

  Widget _buildLoadingWidget() {
    return ShimmerBase(
      child: Container(
        color: AppColors.thirdColor,
        width: double.infinity,
        height: double.infinity,
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Container(
      color: AppColors.thirdColor,
      child: Image.asset(
        AppPaths.maskGroup,
        fit: BoxFit.cover,
      ),
    );
  }
}

// Stack(
// children: [
// Positioned.fill(
// child: BannerVideoPlayer(
// videoUrl: videoUrl,
// autoPlay: true,
// looping: true,
// muted: true,
// fit: BoxFit.cover,
// placeholder: _buildLoadingWidget(),
// errorWidget: _buildErrorWidget(),
// ),
// ),
// // _buildTextOverlay(),
// ],
// );
// Widget _buildTextOverlay() {
//   final isDesktop = ResponsiveBreakpoints.of(context).largerThan(TABLET);
//
//   return Positioned(
//     top: 0,
//     left: 0,
//     right: 0,
//     child: Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//       child: RichText(
//         text: TextSpan(
//           style: appTextTheme.titleMedium?.copyWith(
//             color: AppColors.orangeColor,
//             fontSize: isDesktop? 32:24,
//             height: 1.2,
//           ),
//           children: [
//             const TextSpan(text: 'Our experts complete '),
//             TextSpan(
//               text: '200+ hours of training ',
//               style: appTextTheme.titleMedium?.copyWith(
//                 fontSize: isDesktop? 32:24,
//                 color: Colors.white,
//               ),
//             ),
//             const TextSpan(text: 'to master every task for you'),
//           ],
//         ),
//       ),
//     ),
//   );
// }
