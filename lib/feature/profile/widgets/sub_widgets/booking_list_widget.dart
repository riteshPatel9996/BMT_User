import 'package:bookmytask/feature/profile/provider/get_user_service_bookings_provider.dart';
import 'package:bookmytask/feature/profile/shimmer/booking_card_shimmer.dart';
import 'package:bookmytask/feature/profile/widgets/booking_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_theme.dart';

class BookingsList extends ConsumerStatefulWidget {
  const BookingsList({super.key});

  @override
  ConsumerState<BookingsList> createState() => _BookingsListState();
}

class _BookingsListState extends ConsumerState<BookingsList> {
  Future<void> _onRefresh() async {
    ref.invalidate(userServiceBookingsProvider);
  }

  @override
  Widget build(BuildContext context) {
    // final bookings = ref.watch(fetchAllServiceBookingProfileProvider(null));
    final bookings = ref.watch(userServiceBookingsProvider);
    return bookings.when(
      data: (data) {
        return data.isEmpty
            ? RefreshIndicator(
                onRefresh: _onRefresh,
                color: AppColors.primary,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 100),
                      child: Center(
                          child: Text(
                        "No bookings found",
                        style: appTextTheme.labelMedium
                            ?.copyWith(color: AppColors.secondary),
                      )),
                    ),
                  ],
                ),
              )
            : RefreshIndicator(
                onRefresh: _onRefresh,
                color: AppColors.primary,
                backgroundColor: Colors.white,
                strokeWidth: 3.0,
                displacement: 40.0,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  scrollDirection: Axis.vertical,
                  itemCount: data.length,
                  itemBuilder: (context, index) {
                    final booking = data[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: BookingCard(
                        booking: booking,
                      ),
                    );
                  },
                ),
              );
      },
      loading: () => const BookingCardShimmer(),
      error: (error, stackTrace) {
        return Center(
          child: Text('Error: ${error.toString()}'),
        );
      },
    );
  }
}