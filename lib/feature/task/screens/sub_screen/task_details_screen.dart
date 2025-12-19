import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/gradients.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/core/widgets/checkmark_indicator.dart';
import 'package:bookmytask/feature/cart/providers/cart_notifier.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/providers/fetch_inclusion_exclusion_provider.dart';
import 'package:bookmytask/feature/task/providers/service_note_provider.dart';
import 'package:bookmytask/feature/task/providers/service_procedure_step_provider.dart';
import 'package:bookmytask/feature/task/widgets/join_register_button.dart';
import 'package:bookmytask/feature/task/widgets/procedure_timeline_steps_widget.dart';
import 'package:bookmytask/feature/task/widgets/task_faq_widget.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../core/constants/paths.dart';
import '../../../../core/provider/guest_login_provider.dart';
import '../../../interior/web_widgets/faq.dart';
import '../../../service/web_widgets/bmt_assurance.dart';
import '../../widgets/service_policy_widget.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TaskDetailsScreen extends StatelessWidget {
  const TaskDetailsScreen(
      {required this.service,
      this.packageId,
      this.packageBookingId,
      this.isPackageServiceBooking = false,
      super.key});
  final ServiceModel service;
  final int? packageId;
  final int? packageBookingId;
  final bool isPackageServiceBooking;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.94,
          snap: true,
          snapSizes: const [0.7, 0.94],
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
                TaskDetails(
                  service: service,
                  scrollController: scrollController,
                  packageId: packageId,
                  packageBookingId: packageBookingId,
                  isPackageServiceBooking: isPackageServiceBooking,
                ),
              ],
            );
          }),
    );
  }
}

class TaskDetails extends ConsumerStatefulWidget {
  const TaskDetails(
      {required this.service,
      required this.scrollController,
      this.packageId,
      this.packageBookingId,
      this.isPackageServiceBooking = false,
      super.key});

  final ServiceModel service;
  final ScrollController scrollController;
  final int? packageId;
  final int? packageBookingId;
  final bool isPackageServiceBooking;

  @override
  ConsumerState<TaskDetails> createState() => _TaskDetailsState();
}

