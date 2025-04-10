import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/task/provider/fetch_inclusion_exclusion_provider.dart';
import 'package:bookmytask/feature/task/provider/service_note_provider.dart';
import 'package:bookmytask/feature/task/provider/service_procedure_step_provider.dart';
import 'package:bookmytask/feature/task/screens/task_details_screen.dart';
import 'package:bookmytask/feature/task/web_widgets/inclusive_exclusive_widget.dart';
import 'package:bookmytask/feature/task/widgets/procedure_timeline_steps_widget.dart';
import 'package:bookmytask/feature/task/widgets/service_policy_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/widgets/bmt_assurance_web_common.dart';
import '../../../profile/screens/web_profile_card/widgets/faq_widget.dart';
import '../../widgets/join_register_button.dart';

class WebTaskDetailsPage extends ConsumerWidget {
  const WebTaskDetailsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inclusionExclusion = ref.watch(inclusionExclusionProvider);
    final serviceNote = ref.watch(serviceNotesProvider);
    final procedureSteps = ref.watch(procedureStepsProvider);

    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: LayoutBuilder(
          builder: (context, constraints) {
            return SymmetricPadding(
              child: Column(
                children: [
                  verticalSpaceRegular,
                  Align(
                    alignment: Alignment.topLeft,
                    child: IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.arrow_back)),
                  ),
                  Expanded(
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
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildServiceBody(WidgetRef ref) {
    final procedureStepsAsync = ref.watch(procedureStepsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ServiceInclusionGroupWidget(),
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
          child: const TaskNotesCard(),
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
              const FAQWidget()
            ],
          ),
        ),
        verticalSpaceLarge,
        const ServicePolicyWidget(),
      ],
    );
  }
}
