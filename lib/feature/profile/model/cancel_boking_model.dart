import 'package:bookmytask/feature/task/models/booking_model.dart';

class BookingCancellationResponse {
  bool? success;
  String? message;
  num? refundAmount;
  int? bookingId;
  BookingModel? updatedBooking;

  BookingCancellationResponse({
    this.success,
    this.message,
    this.refundAmount,
    this.bookingId,
    this.updatedBooking,
  });

  factory BookingCancellationResponse.fromJson(Map<String, dynamic> json) {
    return BookingCancellationResponse(
      success: json['success'],
      message: json['message'],
      refundAmount: json['refund_amount'],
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
      'refund_amount': refundAmount,
      'booking_id': bookingId,
      'updated_booking': updatedBooking?.toJson(),
    };
  }
}