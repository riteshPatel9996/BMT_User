import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/feature/task/screens/web/web_booking_confirmation_screen.dart';
import 'package:bookmytask/feature/task/screens/Booking_confirmed_screen.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';

@RoutePage()
class BookingConfirmationScreenWeb extends StatelessWidget {
  const BookingConfirmationScreenWeb({
    this.bookingId,
    this.isPackage = false,
    super.key,
  });

  final int? bookingId;
  final bool isPackage;

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveBreakpoints.of(context).largerThan(TABLET);

    return WebBookingConfirmationScreen(
      bookingId: bookingId,
      isPackage: isPackage,
    );
  }
}
