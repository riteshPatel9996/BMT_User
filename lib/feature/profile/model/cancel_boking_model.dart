
class ServiceBreakdown {
  final String serviceName;
  final num originalAmount;
  final num cancellationCharge;
  final String chargeDescription;

  ServiceBreakdown({
    required this.serviceName,
    required this.originalAmount,
    required this.cancellationCharge,
    required this.chargeDescription,
  });

  factory ServiceBreakdown.fromJson(Map<String, dynamic> json) {
    return ServiceBreakdown(
      serviceName: json['service_name'] ?? '',
      originalAmount: json['original_amount'] ?? 0,
      cancellationCharge: json['cancellation_charge'] ?? 0,
      chargeDescription: json['charge_description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'service_name': serviceName,
      'original_amount': originalAmount,
      'cancellation_charge': cancellationCharge,
      'charge_description': chargeDescription,
    };
  }
}

class CancellationDetails {
  final double hoursBeforeBooking;
  final num totalCancellationCharge;
  final num refundAmount;
  final List<ServiceBreakdown> serviceBreakdown;

  CancellationDetails({
    required this.hoursBeforeBooking,
    required this.totalCancellationCharge,
    required this.refundAmount,
    required this.serviceBreakdown,
  });

  factory CancellationDetails.fromJson(Map<String, dynamic> json) {
    return CancellationDetails(
      hoursBeforeBooking: (json['hours_before_booking'] ?? 0).toDouble(),
      totalCancellationCharge: json['total_cancellation_charge'] ?? 0,
      refundAmount: json['refund_amount'] ?? 0,
      serviceBreakdown: (json['service_breakdown'] as List<dynamic>?)
              ?.map((item) => ServiceBreakdown.fromJson(item))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'hours_before_booking': hoursBeforeBooking,
      'total_cancellation_charge': totalCancellationCharge,
      'refund_amount': refundAmount,
      'service_breakdown': serviceBreakdown.map((item) => item.toJson()).toList(),
    };
  }
}

class RefundDetails {
  final String method;
  final num walletRefund;
  final num razorpayRefund;
  final String razorpayRefundId;

  RefundDetails({
    required this.method,
    required this.walletRefund,
    required this.razorpayRefund,
    required this.razorpayRefundId,
  });

  factory RefundDetails.fromJson(Map<String, dynamic> json) {
    return RefundDetails(
      method: json['method'] ?? '',
      walletRefund: json['wallet_refund'] ?? 0,
      razorpayRefund: json['razorpay_refund'] ?? 0,
      razorpayRefundId: json['razorpay_refund_id'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'method': method,
      'wallet_refund': walletRefund,
      'razorpay_refund': razorpayRefund,
      'razorpay_refund_id': razorpayRefundId,
    };
  }
}

class BookingCancellationResponse {
  bool? success;
  String? message;
  int? cancellationId;
  int? bookingId;
  CancellationDetails? cancellationDetails;
  RefundDetails? refundDetails;

  BookingCancellationResponse({
    this.success,
    this.message,
    this.cancellationId,
    this.bookingId,
    this.cancellationDetails,
    this.refundDetails,
  });

  factory BookingCancellationResponse.fromJson(Map<String, dynamic> json) {
    return BookingCancellationResponse(
      success: json['success'],
      message: json['message'],
      cancellationId: json['cancellation_id'],
      bookingId: json['booking_id'],
      cancellationDetails: json['cancellation_details'] != null
          ? CancellationDetails.fromJson(json['cancellation_details'])
          : null,
      refundDetails: json['refund_details'] != null
          ? RefundDetails.fromJson(json['refund_details'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'cancellation_id': cancellationId,
      'booking_id': bookingId,
      'cancellation_details': cancellationDetails?.toJson(),
      'refund_details': refundDetails?.toJson(),
    };
  }
}