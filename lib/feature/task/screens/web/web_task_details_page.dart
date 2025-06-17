import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/providers/service_procedure_step_provider.dart';
import 'package:bookmytask/feature/task/screens/task_details_screen.dart';
import 'package:bookmytask/feature/task/web_widgets/inclusive_exclusive_widget.dart';
import 'package:bookmytask/feature/task/widgets/procedure_timeline_steps_widget.dart';
import 'package:bookmytask/feature/task/widgets/service_policy_widget.dart';
import 'package:bookmytask/feature/task/widgets/task_faq_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/widgets/bmt_assurance_web_common.dart';
import '../../widgets/join_register_button.dart';

class WebTaskDetailsPage extends ConsumerWidget {
  const WebTaskDetailsPage(
      {super.key, required this.service, required this.categoryId});

  final ServiceModel service;
  final int categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      backgroundColor: Colors.white,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        height: MediaQuery.of(context).size.height * 0.7,
        constraints: const BoxConstraints(maxWidth: 1000),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.only(left: 24, right: 24, top: 24),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildServiceBody(ref),
                          verticalSpaceLarge,
                          const SizedBox(
                              height: 80), // Space for bottom buttons
                        ],
                      ),
                    ),
                    verticalSpaceMedium
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: -70,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xff6A6A6A))),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 32, vertical: 16),
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        "Book now",
                        style: appTextTheme.bodyMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton(
                      onPressed: () {
                        // Add task functionality
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 32, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        "Add task",
                        style: appTextTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              right: 0,
              top: -55,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.close, size: 20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceBody(WidgetRef ref) {
    final procedureStepsAsync =
        ref.watch(procedureStepsProvider(service.id ?? 0));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        verticalSpaceMedium,
        ServiceInclusionGroupWidget(serviceId: service.id ?? 0),
        verticalSpaceRegular,
        const JoinRegisterButtons(),
        verticalSpaceLarge,
        BmtAssuranceSectionWeb(
          titleFontSize: 24,
        ),
        verticalSpaceLarge,
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: const Color(0xfff2f2f2),
          ),
          child: TaskNotesCard(serviceId: service.id ?? 0),
        ),
        verticalSpaceLarge,
        Container(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: const Color(0xfff2f2f2),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                "Service procedure",
                style: appTextTheme.titleMedium,
              ),
              horizontalSpaceExtraLarge,
              Expanded(
                child: Column(
                  children: [
                    procedureStepsAsync.when(
                      data: (steps) {
                        if (steps.isEmpty) {
                          return const Center(
                            child: Text("No procedure steps available"),
                          );
                        }

                        final sortedSteps = List.of(steps);
                        sortedSteps.sort((a, b) =>
                            (a.stepOrder ?? 0).compareTo(b.stepOrder ?? 0));

                        return Column(
                          children: List.generate(sortedSteps.length, (index) {
                            final step = sortedSteps[index];

                            Widget icon;
                            switch (index) {
                              case 0:
                                icon = SvgPicture.asset(SvgPaths.distance,
                                    color: AppColors.secondary);
                                break;
                              case 1:
                                icon = const Icon(Icons.search,
                                    color: AppColors.secondary);
                                break;
                              case 2:
                                icon = SvgPicture.asset(SvgPaths.ruleSettings,
                                    color: AppColors.secondary);
                                break;
                              case 3:
                                icon = SvgPicture.asset(SvgPaths.logo,
                                    color: AppColors.secondary);
                                break;
                              default:
                                icon = const Icon(Icons.star_border_outlined,
                                    color: AppColors.secondary);
                            }

                            return ProcedureTimelineStepsWidget(
                              icon: icon,
                              title: step.name ?? 'Step ${index + 1}',
                              description: step.description ??
                                  'No description available',
                              isFirst: index == 0,
                              isLast: index == sortedSteps.length - 1,
                            );
                          }),
                        );
                      },
                      loading: () => const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      ),
                      error: (error, stack) => Center(
                        child: Text(
                          "Error loading procedure steps: ${error.toString()}",
                          style: appTextTheme.headlineSmall
                              ?.copyWith(color: Colors.red),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
        verticalSpaceLarge,
        Container(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: const Color(0xfff2f2f2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Frequently Asked Questions",
                style: appTextTheme.titleMedium
                    ?.copyWith(color: const Color(0xff6A6A6A)),
              ),
              verticalSpaceMedium,
              TaskFaqWidget(serviceId: service.id ?? 0)
            ],
          ),
        ),
        verticalSpaceLarge,
        const ServicePolicyWidget(),
      ],
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          service.name ?? 'Service',
          style: appTextTheme.titleMedium,
        ),
        verticalSpaceMedium,
        Text(
          'Need help with your tasks? Just BookMyTask!\n'
          'Our licensed professionals handle any job, big or small, at a fixed hourly rate.',
          style: appTextTheme.headlineSmall?.copyWith(
            color: AppColors.secondary,
          ),
        ),
        verticalSpaceRegular,
        Text(
          'Pay only for the time spent on your project—total control over your expenses!',
          style: appTextTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
