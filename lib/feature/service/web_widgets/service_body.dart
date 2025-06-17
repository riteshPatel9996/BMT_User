import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/home/widgets/discount_sercvices_widget.dart';
import 'package:bookmytask/feature/profile/widgets/booking_card.dart';
import 'package:bookmytask/feature/service/web_widgets/bmt_assurance.dart';
import 'package:bookmytask/feature/service/web_widgets/club_category_card.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:bookmytask/feature/task/providers/questionnaire_provider.dart';
import 'package:bookmytask/feature/task/providers/service_provider.dart';
import 'package:bookmytask/feature/task/providers/tags_provider.dart';
import 'package:bookmytask/feature/task/screens/web/web_task_details_page.dart';
import 'package:bookmytask/feature/task/widgets/add_task.dart';
import 'package:bookmytask/feature/task/widgets/dynamic_questionnaire.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../home/widgets/app_promotion.dart';
import '../../task/widgets/task_category_filter.dart';

class ServiceBody extends ConsumerStatefulWidget {
  ServiceBody(
      {required this.categoryName, required this.categoryId, super.key});
  int categoryId;
  String categoryName;
  @override
  ConsumerState<ServiceBody> createState() => _ServiceBodyState();
}

class _ServiceBodyState extends ConsumerState<ServiceBody> {
  final Map<int, bool> _loadingStates = {};
  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return isTablet
        ? _buildTabletLayout()
        : _buildDesktopLayout(
            isMobile, isTablet, widget.categoryId, widget.categoryName);
  }

  Widget _buildTabletLayout() {
    return Column(
      children: [
        const TaskCategoryFilterWidget(),
        verticalSpaceRegular,
        _buildServiceSection(widget.categoryId, widget.categoryName),
      ],
    );
  }

  Widget _buildDesktopLayout(
      bool isMobile, bool isTablet, int categoryId, String categoryName) {
    final tagsAsync = ref.watch(tagsProvider);

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
              horizontal: isMobile
                  ? 16
                  : isTablet
                      ? 0
                      : 121),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: tagsAsync.when(
                  loading: () => const CircularProgressIndicator(),
                  error: (error, stackTrace) =>
                      Text('Error: ${error.toString()}'),
                  data: (tags) => Column(
                    children: tags.map((tag) {
                      final index = tags.indexOf(tag);
                      return Column(
                        children: [
                          _buildNavItem(
                              tag.icon ?? Icons.local_offer, tag.name, tag.id),
                          if (index < tags.length - 1) verticalSpaceMedium,
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
              horizontalSpaceMedium,
              Expanded(
                child: _buildServiceSection(categoryId, categoryName),
              ),
            ],
          ),
        ),
        verticalSpaceLarge120,
        Align(
          alignment: Alignment.center,
          child: Text(
            "Looking for Something Else?",
            textAlign: TextAlign.center,
            style: appTextTheme.titleLarge?.copyWith(fontSize: 32),
          ),
        ),
        verticalSpaceMediumLarge,
        Padding(
          padding: EdgeInsets.symmetric(
              horizontal: isMobile
                  ? 16
                  : isTablet
                      ? 0
                      : 121),
          child: const DiscountServicesWidget(),
        ),
        verticalSpaceLarge120,
        const AppPromotion(),
        verticalSpaceLarge120,
      ],
    );
  }

  Widget _buildServiceSection(int categoryId, String categoryName) {
    final selectedTagId = ref.watch(selectedTagProvider);

    // Pass null for "All" tag, otherwise pass the actual tag ID
    final tagIdToPass = (selectedTagId == null || selectedTagId == allTagId)
        ? null
        : selectedTagId;

    final servicesAsync = ref.watch(fetchServicesAndPackageProvider(
        (categoryId: categoryId, tagId: tagIdToPass)));
    final tagsAsync = ref.watch(tagsProvider);

    String navTitle = "All";
    IconData? navIcon;
    tagsAsync.whenData((tags) {
      final selectedTag = tags.firstWhere(
        (tag) => tag.id == selectedTagId,
        orElse: () => tags.first,
      );
      navTitle = selectedTag.name;
      navIcon = selectedTag.icon;
    });

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    navIcon ?? Icons.local_offer,
                    color: AppColors.primary,
                    size: 16,
                  ),
                  horizontalSpaceTiny,
                  Text(
                    navTitle,
                    style: (appTextTheme.displaySmall)?.copyWith(
                      fontSize: 12,
                      color: AppColors.primary,
                    ),
                  ),
                  horizontalSpaceSmall,
                  const Expanded(
                      child: Padding(
                    padding: EdgeInsets.only(top: 8.0, bottom: 8),
                    child: Divider(
                      color: AppColors.primary,
                    ),
                  )),
                ],
              ),
              verticalSpaceMedium,
              servicesAsync.when(
                data: (services) {
                  if (services.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Text('No services found for this category'),
                      ),
                    );
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: services.length,
                    itemBuilder: (context, index) {
                      final service = services[index];
                      return _buildServiceCardWithTitle(service);
                    },
                    separatorBuilder: (context, index) => verticalSpaceMedium,
                  );
                },
                error: (error, stackTrace) => Center(
                  child: Text('Error: ${error.toString()}'),
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
              ),
            ],
          ),
        ),
        horizontalSpaceMedium,
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "$categoryName in Mumbai",
                style: appTextTheme.titleMedium?.copyWith(
                  fontSize: 24,
                  color: AppColors.primary,
                ),
              ),
              verticalSpaceMediumLarge,
              Container(
                height: 307,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  image: const DecorationImage(
                    fit: BoxFit.cover,
                    image: AssetImage(AppPaths.carPersonIcon),
                  ),
                ),
              ),
              // verticalSpaceMedium,
              // const BmTaskAssuranceCardWeb(),
              // verticalSpaceMedium,
              // const ClubCardCategory(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNavItem(IconData icon, String text, int tagId) {
    final selectedTagId = ref.watch(selectedTagProvider);
    bool isSelected = selectedTagId == tagId;

    return Column(
      children: [
        InkWell(
          onTap: () {
            ref.read(selectedTagProvider.notifier).state = tagId;
          },
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color:
                    isSelected ? Colors.transparent : const Color(0xffCACACA),
              ),
              color: isSelected ? const Color(0xffCACACA) : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : const Color(0xff6A6A6A),
                size: 24,
              ),
            ),
          ),
        ),
        verticalSpaceSmall,
        Text(
          text,
          style: appTextTheme.displaySmall
              ?.copyWith(color: const Color(0xff6A6A6A)),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildServiceCardWithTitle(ServiceModel service) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (service.discountValue != null && service.discountValue != 0) ...[
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration:
                  getBoxDecorationByMembership(service.membershipName ?? ""),
              child: Text(
                service.discountType == "FLAT"
                    ? 'Flat ${service.discountValue ?? 0}% off'
                    : '${service.discountValue ?? 0}% Savings',
                style: appTextTheme.titleSmall?.copyWith(
                    fontSize: 15,
                    color: service.membershipName == "GENERAL"
                        ? Colors.white
                        : AppColors.primary),
              )),
          verticalSpaceRegular,
        ],
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xffCACACA)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (service.discountValue != null && service.discountValue != 0)
                verticalSpaceRegular,
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xffF2F2F2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name ?? "",
                      style: appTextTheme.bodyMedium
                          ?.copyWith(color: AppColors.primary, fontSize: 18),
                    ),
                    if (service.categories != null &&
                        service.categories!.isNotEmpty) ...[
                      verticalSpaceTiny,
                      Text(
                        service.categories!.join(' / '),
                        style: appTextTheme.displaySmall?.copyWith(
                          fontSize: 10,
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              verticalSpaceRegular,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        image: const DecorationImage(
                          fit: BoxFit.cover,
                          image: AssetImage(AppPaths.carPersonIcon),
                        )),
                  ),
                  horizontalSpaceRegular,
                  Expanded(
                      child: Column(
                    children: [
                      _buildServicePoint(service.description),
                      verticalSpaceSmall,
                      Align(
                        alignment: Alignment.bottomRight,
                        child: InkWell(
                          onTap: () {
                            showDialog(
                                context: context,
                                builder: (context) {
                                  return WebTaskDetailsPage(service: service, categoryId: widget.categoryId);
                                });
                          },
                          child: Text(
                            "View details",
                            style: appTextTheme.titleSmall?.copyWith(
                                fontSize: 14,
                                decoration: TextDecoration.underline),
                          ),
                        ),
                      )
                    ],
                  )),
                ],
              ),
              verticalSpaceRegular,
              const Divider(
                height: 0,
                color: AppColors.secondary,
              ),
              verticalSpaceRegular,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  service.pricingType == "DIRECT"
                      ? buildDirectPrice(service)
                      : buildStartingPrice(service),
                  // Row(
                  //   children: [
                  //     RichText(
                  //       text: TextSpan(
                  //         style: appTextTheme.bodyMedium?.copyWith(
                  //           fontSize: 18,
                  //           color: AppColors.primary,
                  //         ),
                  //         children: [

                  //           if (service.discountValue != null &&service.discountValue != 0 ) ...[
                  //             TextSpan(
                  //               text: '₹${service.price ?? 0}',
                  //               style: appTextTheme.bodyMedium?.copyWith(
                  //                 color: const Color(0xffCACACA),
                  //                 fontSize: 18,
                  //                 decoration: TextDecoration.lineThrough,
                  //               ),
                  //             ),
                  //             const TextSpan(text: ' '),
                  //             TextSpan(
                  //               text: '₹${service.finalPrice?.toStringAsFixed(2)}',
                  //             ),
                  //           ] else ...[
                  //             TextSpan(
                  //               text: '₹${service.startingPrice ?? 0}',
                  //             ),
                  //           ],
                  //           // Duration part
                  //           TextSpan(
                  //             text: service.unitType != null &&
                  //                     service.unitQuantity != null
                  //                 ? " / ${service.unitQuantity} ${service.unitType?.toLowerCase()}"
                  //                 : "",
                  //           ),
                  //         ],
                  //       ),
                  //     )
                  //   ],
                  // ),
                  // Flexible(
                  //   child: Text(
                  //     "₹${service.finalPrice.toString() ?? ''}",
                  //     style: appTextTheme.bodyMedium?.copyWith(
                  //       fontSize: 18,
                  //       color: AppColors.primary,
                  //     ),
                  //   ),
                  // ),
                  Row(
                    children: [
                      InkWell(
                        onTap: () async {
                          setState(() {
                            _loadingStates[service.id!] = true;
                          });

                          if (service.pricingType == "QUESTION_BASED" ||
                              (service.type == "PACKAGE" &&
                                  service.packageSubtype ==
                                      "LINKED_TO_SERVICE")) {
                            ref.read(bookingProvider.notifier).reset();

                            try {
                              int serviceIdToUse = service.id!;
                              String serviceNameToUse = service.name ?? '-';
                              // If it's a package, fetch the actual service ID from the package
                              if (service.type == "PACKAGE" &&
                                  service.packageSubtype ==
                                      "LINKED_TO_SERVICE") {
                                serviceIdToUse = await ref.read(
                                    fetchServiceIdForPackageProvider(
                                            service.id!)
                                        .future);
                              }

                              setState(() {
                                _loadingStates[service.id!] = false;
                              });

                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (context) => CommonBottomSheet(
                                  child: DynamicQuestionnaireWidget(
                                    service: service,
                                    categoryId: widget.categoryId,
                                    serviceName: serviceNameToUse,
                                    serviceId: serviceIdToUse,
                                  ),
                                ),
                              );
                            } catch (e) {
                              setState(() {
                                _loadingStates[service.id!] = false;
                              });
                              // Handle error - show a snackbar
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text(
                                        'Error loading package details: $e')),
                              );
                            }
                          } else {
                            await AddTaskModelSheet.showConditionally(
                              context: context,
                              ref: ref,
                              service: service,
                              categoryId: widget.categoryId,
                            );
                            setState(() {
                              _loadingStates[service.id!] = false;
                            });
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(8)),
                          child: Text(
                            service.type == "PACKAGE"
                                ? "Book Package"
                                : "Add task",
                            style: appTextTheme.labelMedium?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      )
                    ],
                  )
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildDirectPrice(ServiceModel service) {
    return RichText(
      text: TextSpan(
        style: appTextTheme.headlineSmall,
        children: [
          if (service.discountValue != null && service.discountValue != 0) ...[
            TextSpan(
              text: '₹${service.price ?? 0}',
              style: appTextTheme.headlineSmall?.copyWith(
                color: const Color(0xffCACACA),
                decoration: TextDecoration.lineThrough,
              ),
            ),
            const TextSpan(text: ' '),
          ],
          TextSpan(
            text: '₹${service.finalPrice?.toStringAsFixed(2)}',
          ),
          // Duration part
          TextSpan(
            text: service.unitType != null && service.unitQuantity != null
                ? " / ${service.unitQuantity} ${service.unitQuantity == 1 ? service.unitType!.toLowerCase().replaceAll(RegExp(r's$'), '') : service.unitType!.toLowerCase()}"
                : "",
          )
        ],
      ),
    );
  }

  Widget buildStartingPrice(ServiceModel service) {
    return RichText(
      text: TextSpan(
        style: appTextTheme.headlineSmall,
        children: [
          TextSpan(
            text: 'Starting from ₹${service.startingPrice ?? 0}',
          ),
          // Duration part
        ],
      ),
    );
  }

  Widget _buildServicePoint(String? serviceDescription) {
    if (serviceDescription == null || serviceDescription.isEmpty) {
      return const SizedBox.shrink();
    }

    // Split by common delimiters like '-', '•', or newlines
    List<String> points = [];
    if (serviceDescription.contains('-')) {
      points = serviceDescription
          .split('-')
          .where((point) => point.trim().isNotEmpty)
          .toList();
    } else if (serviceDescription.contains('•')) {
      points = serviceDescription
          .split('•')
          .where((point) => point.trim().isNotEmpty)
          .toList();
    } else if (serviceDescription.contains('\n')) {
      points = serviceDescription
          .split('\n')
          .where((point) => point.trim().isNotEmpty)
          .toList();
    } else {
      // If no delimiters found, treat the whole description as a single point
      points = [serviceDescription];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: points.map((point) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 6), // align bullet vertically
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SelectableText(
                point.trim(),
                style: appTextTheme.headlineSmall?.copyWith(
                  fontSize: 14,
                  color: AppColors.secondary,
                ),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  getBoxDecorationByMembership(String membershipName) {
    switch (membershipName) {
      case "GENERAL":
        return BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF61007D),
                Color(0xFFB000E3),
              ],
            ),
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(8));
      case "Club Members":
        return BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0XFFFFBB00),
              Color(0XFFFF9800),
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(8),
        );
      case "Enterprise Solutions":
        return BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF61007D),
                Color(0xFFB000E3),
              ],
            ),
            color: AppColors.greyColor2,
            borderRadius: BorderRadius.circular(8));
    }
  }
}
