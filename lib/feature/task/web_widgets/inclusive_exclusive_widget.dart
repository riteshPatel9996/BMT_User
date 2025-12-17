import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/task/providers/fetch_inclusion_exclusion_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ServiceInclusionGroupWidget extends ConsumerStatefulWidget {
  const ServiceInclusionGroupWidget({
    required this.serviceName,
    required this.serviceId, super.key});
  final int serviceId;
  final String serviceName;

  @override
  ConsumerState<ServiceInclusionGroupWidget> createState() => _ServiceInclusionGroupWidgetState();
}

class _ServiceInclusionGroupWidgetState extends ConsumerState<ServiceInclusionGroupWidget> {
  final Map<String, bool> _expandedItems = {};

  void _toggleExpanded(String itemId) {
    setState(() {
      _expandedItems[itemId] = !(_expandedItems[itemId] ?? false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final inclusionExclusionAsync = ref.watch(inclusionExclusionProvider(widget.serviceId));
    return   inclusionExclusionAsync.when(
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
        return Stack(
          children: [
            Positioned(
              top: 0,
              bottom: 0,
              left: 0,
              right: 0,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(flex: 3), // Service column space
                  const Spacer(flex: 1), // Standard column space
                  Flexible(
                    flex: 1,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(8),
                          topLeft: Radius.circular(8),
                        ),
                      ),
                    )
                  ), // Club column with purple background
                  const Spacer(flex: 1), // Enterprise column space
                ],
              ),
            ),
            Column(
              children: [
                //Header
                serviceDetailHeader(widget.serviceName),

                ...groupedServices.entries.map((entry) {
                  final items = entry.value;
                  final firstItem = items.first;
                  final itemId = firstItem.itemId ?? '';
                  final isExpanded = _expandedItems[itemId] ?? false;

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
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          border: Border(
                            bottom: BorderSide(
                              color: Colors.grey.shade200,
                              width: 1,
                            ),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              flex: 3,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 16.0, horizontal: 16.0),
                                child: Row(
                                  children: [
                                    GestureDetector(
                                      onTap: () => _toggleExpanded(itemId),
                                      child: Icon(
                                        isExpanded 
                                            ? Icons.keyboard_arrow_up
                                            : Icons.keyboard_arrow_down,
                                        size: 20,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                    horizontalSpaceSmall,
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () => _toggleExpanded(itemId),
                                        child: Text(
                                          firstItem.name ?? 'Unknown Service',
                                          style:
                                          appTextTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w500,
                                            fontSize: kIsWeb ? 16 : 16.sp,
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            // Standard column
                            Expanded(
                              flex: 1,
                              child: Container(
                                alignment: Alignment.center,
                                padding:
                                const EdgeInsets.symmetric(vertical: 16.0),
                                child: Column(
                                  children: [
                                    Icon(
                                      standardInclusion
                                          ? Icons.check
                                          : Icons.close,
                                      color: standardInclusion
                                          ? AppColors.primary
                                          : Colors.black,
                                      size: 20,
                                    ),
                                    if (standardNote != null &&
                                        standardNote.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        standardNote,
                                        style:
                                        appTextTheme.displaySmall?.copyWith(
                                          fontSize: kIsWeb ? 10 : 10.sp,
                                          color: AppColors.secondary,
                                        ),
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),

                            // Club column
                            Expanded(
                              flex: 1,
                              child: Container(
                                alignment: Alignment.center,
                                padding:
                                const EdgeInsets.symmetric(vertical: 16.0),
                                child: Column(
                                  children: [
                                    Icon(
                                      clubInclusion ? Icons.check : Icons.close,
                                      color: clubInclusion
                                          ? Colors.amber
                                          : Colors.white70,
                                      size: 20,
                                    ),
                                    if (clubNote != null &&
                                        clubNote.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        clubNote,
                                        style:
                                        appTextTheme.displaySmall?.copyWith(
                                          fontSize: kIsWeb ? 10 : 10.sp,
                                          color: Colors.white70,
                                        ),
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),

                            // Enterprise column
                            Expanded(
                              flex: 1,
                              child: Container(
                                alignment: Alignment.center,
                                padding:
                                const EdgeInsets.symmetric(vertical: 16.0),
                                child: Column(
                                  children: [
                                    Icon(
                                      enterpriseInclusion
                                          ? Icons.check
                                          : Icons.close,
                                      color: enterpriseInclusion
                                          ? AppColors.primary
                                          : Colors.black,
                                      size: 20,
                                    ),
                                    if (enterpriseNote != null &&
                                        enterpriseNote.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        enterpriseNote,
                                        style:
                                        appTextTheme.displaySmall?.copyWith(
                                          fontSize: kIsWeb ? 10 : 10.sp,
                                          color: AppColors.secondary,
                                        ),
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Description section (expandable)
                      if (isExpanded) ...[
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            border: Border(
                              bottom: BorderSide(
                                color: Colors.grey.shade200,
                                width: 1,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16.0, vertical: 12.0),
                                  child: Text(
                                    firstItem.description ?? 'No description available',
                                    style: appTextTheme.displaySmall?.copyWith(
                                      color: AppColors.secondary,
                                      height: 1.4,
                                      fontSize: kIsWeb ? 14 : 14.sp,
                                    ),
                                  ),
                                ),
                              ),
                              // Empty spaces for other columns to maintain alignment
                              const Expanded(flex: 1, child: SizedBox()),
                              const Expanded(flex: 1, child: SizedBox()),
                              const Expanded(flex: 1, child: SizedBox()),
                            ],
                          ),
                        ),
                      ],
                    ],
                  );
                }),
              ],
            ),
          ],
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(40.0),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (er, st) => Center(
        child: Padding(
          padding: const EdgeInsets.all(40.0),
          child: Text(
            "Error loading services: ${er.toString()}",
            style: appTextTheme.headlineSmall?.copyWith(color: Colors.red),
          ),
        ),
      ),
    );
  }

  Widget serviceDetailHeader(String serviceName) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Service column
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(serviceName, style: appTextTheme.titleMedium),
              verticalSpaceMedium,
              Text(
                'Need electrical work? Just BookMyTask!\nOur licensed electricians handle any job, big or \nsmall, at a fixed hourly rate.',
                style: appTextTheme.headlineSmall?.copyWith(
                  color: AppColors.secondary,
                ),
              ),
              verticalSpaceRegular,
              Text(
                'Pay only for the time spent on your project—\ntotal control over your expenses!',
                style: appTextTheme.titleSmall?.copyWith(
                  color: Colors.black,
                  fontSize: kIsWeb ? 14 : 14.sp,
                ),
              ),
            ],
          ),
        ),

        // Standard column
        Expanded(
          flex: 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Text('Standard \nMembers',
                textAlign: TextAlign.center, style: appTextTheme.titleMedium),
          ),
        ),

        // Club column
        Expanded(
          flex: 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Club \nMembers',
                  textAlign: TextAlign.center,
                  style: appTextTheme.titleMedium
                      ?.copyWith(color: Colors.orangeAccent),
                ),
                verticalSpaceRegular,
                Text(
                  'Introductory offer',
                  textAlign: TextAlign.center,
                  style: appTextTheme.displaySmall?.copyWith(
                    color: Colors.white,
                  ),
                ),
                verticalSpaceTiny,
                Text(
                  '₹50 for 3 months',
                  textAlign: TextAlign.center,
                  style: appTextTheme.bodySmall?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Enterprise column
        Expanded(
          flex: 1,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Enterprise \nSolutions',
                    textAlign: TextAlign.center,
                    style: appTextTheme.titleMedium),
                verticalSpaceRegular,
                Text('Get',
                    textAlign: TextAlign.center,
                    style: appTextTheme.displaySmall
                        ?.copyWith(color: AppColors.secondary)),
                verticalSpaceTiny,
                Text('GST Tax Invoices',
                    textAlign: TextAlign.center,
                    style: appTextTheme.bodySmall
                        ?.copyWith(color: AppColors.secondary)),
              ],
            ),
          ),
        ),
      ],
    );
  }

}
