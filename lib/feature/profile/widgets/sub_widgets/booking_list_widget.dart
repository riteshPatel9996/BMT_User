import 'package:bookmytask/feature/profile/shimmer/booking_card_shimmer.dart';
import 'package:bookmytask/feature/profile/widgets/booking_card.dart';
import 'package:bookmytask/feature/task/providers/fetch_booking_confirmed.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';

class BookingsList extends ConsumerStatefulWidget {
  const BookingsList({super.key});

  @override
  ConsumerState<BookingsList> createState() => _BookingsListState();
}

class _BookingsListState extends ConsumerState<BookingsList> {

  Future<void> _onRefresh() async {
    ref.invalidate(fetchAllServiceBookingProfileProvider);
    await ref.read(fetchAllServiceBookingProfileProvider(null).future);
  }

  @override
  Widget build(BuildContext context) {
    final bookings = ref.watch(fetchAllServiceBookingProfileProvider(null));
    return bookings.when(
      data: (data) {
        return RefreshIndicator(
          onRefresh: _onRefresh,
          color: AppColors.primary,
          backgroundColor: Colors.white,
          strokeWidth: 3.0,
          displacement: 40.0,
          child:
          ListView.builder(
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