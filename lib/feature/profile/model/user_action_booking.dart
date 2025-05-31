class UserBookingAction {
  final int id;
  final String userId;
  final String actionType;
  final String status;
  final DateTime createdAt;
  final String action;
  final int bookingId;

  UserBookingAction({
    required this.id,
    required this.userId,
    required this.actionType,
    required this.status,
    required this.createdAt,
    required this.action,
    required this.bookingId,
  });

  factory UserBookingAction.fromJson(Map<String, dynamic> json) {
    return UserBookingAction(
      id: json['id'],
      userId: json['user_id'],
      actionType: json['action_type'],
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
      action: json['action'],
      bookingId: json['booking_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'action_type': actionType,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'action': action,
      'booking_id': bookingId,
    };
  }
}
