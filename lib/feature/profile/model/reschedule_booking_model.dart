
import 'package:bookmytask/feature/task/models/booking_model.dart';

class BookingRescheduleResponse {
  bool? success;
  String? message;
  DateTime? rescheduledAt;
  int? bookingId;
  BookingModel? updatedBooking;

  BookingRescheduleResponse({
    this.success,
    this.message,
    this.rescheduledAt,
    this.bookingId,
    this.updatedBooking,
  });

  factory BookingRescheduleResponse.fromJson(Map<String, dynamic> json) {
    return BookingRescheduleResponse(
      success: json['success'],
      message: json['message'],
      rescheduledAt: json['rescheduled_at'] != null
          ? DateTime.tryParse(json['rescheduled_at'])?.toLocal()
          : null,
      bookingId: json['booking_id'],
      updatedBooking: json['updated_booking'] != null
          ? BookingModel.fromJson(json['updated_booking'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'rescheduled_at': rescheduledAt?.toUtc().toIso8601String(),
      'booking_id': bookingId,
      'updated_booking': updatedBooking?.toJson(),
    };
  }
}