import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/profile/model/rating_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/app_utiles.dart';
import '../../../core/utility/design_utility.dart';
import '../../../core/widgets/fractional_rating_star.dart';

class RatingSuccessModelSheet extends StatefulWidget {
  final RatingModel rating;
  final int bookingId;

  const RatingSuccessModelSheet({
    super.key,
    required this.rating,
    required this.bookingId,

  });

  @override
  State<RatingSuccessModelSheet> createState() =>
      _RatingSuccessModelSheetState();
}

class _RatingSuccessModelSheetState extends State<RatingSuccessModelSheet> {
  late DraggableScrollableController _dragController;

  @override
  void initState() {
    super.initState();
    _dragController = DraggableScrollableController();
  }

  @override
  void dispose() {
    _dragController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    final isMobileView = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    if (isDesktopView || !isMobileView) {
      return CommonWebModalSheet(
        child: SizedBox(
          width: MediaQuery.of(context).size.width * 0.35,
          height: MediaQuery.of(context).size.height * 0.34,
          child: RatingSuccessDetails(
            scrollController: ScrollController(),
            dragController: _dragController,
            rating: widget.rating,
            bookingId: widget.bookingId,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DraggableScrollableSheet(
        initialChildSize: widget.rating.description == null ? 0.3 : 0.5,
        maxChildSize: widget.rating.description == null ? 0.4 : 0.51,
        minChildSize: widget.rating.description == null ? 0.3 : 0.5,
        snap: true,
        snapSizes: widget.rating.description == null
            ? const [0.3, 0.4]
            : const [0.5, 0.51],
        builder: (context, scrollController) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -28,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    width: 48,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
              RatingSuccessDetails(
                bookingId: widget.bookingId,
                  scrollController: scrollController,
                  dragController: _dragController,
                  rating: widget.rating),
            ],
          );
        },
      ),
    );
  }
}

class RatingSuccessDetails extends ConsumerStatefulWidget {
  const RatingSuccessDetails({
    required this.scrollController,
    required this.dragController,
    required this.rating,
    required this.bookingId,
    super.key,
  });

  final ScrollController scrollController;
  final DraggableScrollableController dragController;
  final RatingModel rating;
  final int bookingId;

  @override
  ConsumerState<RatingSuccessDetails> createState() =>
      _RatingSuccessDetailsState();
}

class _RatingSuccessDetailsState extends ConsumerState<RatingSuccessDetails> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 24, bottom: 8),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16), topRight: Radius.circular(16)),
        color: Colors.white,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Booking #${widget.bookingId}',
                  style: appTextTheme.titleMedium,
                ),
              ),
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                },
                child: const Icon(
                  Icons.cancel,
                  color: AppColors.secondary,
                  size: 30,
                ),
              ),
            ],
          ),
          verticalSpaceRegular,
          Row(
            children: [
              Text(
                'You rated ',
                style:
                    appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
              ),
              horizontalSpaceSmall,
              FractionalRatingStars(
                rating: widget.rating.rating!.toDouble(),
                starColor: AppColors.primary,
                starSize: 24,
              ),
              Spacer(),
              Text(
                AppUtils().formatDate(widget.rating.createdAt!),
                style: appTextTheme.labelMedium
                    ?.copyWith(color: const Color(0xff6A6A6A)),
              )
            ],
          ),
          verticalSpaceMedium,
          if (widget.rating.description != null &&
              widget.rating.description!.isNotEmpty) ...[
            Text(
              'Description',
              style:
                  appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
            ),
            verticalSpaceTiny,
            Text(
              widget.rating.description!,
              style: appTextTheme.headlineSmall?.copyWith(
                color: const Color(0xFF6A6A6A),
              ),
            ),
          ],
          Spacer(),
          Text(
            widget.rating.rating! > 2
                ? "Thank you for your sweet words!♥️"
                : "We will Provide better service next time!♥️",
            style: appTextTheme.bodyMedium?.copyWith(
              color: AppColors.primary,
            ),
          ),
          verticalSpaceRegular,
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                widget.rating.rating! > 2 ? "You're welcome!" : "ok!",
                style: appTextTheme.bodyMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