class _TaskDetailsState extends ConsumerState<TaskDetails> {
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _isLoadingNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
      ),
      child: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: ListView(
                  padding:
                      const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  controller: widget.scrollController,
                  children: [
                    _buildHeader(serviceId: widget.service.id!,serviceName: widget.service.name ?? 'Electrical Service'),
                    verticalSpaceMedium,
                    BannerImage(serviceId: widget.service.id),
                    _buildPricingTiers(),
                    _buildServicesList(widget.service.id ?? 0),
                    verticalSpaceMedium,
                    const JoinRegisterButtons(),
                    verticalSpaceMedium,
                    const BmTaskAssuranceCard(),
                    verticalSpaceMedium,
                    TaskNotesCard(
                      serviceId: widget.service.id ?? 0,
                    ),
                    verticalSpaceMedium,
                    ServiceProcedureCard(
                      serviceId: widget.service.id ?? 0,
                    ),
                    verticalSpaceMedium,
                    TaskFaqWidget(
                      serviceId: widget.service.id ?? 0,
                    ),
                    verticalSpaceMedium,
                    Text(
                      "Best selling service",
                      style: appTextTheme.titleMedium,
                    ),
                    verticalSpaceRegular,
                    SizedBox(
                      height: 200,
                      child: ListView(
                        physics: const ClampingScrollPhysics(),
                        scrollDirection: Axis.horizontal,
                        children: [
                          _buildServiceCard('IKEA Assembly', 'Flat 30% off'),
                          _buildServiceCard('IKEA Assembly', 'Flat 30% off'),
                          _buildServiceCard('IKEA Assembly', 'Flat 30% off'),
                          horizontalSpaceRegular
                        ],
                      ),
                    ),
                    verticalSpaceMedium,
                    const ServicePolicyWidget(),
                    verticalSpaceLarge100
                  ],
                ),
              ),
            ],
          ),
          Align(
              alignment: Alignment.bottomCenter,
              child: _buildAddTaskButton(context)),
        ],
      ),
    );
  }

  Widget _buildServiceCard(String title, String discount) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            color: const Color(0xfff2f2f2)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 144,
              height: 144,
              decoration: BoxDecoration(
                  image: const DecorationImage(
                      image: AssetImage(AppPaths.carPersonIcon),
                      fit: BoxFit.cover),
                  borderRadius: BorderRadius.circular(5),
                  color: const Color(0xff9a31b7)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xff61007D), Color(0xffB000E3)]),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      discount,
                      style: appTextTheme.titleSmall
                          ?.copyWith(color: Colors.white, fontSize: kIsWeb ? 14 : 14.sp),
                    ),
                  ),
                ],
              ),
            ),
            verticalSpaceSmall,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text('IKEA Assembly',
                  style: appTextTheme.headlineSmall
                      ?.copyWith(color: AppColors.primary)),
            ),
            verticalSpaceSmall,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text('Starting at ₹32 an hour',
                  style: appTextTheme.displaySmall
                      ?.copyWith(color: AppColors.secondary)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader({required int serviceId,required String serviceName}) {
    final serviceParagraphAsync = ref.watch(serviceParagraphProvider(serviceId ?? 0));
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              serviceName ,
              style: appTextTheme.titleMedium,
            ),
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
        serviceParagraphAsync.when(
          data: (paragraphs) {
            if (paragraphs.isEmpty || paragraphs.first.paragraph == null) {
              // Fallback to default text if no paragraph data
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Need electrical work? Just BookMyTask!\n'
                    'Our licensed electricians handle any job, big or small, at a fixed hourly rate.',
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
          loading: () => Text("..."),
          error: (error, stack) =>  Text("Internal Error ${error.toString}"),
        ),
      ],
    );
  }

  Widget _buildPricingTiers() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPricingCard(
          title: 'Standard',
          color: Colors.white,
          boxColor: AppColors.primary,
        ),
        horizontalSpaceTiny,
        _buildPricingCard(
          title: 'Club',
          subtitle: 'Introductory offer',
          price: '₹50 for 3 months',
        ),
        horizontalSpaceTiny,
        _buildPricingCard(
          title: 'Enterprise',
          color: Colors.white,
          boxColor: AppColors.greyColor2,
          subtitle: 'Get',
          price: 'GST Tax Invoices',
        ),
      ],
    );
  }

  Widget _buildPricingCard({
    required String title,
    Color? color,
    String? subtitle,
    String? price,
    Color? boxColor,
  }) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: boxColor,
              gradient: boxColor == null ? Gradients.secondaryGradient : null,
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Center(
              child: Text(
                title,
                style: appTextTheme.titleSmall?.copyWith(
                  color: color,
                ),
              ),
            ),
          ),
          verticalSpaceRegular,
          if (subtitle != null) ...[
            Text(
              subtitle,
              style: appTextTheme.displaySmall
                  ?.copyWith(color: Colors.grey.shade600),
            ),
          ],
          verticalSpaceTiny,
          if (price != null) ...[
            Text(price,
                style: appTextTheme.displaySmall?.copyWith(
                    color: AppColors.greyColor2,
                    fontWeight: FontWeight.w500,
                    fontSize: kIsWeb ? 14 : 14.sp)),
          ],
        ],
      ),
    );
  }

  Widget _buildServicesList(int serviceId) {
    final inclusionExclusionAsync =
        ref.watch(inclusionExclusionProvider(serviceId));

    return inclusionExclusionAsync.when(
      data: (inclusionExclusion) {
        final Map<String, List<dynamic>> groupedServices = {};

        for (var item in inclusionExclusion) {
          if (item.itemId != null) {
            final itemId = item.itemId!;
            if (!groupedServices.containsKey(itemId)) {
              groupedServices[itemId] = [];
            }
            groupedServices[itemId]!.add(item);
          }
        }

        return Column(
          children: groupedServices.entries.map((entry) {
            final items = entry.value;
            final firstItem = items.first;

            bool standardInclusion = false;
            bool clubInclusion = false;
            bool enterpriseInclusion = false;
            String? standardNote;
            String? clubNote;
            String? enterpriseNote;

            for (var item in items) {
              if (item.planName == "Standard Members") {
                standardInclusion = item.inclusion ?? false;
                standardNote = item.note;
              } else if (item.planName == "Club Members") {
                clubInclusion = item.inclusion ?? false;
                clubNote = item.note;
              } else if (item.planName == "Enterprice Solutions") {
                enterpriseInclusion = item.inclusion ?? false;
                enterpriseNote = item.note;
              }
            }

            return Column(
              children: [
                Theme(
                  data: Theme.of(context).copyWith(
                    dividerColor: Colors.transparent,
                  ),
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    childrenPadding: EdgeInsets.zero,
                    expandedCrossAxisAlignment: CrossAxisAlignment.start,
                    iconColor: AppColors.greyColor2,
                    title: Text(
                      firstItem.name ?? 'Unknown Service',
                      style: appTextTheme.titleSmall
                          ?.copyWith(fontSize: kIsWeb ? 16 : 16.sp, color: Colors.black),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Text(
                          firstItem.description ?? 'No description available',
                          style: appTextTheme.displaySmall?.copyWith(
                            color: AppColors.greyColor2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, thickness: 1, indent: 0, endIndent: 0),
                verticalSpaceSmall,
                SymmetricPadding.horizontal(
                  child: CheckmarkIndicator(
                    standardInclusion: standardInclusion,
                    clubInclusion: clubInclusion,
                    enterpriseInclusion: enterpriseInclusion,
                    standardNote: standardNote,
                    clubNote: clubNote,
                    enterpriseNote: enterpriseNote,
                  ),
                ),
                verticalSpaceSmall
              ],
            );
          }).toList(),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: Text(
          "Error loading services: ${error.toString()}",
          style: appTextTheme.headlineSmall?.copyWith(color: Colors.red),
        ),
      ),
    );
  }

  Widget _buildAddTaskButton(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final isMobileDevice = ref.watch(checkDeviceProvider);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: ValueListenableBuilder<bool>(
          valueListenable: _isLoadingNotifier,
          builder: (context, isLoading, _) {
            return ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16.0),
              ),
              onPressed: isLoading
                  ? null
                  : () async {
                      if (AuthGuard.requireAuth(context, ref)) {
                        _isLoadingNotifier.value = true;
                        try {
                          await ref
                              .read(cartNotifierProvider.notifier)
                              .addToCart(
                                service: widget.service,
                                context: context,
                                packageId: widget.packageId,
                                packageBookingId: widget.packageBookingId,
                                isPackageServiceBooking:
                                    widget.isPackageServiceBooking,
                                isFromTaskDetails: true,
                              );
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text('Failed to add service: $e')),
                            );
                          }
                        } finally {
                          _isLoadingNotifier.value = false;
                        }
                      }
                    },
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.0,
                      ),
                    )
                  :  Text(
                      'Add task',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: kIsWeb ? 16 : 16.sp,
                      ),
                    ),
            );
          },
        ),
      ),
    );
  }
}

