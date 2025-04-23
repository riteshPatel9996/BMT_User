import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../models/addons_model.dart';
import '../providers/booking_notifier.dart';

class BillingSection extends ConsumerStatefulWidget {
  const BillingSection({required this.service, super.key});
  final ServiceModel? service;

  @override
  ConsumerState<BillingSection> createState() => _BillingSectionState();
}

class _BillingSectionState extends ConsumerState<BillingSection> {
  bool _isExpanded = false;

  final double _taxesAmount = 0.0;
  final double _bmtClubDiscount = 0.0;
  final double _bmtWalletBalance = 0.0;
  
  double _lastCalculatedSubtotal = 0.0;
  List<AddOnModel> _lastAddons = [];
  
  @override
  void initState() {
    super.initState();
    // Initial calculation will be handled in the first didUpdateWidget
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateSubtotalIfNeeded();
    });
  }
  
  void _updateSubtotalIfNeeded() {
    final currentAddons = ref.read(bookingProvider).addons;
    final currentSubtotal = _calculateServiceAndAddonsPrice();
    
    // Only update if something changed
    if (_lastCalculatedSubtotal != currentSubtotal || 
        _lastAddons.length != currentAddons.length) {
      _lastCalculatedSubtotal = currentSubtotal;
      _lastAddons = List.from(currentAddons);
      ref.read(bookingProvider.notifier).updateSubTotal(currentSubtotal);
    }
  }

  Widget _savingsBannerWidget() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Billing',
          style: appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xff61007D),
                  Color(0xffB000E3),
                ]),
            borderRadius: BorderRadius.circular(5),
          ),
          child: FittedBox(child: SvgPicture.asset(SvgPaths.youSaved300)),
        )
      ],
    );
  }

  // Calculate the service and addons price
  double _calculateServiceAndAddonsPrice() {
    final bookingData = ref.read(bookingProvider);
    double servicePrice = 0.0;
    if (widget.service != null && widget.service!.finalPrice != null) {
      servicePrice = widget.service!.finalPrice!.toDouble();
    }
    double addonsPrice = 0.0;
    for (final addon in bookingData.addons) {
      if (addon.finalPrice != null) {
        addonsPrice += addon.finalPrice!;
      }
    }
    return servicePrice + addonsPrice;
  }

  // Calculate total of all tasks (service+addons+taxes+discounts)
  double _calculateTotalOfAllTasks() {
    // Get base price (service + addons)
    double basePrice = _calculateServiceAndAddonsPrice();
    
    // Check if subtotal needs updating (outside of build)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateSubtotalIfNeeded();
    });
    
    // Add taxes and subtract discounts to get total
    return basePrice + _taxesAmount - _bmtClubDiscount - _bmtWalletBalance;
  }
  
  double _calculateToPay() {
    return _calculateTotalOfAllTasks();
  }

  Widget _buildExpandedDetails() {
    final serviceAndAddonsPrice = _calculateServiceAndAddonsPrice();

    return Column(
      children: [
        verticalSpaceRegular,
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Service & Addons',
              style: appTextTheme.bodySmall?.copyWith(
                color: Colors.black,
              ),
            ),
            Text(
              '₹ ${serviceAndAddonsPrice.toStringAsFixed(0)}',
              style: appTextTheme.bodySmall?.copyWith(
                color: Colors.black,
              ),
            ),
          ],
        ),
        verticalSpaceSmall,
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Taxes',
              style: appTextTheme.bodySmall?.copyWith(
                color: Colors.black,
              ),
            ),
            Text(
              '₹ ${_taxesAmount.toStringAsFixed(0)}',
              style: appTextTheme.bodySmall?.copyWith(
                color: Colors.black,
              ),
            ),
          ],
        ),
        verticalSpaceSmall,
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('BMT Club discount',
                style: appTextTheme.titleSmall),
            Text('- ₹ ${_bmtClubDiscount.toStringAsFixed(0)}',
                style: appTextTheme.titleSmall),
          ],
        ),
        verticalSpaceSmall,
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('BMT Wallet Balance',
                style: appTextTheme.titleSmall),
            Text('- ₹ ${_bmtWalletBalance.toStringAsFixed(0)}',
                style: appTextTheme.titleSmall),
          ],
        ),
        verticalSpaceSmall,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalPrice = _calculateToPay();

    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: const Color(0xffF2F2F2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _savingsBannerWidget(),
                    verticalSpaceRegular,
                    const Divider(
                      color: AppColors.secondary,
                    ),
                    verticalSpaceRegular,
                    InkWell(
                      onTap: () {
                        setState(() {
                          _isExpanded = !_isExpanded;
                        });
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "To Pay",
                            style: appTextTheme.titleSmall
                                ?.copyWith(color: Colors.black),
                          ),
                          Row(
                            children: [
                              Text(
                                '₹ ${totalPrice.toStringAsFixed(0)}',
                                style: appTextTheme.bodySmall
                                    ?.copyWith(color: Colors.black),
                              ),
                              Icon(
                                _isExpanded
                                    ? Icons.keyboard_arrow_up
                                    : Icons.keyboard_arrow_down,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    if (_isExpanded) _buildExpandedDetails(),
                  ],
                ),
              ),
            ],
          ),
        ),
        verticalSpaceMedium,
      ],
    );
  }
}