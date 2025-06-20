import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/profile/provider/user_action_booking_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../task/repositories/task_repository.dart';
import '../../../provider/post_booking_addons_pricing.dart';

class PostAddonPaymentPage extends ConsumerStatefulWidget {
  const PostAddonPaymentPage({
    required this.bookingId,
    super.key,
  });

  final int bookingId;

  @override
  ConsumerState<PostAddonPaymentPage> createState() =>
      _PostAddonPaymentPageState();
}

class _PostAddonPaymentPageState extends ConsumerState<PostAddonPaymentPage> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final bookingAddons =
        ref.watch(taskManAddedAddonsProvider(widget.bookingId));
    final pricing = ref.watch(fetchPostBookingPriceProvider(widget.bookingId));
    return Scaffold(
      body: SafeArea(
        child: SymmetricPadding(
            vertical: 16,
            horizontal: 16,
            child: pricing.when(
                data: (pricing) {
                  return Column(
                    children: [
                      // Header
                      Row(
                        children: [
                          InkWell(
                            onTap: () => Navigator.pop(context),
                            child: const Icon(Icons.arrow_back_ios),
                          ),
                          const SizedBox(width: 16),
                          Text(
                            "Additional Add-ons",
                            style: appTextTheme.titleMedium,
                          ),
                        ],
                      ),
                      verticalSpaceMedium,
                      // Addon list
                      Expanded(
                        child: bookingAddons.when(
                          data: (addons) {
                            if (addons.isEmpty) {
                              return const Center(
                                child: Text("No additional addons found"),
                              );
                            }

                            return ListView.builder(
                              itemCount: addons.length,
                              itemBuilder: (context, index) {
                                final addon = addons[index];
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF2F2F2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Add-on id: ${addon.addonId}",
                                        style:
                                            appTextTheme.titleSmall?.copyWith(
                                          fontSize: 18,
                                        ),
                                      ),
                                      Text(
                                        "Add-on name: ${addon.addon?.name}",
                                        style:
                                            appTextTheme.titleSmall?.copyWith(
                                          fontSize: 18,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                          loading: () =>
                              const Center(child: CircularProgressIndicator()),
                          error: (error, stack) => Center(
                            child: Text("Error loading addons: $error"),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading
                              ? null
                              : () async {
                                  setState(() {
                                    _isLoading = true;
                                  });

                                  try {
                                    final result = await ref
                                        .read(taskRepositoryProvider)
                                        .updateBooking(
                                            bookingId: widget.bookingId);

                                    result.fold(
                                      (failure) {
                                        // Handle failure
                                        setState(() {
                                          _isLoading = false;
                                        });
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                              content: Text(
                                                  'Payment failed: ${failure.message}')),
                                        );
                                      },
                                      (success) {
                                        // Handle success - only pop if success is true
                                        setState(() {
                                          _isLoading = false;
                                        });
                                        Navigator.pop(context);
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                              content: Text(
                                                  'Payment completed successfully!')),
                                        );
                                      },
                                    );
                                  } catch (e) {
                                    setState(() {
                                      _isLoading = false;
                                    });
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Error: $e')),
                                    );
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.0,
                                    ),
                                  ),
                                )
                              : Text(
                                  "Pay ₹${pricing.paymentSummary?.totalPendingAmount?.toStringAsFixed(0) ?? '0'}",
                                  style: appTextTheme.titleSmall
                                      ?.copyWith(color: Colors.white),
                                ),
                        ),
                      ),
                    ],
                  );
                },
                error: (er, st) => Text(er.toString()),
                loading: () =>
                    const Center(child: CircularProgressIndicator()))),
      ),
    );
  }
}
