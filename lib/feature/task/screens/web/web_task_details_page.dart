import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/cart/providers/cart_notifier.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/providers/fetch_inclusion_exclusion_provider.dart';
import 'package:bookmytask/feature/task/providers/service_procedure_step_provider.dart';
import 'package:bookmytask/feature/task/providers/service_note_provider.dart';
import 'package:bookmytask/feature/task/providers/fetch_faq_provider.dart';
import 'package:bookmytask/feature/task/screens/sub_screen/task_details_screen.dart';
import 'package:bookmytask/feature/task/web_widgets/inclusive_exclusive_widget.dart';
import 'package:bookmytask/feature/task/widgets/procedure_timeline_steps_widget.dart';
import 'package:bookmytask/feature/task/widgets/service_policy_widget.dart';
import 'package:bookmytask/feature/task/widgets/task_faq_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import '../../../../core/widgets/bmt_assurance_web_common.dart';
import '../../widgets/join_register_button.dart';

class WebTaskDetailsPage extends ConsumerStatefulWidget {
  const WebTaskDetailsPage({
    super.key,
    required this.service,
    required this.categoryId,
    this.packageId,
    this.packageBookingId,
    this.isPackageServiceBooking = false,
  });

  final ServiceModel service;
  final int categoryId;
  final int? packageId;
  final int? packageBookingId;
  final bool isPackageServiceBooking;

  @override
  ConsumerState<WebTaskDetailsPage> createState() => _WebTaskDetailsPageState();
}

