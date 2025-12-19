import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/feature/profile/screens/taskman/model/taskman_rating_model.dart';
import 'package:bookmytask/feature/profile/screens/taskman/provider/get_taskman_ratings_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../core/constants/paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_theme.dart';
import '../../../../core/utility/design_utility.dart';
import '../../../../core/widgets/common_model_sheet.dart';
import '../../model/taskman_details.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TaskmanScreen extends StatefulWidget {
  final Taskman taskman;

  const TaskmanScreen({
    super.key,
    required this.taskman,
  });

  @override
  State<TaskmanScreen> createState() => _TaskmanScreenState();
}

class _TaskmanScreenState extends State<TaskmanScreen> {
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
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    double initialSize = keyboardHeight > 0 ? 0.75 : 0.7;
    double maxSize = keyboardHeight > 0 ? 0.85 : 0.94;
    double minSize = keyboardHeight > 0 ? 0.6 : 0.4;

    if (isDesktopView) {
      return CommonWebModalSheet(
        child: SizedBox(
          width: MediaQuery.of(context).size.width * 0.4,
          height: MediaQuery.of(context).size.height * 0.7,
          child: TaskmanDetails(
            scrollController: ScrollController(),
            dragController: _dragController,
            taskman: widget.taskman,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        child: DraggableScrollableSheet(
          controller: _dragController,
          initialChildSize: initialSize,
          minChildSize: minSize,
          maxChildSize: maxSize,
          snap: true,
          snapSizes: keyboardHeight > 0
              ? [minSize, initialSize, maxSize]
              : [0.4, 0.5, 0.94],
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
                        color: const Color(0xffEBEBEB),
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ),
                TaskmanDetails(
                  scrollController: scrollController,
                  dragController: _dragController,
                  taskman: widget.taskman,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class TaskmanDetails extends ConsumerWidget {
  final ScrollController? scrollController;
  final DraggableScrollableController? dragController;
  final Taskman taskman;

  const TaskmanDetails({
    super.key,
    this.scrollController,
    this.dragController,
    required this.taskman,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ratings = ref.watch(getTaskmanRatingsProvider(taskman.id ?? 0));

    return ratings.when(
      data: (ratings) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16), topRight: Radius.circular(16)),
          color: Colors.white,
        ),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildProfileHeader(),
                        kIsWeb ? const SizedBox.shrink() : InkWell(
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
                    verticalSpaceMedium,
                    _buildAboutSection(),
                    verticalSpaceMedium,
                    _buildRatingsAndReviewsSection(ratings),
                    verticalSpaceLarge,
                  ],
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      debugPrint('=== Message Button Tapped ===');
                      debugPrint(
                          'Taskman phone number: ${taskman.phoneNumber}');
                      debugPrint(
                          'Phone number is null: ${taskman.phoneNumber == null}');
                      debugPrint(
                          'Phone number is empty: ${taskman.phoneNumber?.isEmpty}');

                      // Use taskman phone number or fallback to test number
                      final phoneNumber =
                          taskman.phoneNumber?.isNotEmpty == true
                              ? taskman.phoneNumber!
                              : '+1234567890'; // Test number

                      debugPrint('Using phone number for SMS: $phoneNumber');
                      debugPrint('Attempting to launch SMS...');
                      try {
                        await AppUtils.launchSms(phoneNumber);
                        debugPrint('SMS launch completed successfully');
                      } catch (e) {
                        debugPrint('SMS launch failed with error: $e');
                        if (context.mounted) {
                          context.showErrorSnackbar(
                              'Could not open messaging app: $e');
                        }
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                          border: Border.all(color: AppColors.orangeColor),
                          borderRadius: BorderRadius.circular(8)),
                      child: Center(
                        child: Text(
                          "Message Taskman",
                          style: appTextTheme.bodySmall?.copyWith(
                            color: AppColors.orangeColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                horizontalSpaceSmall,
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      debugPrint('=== Call Button Tapped ===');
                      debugPrint(
                          'Taskman phone number: ${taskman.phoneNumber}');
                      debugPrint(
                          'Phone number is null: ${taskman.phoneNumber == null}');
                      debugPrint(
                          'Phone number is empty: ${taskman.phoneNumber?.isEmpty}');

                      // Use taskman phone number or fallback to test number
                      final phoneNumber =
                          taskman.phoneNumber?.isNotEmpty == true
                              ? taskman.phoneNumber!
                              : '+1234567890'; // Test number

                      debugPrint('Using phone number for call: $phoneNumber');
                      debugPrint('Attempting to launch phone call...');
                      try {
                        await AppUtils.launchPhoneCall(phoneNumber);
                        debugPrint('Phone call launch completed successfully');
                      } catch (e) {
                        debugPrint('Phone call launch failed with error: $e');
                        if (context.mounted) {
                          context.showErrorSnackbar(
                              'Could not open phone dialer: $e');
                        }
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(8)),
                      child: Center(
                        child: Text(
                          "Call Taskman",
                          style: appTextTheme.bodyMedium?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
      error: (error, stackTrace) => Center(child: Text(error.toString())),
      loading: () => const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildProfileHeader() {
    return Row(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.grey[300],
          ),
          clipBehavior: Clip.hardEdge,
          child: Image.asset(
            AppPaths.profileImg,
            fit: BoxFit.cover,
          ),
        ),
        horizontalSpaceMedium,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              taskman.name ?? 'Ashish Yadav',
              style: appTextTheme.titleMedium?.copyWith(
                color: AppColors.primary,
              ),
            ),
            verticalSpaceSmall,
            Text(
              'Taskman ID #${taskman.id ?? 320233}',
              style: appTextTheme.displaySmall?.copyWith(
                color: AppColors.secondary,
              ),
            ),
            verticalSpaceSmall,
            Row(
              children: [
                const Icon(
                  Icons.star,
                  color: Color(0xFFFF9800),
                  size: 24,
                ),
                horizontalSpaceTiny,
                Text(
                  (taskman.ratingAvg ?? 4.8).toStringAsFixed(1),
                  style: appTextTheme.headlineSmall?.copyWith(
                    color: AppColors.secondary,
                  ),
                ),
                horizontalSpaceSmall,
                SvgPicture.asset(
                  SvgPaths.verifiedBySecurity,
                  height: 24,
                  width: 24,
                ),
                horizontalSpaceTiny,
                Text(
                  'Verified by Securitas',
                  style: appTextTheme.headlineSmall?.copyWith(
                    color: AppColors.secondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAboutSection() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xfff2f2f2).withOpacity(.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            taskman.description ?? "description",
            style: appTextTheme.headlineSmall?.copyWith(
              color: AppColors.secondary,
            ),
          ),
          verticalSpaceMedium,
          const Divider(
            height: 0,
            color: AppColors.thirdColor,
          ),
          verticalSpaceMedium,
          Row(
            children: [
              SvgPicture.asset(SvgPaths.editorChoiceIcon),
              horizontalSpaceSmall,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Professional Skillset',
                    style: appTextTheme.titleSmall?.copyWith(
                      fontSize: kIsWeb ? 12 : 12.sp,
                      color: Colors.black,
                    ),
                  ),
                  verticalSpaceSmall,
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: (taskman.professionalSkillset ?? ['Plumbing'])
                        .map((skill) => Container(
                              padding: const EdgeInsets.all(
                                8,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xffEBEBEB),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                skill,
                                style: appTextTheme.headlineSmall?.copyWith(
                                  color: AppColors.secondary,
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ],
          ),
          verticalSpaceMedium,
          const Divider(height: 0),
          verticalSpaceMedium,
          Row(
            children: [
              SvgPicture.asset(SvgPaths.historyIcon),
              horizontalSpaceSmall,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Number of hours completed',
                    style: appTextTheme.titleSmall?.copyWith(
                      fontSize: kIsWeb ? 12 : 12.sp,
                      color: Colors.black,
                    ),
                  ),
                  verticalSpaceSmall,
                  Text(
                    '${taskman.numberHoursCompleted ?? 204} hours',
                    style: appTextTheme.headlineSmall?.copyWith(
                      color: AppColors.secondary,
                    ),
                  )
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRatingsAndReviewsSection(List<TaskmanRatingModel> ratings) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xfff2f2f2).withOpacity(.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Ratings & Reviews', style: appTextTheme.titleMedium),
          verticalSpaceMedium,
          Row(
            children: [
              ...List.generate(5, (index) {
                final rating = taskman.ratingAvg ?? 4.9;
                final isFilled = index < rating.floor();
                final isHalfFilled =
                    index == rating.floor() && rating % 1 >= 0.5;
                return Icon(
                  isFilled || isHalfFilled ? Icons.star : Icons.star_border,
                  color: const Color(0xFFFF9800),
                  size: 32,
                );
              }),
              horizontalSpaceSmall,
              Text(
                (taskman.ratingAvg ?? 4).toStringAsFixed(1),
                style: appTextTheme.displayMedium?.copyWith(
                  color: AppColors.orangeColor,
                ),
              ),
            ],
          ),
          verticalSpaceSmall,
          Text(
            '${taskman.ratingCount ?? 130} Ratings',
            style: appTextTheme.headlineSmall?.copyWith(
              color: AppColors.secondary,
            ),
          ),
          verticalSpaceMedium,
          const Divider(height: 0),
          verticalSpaceMedium,
          Row(
            children: [
              SvgPicture.asset(SvgPaths.quoteIcon),
              horizontalSpaceSmall,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${taskman.name ?? 'Ashish'} is often appreciated for his',
                      style: appTextTheme.titleSmall?.copyWith(
                        fontSize: kIsWeb ? 12 : 12.sp,
                        color: Colors.black,
                      ),
                    ),
                    verticalSpaceSmall,
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: (taskman.appreciatedFor ??
                              ['Punctuality', 'Politeness'])
                          .map((tag) => Container(
                                padding: const EdgeInsets.all(
                                  8,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xffEBEBEB),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  tag,
                                  style: appTextTheme.headlineSmall?.copyWith(
                                    color: AppColors.secondary,
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          verticalSpaceMedium,
          const Divider(height: 0),
          verticalSpaceMedium,
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: ratings.length,
            itemBuilder: (context, index) =>
                _buildIndividualReview(ratings[index]),
            separatorBuilder: (BuildContext context, int index) {
              return verticalSpaceRegular;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildIndividualReview(TaskmanRatingModel rating) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey[300],
              ),
              child: Icon(
                Icons.person,
                color: Colors.grey[600],
                size: 20,
              ),
            ),
            horizontalSpaceSmall,
            Text(
              rating.userName,
              style: appTextTheme.titleSmall?.copyWith(
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Row(
              children: [
                const Icon(
                  Icons.star,
                  color: Color(0xFFFF9800),
                  size: 16,
                ),
                horizontalSpaceTiny,
                Text(
                  rating.rating.toString(),
                  style: appTextTheme.bodySmall?.copyWith(
                    color: const Color(0xFFFF9800),
                  ),
                ),
                horizontalSpaceSmall,
                Text(
                  DateFormat('MMM, yyyy').format(rating.createdAt),
                  style: appTextTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ),
        verticalSpaceSmall,
        Text(
          rating.description,
          style: appTextTheme.bodySmall?.copyWith(
            color: Colors.grey[700],
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