class BannerImage extends ConsumerWidget {
  const BannerImage({super.key, required this.serviceId});
  final int? serviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serviceBannerImg = ref.watch(bannerImageProvider(serviceId ?? 0));

    return serviceBannerImg.when(
        data: (img) {
          if (img.isEmpty) {
            return const SizedBox.shrink();
          }
          return Column(
            children: [
              Container(
                  width: double.infinity,
                  height: 188,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: CachedNetworkImage(
                    imageUrl: img.first.imageUrl ?? '',
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: Colors.grey[300],
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    errorWidget: (context, url, error) => Image.network(
                      'https://cdn.pixabay.com/photo/2015/11/06/15/14/service-1028805_640.jpg',
                      fit: BoxFit.cover,
                    ),
                  )),
              verticalSpaceRegular,
            ],
          );
        },
        error: (er, st) => Text("Banner Image Not Coming ${er.toString()}"),
        loading: () => Text(""));
  }
}

class TaskNotesCard extends ConsumerWidget {
  TaskNotesCard({this.serviceId, super.key});
  int? serviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serviceNoteAsync = ref.watch(serviceNotesProvider(serviceId ?? 0));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xffF2F2F2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          serviceNoteAsync.when(
            data: (notes) {
              if (notes.isEmpty) {
                return const Center(
                  child: Text("No service notes available"),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Please Note',
                      style: appTextTheme.titleMedium?.copyWith(
                        color: AppColors.primary,
                      )),
                  verticalSpaceRegular,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: notes.map((note) {
                      return HtmlWidget(
                        note.note ?? '',
                        customStylesBuilder: (element) {
                          if (element.localName == 'strong' ||
                              element.localName == 'b') {
                            return {
                              'color':
                                  '#${AppColors.primary.value.toRadixString(16).substring(2)}'
                            };
                          }
                          if (element.localName == 'h3') {
                            return {
                              'color':
                                  '#${AppColors.primary.value.toRadixString(16).substring(2)}',
                              'font-size': '18px',
                              'font-weight': 'bold',
                              'margin-bottom': '16px',
                            };
                          }
                          return {
                            'color':
                                '#${AppColors.secondary.value.toRadixString(16).substring(2)}',
                            'font-size': '14px',
                          };
                        },
                        textStyle: appTextTheme.displaySmall?.copyWith(
                          fontSize: kIsWeb ? 14 : 14.sp,
                          color: AppColors.secondary,
                        ),
                        onTapUrl: (url) {
                          // Handle URL taps if needed
                          return true;
                        },
                      );
                    }).toList(),
                  ),
                ],
              );
            },
            loading: () => const Center(
              child: CircularProgressIndicator(),
            ),
            error: (error, stack) => Center(
              child: Text(
                "Error loading notes: ${error.toString()}",
                style: appTextTheme.headlineSmall?.copyWith(
                  color: Colors.red,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ServiceProcedureCard extends ConsumerWidget {
  ServiceProcedureCard({required this.serviceId, super.key});
  int serviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final procedureStepsAsync = ref.watch(procedureStepsProvider(serviceId));

    return procedureStepsAsync.when(
      data: (steps) {
        if (steps.isEmpty) {
          return const SizedBox.shrink();
        }

        final sortedSteps = List.of(steps);
        sortedSteps
            .sort((a, b) => (a.stepOrder ?? 0).compareTo(b.stepOrder ?? 0));

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xffF2F2F2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Service procedure',
                  style: appTextTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                  )),
              verticalSpaceRegular,
              Column(
                children: List.generate(sortedSteps.length, (index) {
                  final step = sortedSteps[index];

                  // Select icon based on step index
                  Widget icon;
                  switch (index) {
                    case 0:
                      icon = SvgPicture.asset(SvgPaths.distance,
                          color: AppColors.secondary);
                      break;
                    case 1:
                      icon =
                          const Icon(Icons.search, color: AppColors.secondary);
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
                    description: step.description ?? 'No description available',
                    isFirst: index == 0,
                    isLast: index == sortedSteps.length - 1,
                  );
                }),
              ),
            ],
          ),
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
          style: appTextTheme.headlineSmall?.copyWith(color: Colors.red),
        ),
      ),
    );
  }
}

class FaqCard extends StatelessWidget {
  const FaqCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xffF2F2F2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const FaqWidget(),
      ),
    );
  }
}
