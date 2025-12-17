import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/profile/provider/user_action_booking_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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

  @override
  Widget build(BuildContext context) {
    final bookingAddons =
        ref.watch(taskManAddedAddonsProvider(widget.bookingId));

    return Scaffold(
      body: SafeArea(
        child: SymmetricPadding(
            vertical: 16,
            horizontal: 16,
            child: bookingAddons.when(
                data: (addons) {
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
                        child: addons.isEmpty
                            ? const Center(
                                child: Text("No additional addons found"),
                              )
                            : ListView.builder(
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
                                            fontSize: kIsWeb ? 18 : 18.sp,
                                          ),
                                        ),
                                        Text(
                                          "Add-on name: ${addon.addon?.name}",
                                          style:
                                              appTextTheme.titleSmall?.copyWith(
                                            fontSize: kIsWeb ? 18 : 18.sp,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                },
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(
                  child: Text("Error loading addons: $error"),
                ),
            ),
          ),
      ),
    );
  }
}