class _WebTaskDetailsPageState extends ConsumerState<WebTaskDetailsPage> {
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _isLoadingNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      backgroundColor: Colors.transparent,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        height: MediaQuery.of(context).size.height * 0.8,
        constraints: const BoxConstraints(maxWidth: 1000),
        child: Column(
          // clipBehavior: Clip.none,
          children: [
            GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Align(
                  alignment: Alignment.topRight,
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
            verticalSpaceRegular,
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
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
                            verticalSpaceMedium
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),),
            verticalSpaceMedium,
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xff6A6A6A))),
              child: Align(
                alignment: Alignment.topRight,
                child: ValueListenableBuilder<bool>(
                  valueListenable: _isLoadingNotifier,
                  builder: (context, isLoading, _) {
                    return ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : () async {
                              _isLoadingNotifier.value = true;
                              try {
                                  await ref.read(cartNotifierProvider.notifier).addToCart(
                                        service: widget.service,
                                        context: context,
                                        packageId: widget.packageId,
                                        packageBookingId: widget.packageBookingId,
                                        isPackageServiceBooking: widget.isPackageServiceBooking,
                                        isFromTaskDetails: true,
                                      );
                              } catch (e) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Failed to add service: $e')),
                                  );
                                }
                              } finally {
                                _isLoadingNotifier.value = false;
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 32, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.0,
                              ),
                            )
                          : Text(
                              "Add task",
                              style: appTextTheme.bodyMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                    );
                  },
                ),
              ),
            ),
            // Positioned(
            //   left: 0,
            //   right: 0,
            //   bottom: 0,
            //   child: Container(
            //     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            //     decoration: BoxDecoration(
            //         color: Colors.white,
            //         borderRadius: BorderRadius.circular(8),
            //         border: Border.all(color: const Color(0xff6A6A6A))),
            //     child: GestureDetector(
            //       onTap: () => print("Container tapped"),
            //       child: Align(
            //         alignment: Alignment.topRight,
            //         child: ValueListenableBuilder<bool>(
            //           valueListenable: _isLoadingNotifier,
            //           builder: (context, isLoading, _) {
            //             return ElevatedButton(
            //               onPressed: () => print("Button tapped"),
            //               style: ElevatedButton.styleFrom(
            //                 backgroundColor: AppColors.primary,
            //                 padding: const EdgeInsets.symmetric(
            //                     horizontal: 32, vertical: 16),
            //                 shape: RoundedRectangleBorder(
            //                   borderRadius: BorderRadius.circular(8),
            //                 ),
            //               ),
            //               child: isLoading
            //                   ? const SizedBox(
            //                       height: 20,
            //                       width: 20,
            //                       child: CircularProgressIndicator(
            //                         color: Colors.white,
            //                         strokeWidth: 2.0,
            //                       ),
            //                     )
            //                   : Text(
            //                       "Add task",
            //                       style: appTextTheme.bodyMedium?.copyWith(
            //                         color: Colors.white,
            //                         fontWeight: FontWeight.w500,
            //                       ),
            //                     ),
            //             );
            //           },
            //         ),
            //       ),
            //     ),
            //   ),
            // ),
            // Positioned(
            //   right: 0,
            //   top: -55,
            //   child: GestureDetector(
            //     onTap: () => Navigator.of(context).pop(),
            //     child: Container(
            //       padding: const EdgeInsets.all(8),
            //       decoration: BoxDecoration(
            //         color: Colors.white,
            //         shape: BoxShape.circle,
            //         boxShadow: [
            //           BoxShadow(
            //             color: Colors.black.withOpacity(0.1),
            //             blurRadius: 4,
            //           ),
            //         ],
            //       ),
            //       child: const Icon(Icons.close, size: 20),
            //     ),
            //   ),
            // ),

          ],
        ),
      ),
    );
  }

  Widget _buildServiceBody(WidgetRef ref) {
    final procedureStepsAsync = ref.watch(procedureStepsProvider(widget.service.id ?? 0));
    final serviceNoteAsync = ref.watch(serviceNotesProvider(widget.service.id ?? 0));
    final faqAsync = ref.watch(faqProvider(widget.service.id ?? 0));
    final serviceParagraphAsync = ref.watch(serviceParagraphProvider(widget.service.id ?? 0));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Service Name
        Text(
          widget.service.name ?? "",
          style: appTextTheme.titleMedium,
        ),
        verticalSpaceMedium,
        // Service Paragraph
        serviceParagraphAsync.when(
          data: (paragraphs) {
            if (paragraphs.isEmpty || paragraphs.first.paragraph == null) {
              return const SizedBox.shrink();
            }
            
            return HtmlWidget(
              paragraphs.first.paragraph ?? '',
              customStylesBuilder: (element) {
                if (element.localName == 'p') {
                  return {
                    'color': '#${AppColors.secondary.value.toRadixString(16).substring(2)}',
                    'font-size': '14px',
                    'line-height': '1.5',
                    'margin': '0 0 8px 0',
                  };
                }
                if (element.localName == 'br') {
                  return {
                    'margin': '8px 0',
                  };
                }
                // Handle bold text - make it primary color
                if (element.localName == 'strong' ||
                    element.localName == 'b') {
                  return {
                    'color':
                        '#${AppColors.primary.value.toRadixString(16).substring(2)}',
                    'font-weight': 'bold',
                    'font-size': '14px',
                  };
                }
                return {
                  'color': '#${AppColors.secondary.value.toRadixString(16).substring(2)}',
                  'font-size': '14px',
                };
              },
              textStyle: appTextTheme.headlineSmall?.copyWith(
                color: AppColors.secondary,
              ),
              onTapUrl: (url) {
                return true;
              },
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (error, stack) => const SizedBox.shrink(),
        ),
        verticalSpaceLarge,
        ServiceInclusionGroupWidget(
            serviceName: widget.service.name ?? "",
            serviceId: widget.service.id ?? 0),
        verticalSpaceRegular,
        const JoinRegisterButtons(),
        verticalSpaceLarge,
        BmtAssuranceSectionWeb(
          titleFontSize: 24,
        ),
        // Conditionally show service notes section
        serviceNoteAsync.when(
          data: (notes) {
            if (notes.isEmpty) {
              return const SizedBox.shrink();
            }
            return Column(
              children: [
                verticalSpaceLarge,
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: const Color(0xfff2f2f2),
                  ),
                  child: TaskNotesCard(serviceId: widget.service.id ?? 0),
                ),
              ],
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (error, stack) => const SizedBox.shrink(),
        ),
        // Conditionally show service procedure section
        procedureStepsAsync.when(
          data: (steps) {
            if (steps.isEmpty) {
              return const SizedBox.shrink();
            }
            
            final sortedSteps = List.of(steps);
            sortedSteps.sort((a, b) =>
                (a.stepOrder ?? 0).compareTo(b.stepOrder ?? 0));
            
            return Column(
              children: [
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
                        ),
                      )
                    ],
                  ),
                ),
              ],
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (error, stack) => const SizedBox.shrink(),
        ),
        // Conditionally show FAQ section
        faqAsync.when(
          data: (faqs) {
            if (faqs.isEmpty) {
              return const SizedBox.shrink();
            }
            return Column(
              children: [
                verticalSpaceLarge,
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: const Color(0xfff2f2f2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [TaskFaqWidget(serviceId: widget.service.id ?? 0)],
                  ),
                ),
              ],
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (error, stack) => const SizedBox.shrink(),
        ),
        verticalSpaceSemiLarge,
        const ServicePolicyWidget(),
      ],
    );
  }
}
