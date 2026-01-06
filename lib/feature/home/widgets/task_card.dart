import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/provider/guest_login_provider.dart';
import '../../../core/utility/common_bar_model_sheet.dart';
import '../../../core/widgets/common_model_sheet.dart';
import '../../cart/widgets/service_detail_sheet_body_mobile.dart';

class TaskCard extends ConsumerWidget {
  final bool isMobile;
  final bool isDiscounted;
  final double width;
  final Color color;
  final bool? addIcon;
  final ServiceModel? service;
  const TaskCard(
      {super.key,
      required this.isMobile,
      required this.isDiscounted,
      this.color = const Color(0xffF2F2F2),
      this.width = 226,
      this.addIcon = false,
      this.service});

  String _getUnitTypeSingular(String? unitType) {
    if (unitType == null || unitType.isEmpty) return '';

    final lowerCase = unitType.toLowerCase();
    if (lowerCase.endsWith('s')) {
      return lowerCase.substring(0, lowerCase.length - 1);
    }
    return lowerCase;
  }

  String showPrice(ServiceModel? service) {
    if (service?.startingPrice != null && service!.startingPrice! > 0) {
      return 'Starting at ₹${service.startingPrice}';
    }

    if (service?.finalPrice != null) {
      final unitType = _getUnitTypeSingular(service?.unitType);
      if (unitType.isNotEmpty) {
        final preposition = unitType == 'hour' ? 'an' : 'per';
        return 'Starting at ₹${service?.finalPrice ?? 0} $preposition $unitType';
      }
      return 'Starting at ₹${service?.finalPrice ?? 0}';
    }

    // Fallback
    return '';
  }

  String _truncateText(String text, int maxLength) {
    if (text.length <= maxLength) {
      return text;
    }
    return '${text.substring(0, maxLength)}...';
  }

  void _navigateToTaskCategory(BuildContext context, WidgetRef ref) {
    if (service?.id == null) {
      debugPrint('TaskCard: Service ID is null, cannot navigate');
      return;
    }
    if (!AuthGuard.requireAuth(context, ref)) return;

    if (kIsWeb) {
      final screenWidth = MediaQuery.of(context).size.width;
      final screenHeight = MediaQuery.of(context).size.height;
      showDialog(
          context: context,
        builder: (context) => CommonWebModalSheet(
          child: SizedBox(
            width: screenWidth * 0.45,
            height: screenHeight * 0.6,
            child: ServiceDetailSheetBodyMobile(serviceId: service?.id),
          ),
        ),
        );
    } else {
      CommonBarModelSheet.show(
          context: context,
          child: ServiceDetailSheetBodyMobile(serviceId: service?.id));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => _navigateToTaskCategory(context, ref),
      child: Container(
        width: isMobile ? 150 : width,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.all(
                    Radius.circular(8),
                  ),
                  child: Container(
                    height: isMobile ? 144 : 159,
                    // height: width * 0.75,
                    width: double.infinity,
                    color: Colors.grey.shade200,
                    child: service?.imageUrl != null
                        ? CachedNetworkImage(
                            imageUrl: service?.imageUrl ?? '',
                            fit: BoxFit.cover,
                          )
                        : Image.asset(
                            AppPaths.carPersonIcon,
                            fit: BoxFit.cover,
                          ),
                  ),
                ),
                if (isDiscounted &&
                    service?.discountValue != null &&
                    service!.discountValue! > 0)
                  Positioned(
                    top: 0,
                    left: 0,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 8 : 18, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFF61007D),
                            Color(0xFFB000E3),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                          service?.discountType == "FLAT"
                              ? 'Flat ${service?.discountValue ?? 0} off'
                              : '${service?.discountValue ?? 0}% Savings',
                          style: appTextTheme.titleSmall?.copyWith(
                              fontSize: isMobile ? 14 : 16,
                              color: Colors.white)),
                    ),
                  ),
                if (addIcon == true)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Icon(
                          Icons.add_circle_outline_rounded,
                          size: 16,
                          color: AppColors.primary,
                        )),
                  ),
              ],
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                vertical: addIcon == true ? 6 : 8,
                horizontal: 10,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      _truncateText(service?.name ?? '', 35),
                      style: appTextTheme.labelMedium?.copyWith(
                          fontWeight: isMobile
                              ? FontWeight.w400
                              : addIcon == true
                                  ? FontWeight.w500
                                  : FontWeight.w400,
                          fontSize: isMobile
                              ? 14
                              : addIcon == true
                                  ? 16
                                  : 18,
                          color: AppColors.primary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  verticalSpaceTiny,
                  Flexible(
                    child: Text(
                      showPrice(service),
                      style: appTextTheme.titleSmall?.copyWith(
                          fontWeight: isMobile
                              ? FontWeight.w400
                              : addIcon == true
                                  ? FontWeight.w400
                                  : FontWeight.w500,
                          fontSize: isMobile
                              ? 12
                              : addIcon == true
                                  ? 12
                                  : 16,
                          color: const Color(0xff6A6A6A)),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (addIcon != true) const SizedBox(height: 5),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
