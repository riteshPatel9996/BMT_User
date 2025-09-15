class RatingModel {
  final int? id;
  final int? rating;
  final String? userId;
  final int? bookingId;
  final DateTime? createdAt;
  final int? taskmanId;
  final String? description;
  final List<String>? quickOptions;
  final int? packageBookingId;

  RatingModel({
    this.id,
    this.rating,
    this.userId,
    this.bookingId,
    this.createdAt,
    this.taskmanId,
    this.description,
    this.quickOptions,
    this.packageBookingId,
  });

  factory RatingModel.fromJson(Map<String, dynamic> json) {
    final rating = RatingModel(
      id: json['id'] as int?,
      rating: json['rating'] as int?,
      userId: json['user_id'] as String?,
      bookingId: json['booking_id'] as int?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])?.toLocal()
          : null,
      taskmanId: json['taskman_id'] as int?,
      description: json['description'] as String?,
      quickOptions: json['quick_options'] != null
          ? List<String>.from(json['quick_options'])
          : null,
      packageBookingId: json['package_booking_id'] as int?,
    );
    return rating;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {
      'rating': rating,
      'user_id': userId,
      'booking_id': bookingId,
      'description': description,
      'quick_options': quickOptions,
      'package_booking_id': packageBookingId,
    };

    if (taskmanId != null) {
      json['taskman_id'] = taskmanId;
    }

    return json;
  }
}

enum RatingStatus {
  ratingNotGiven,
  ratingGiven,
}
