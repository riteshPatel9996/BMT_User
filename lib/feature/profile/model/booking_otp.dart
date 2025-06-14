class BookingOtp {
  final int id;
  final int bookingId;
  final int? batchId;
  final String otp;
  final String action;
  final DateTime createdAt;
  final String status;

  BookingOtp({
    required this.id,
    required this.bookingId,
    this.batchId,
    required this.otp,
    required this.action,
    required this.createdAt,
    required this.status,
  });

  factory BookingOtp.fromJson(Map<String, dynamic> json) {
    return BookingOtp(
      id: json['id'],
      bookingId: json['booking_id'],
      batchId: json['batch_id'],
      otp: json['otp'],
      action: json['action'],
      createdAt: DateTime.parse(json['created_at']).toLocal(),
      status: json['status'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'booking_id': bookingId,
      'batch_id': batchId,
      'otp': otp,
      'action': action,
      'created_at': createdAt.toUtc().toIso8601String(),
      'status': status,
    };
  }
}
