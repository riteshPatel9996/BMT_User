import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/feature/profile/provider/get_user_package_bookings_provider.dart';
import 'package:bookmytask/feature/profile/widgets/plan_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shimmer/plan_card_shimmer.dart';

class PlansList extends ConsumerWidget {
  const PlansList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userPackageBookings = ref.watch(getUserPackageBookingsApiProvider);


    Future<void> onRefresh() async {
      ref.invalidate(getUserPackageBookingsApiProvider);
      await ref.read(getUserPackageBookingsApiProvider.future);
    }


    return userPackageBookings.when(
      data: (data) {
        if (data.isEmpty) {
          return const Center(child: Text('No plans found'));
        }

        return RefreshIndicator(
          onRefresh: onRefresh,
          color: AppColors.primary,
          backgroundColor: Colors.white,
          strokeWidth: 3.0,
          displacement: 40.0,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: EdgeInsets.zero,
            itemCount: data.length,
            itemBuilder: (context, index) {
              final booking = data[index];

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: PlanBookingCard(
                  planBooking: booking,
                )
              );
            },
          ),
        );
      },
      error: (er, st) => Center(child: Text(er.toString())),
      loading: () => const Center(child: PlanCardShimmer()),
    );
  }
}