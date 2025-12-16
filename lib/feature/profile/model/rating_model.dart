
class ProvideFeedbackResponse {
  final bool success;
  final String mode;
  final RatingModel feedback;

  ProvideFeedbackResponse({
    required this.success,
    required this.mode,
    required this.feedback,
  });

  factory ProvideFeedbackResponse.fromJson(Map<String, dynamic> json) {
    return ProvideFeedbackResponse(
      success: json['success'] as bool? ?? false,
      mode: json['mode'] as String? ?? 'created',
      feedback: RatingModel.fromJson(json['feedback'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'mode': mode,
      'feedback': feedback.toJson(),
    };
  }
}

class RatingModel {
  final int? id;
  final int? rating;
  final String? userId;
  final int? bookingId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? taskmanId;
  final String? description;
  final List<String>? quickOptions;
  final int? packageBookingId;
  final String? userName;
  final bool? softDelete;

  RatingModel({
    this.id,
    this.rating,
    this.userId,
    this.bookingId,
    this.createdAt,
    this.updatedAt,
    this.taskmanId,
    this.description,
    this.quickOptions,
    this.packageBookingId,
    this.userName,
    this.softDelete,
  });

  factory RatingModel.fromJson(Map<String, dynamic> json) {
    return RatingModel(
      id: json['id'] as int?,
      rating: json['rating'] as int?,
      userId: json['user_id'] as String?,
      bookingId: json['booking_id'] as int?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])?.toLocal()
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])?.toLocal()
          : null,
      taskmanId: json['taskman_id'] as int?,
      description: json['description'] as String?,
      quickOptions: json['quick_options'] != null
          ? List<String>.from(json['quick_options'])
          : null,
      packageBookingId: json['package_booking_id'] as int?,
      userName: json['user_name'] as String?,
      softDelete: json['soft_delete'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};

    if (id != null) json['id'] = id;
    if (rating != null) json['rating'] = rating;
    if (userId != null) json['user_id'] = userId;
    if (bookingId != null) json['booking_id'] = bookingId;
    if (createdAt != null) json['created_at'] = createdAt!.toUtc().toIso8601String();
    if (updatedAt != null) json['updated_at'] = updatedAt!.toUtc().toIso8601String();
    if (taskmanId != null) json['taskman_id'] = taskmanId;
    if (description != null) json['description'] = description;
    if (quickOptions != null) json['quick_options'] = quickOptions;
    if (packageBookingId != null) json['package_booking_id'] = packageBookingId;
    if (userName != null) json['user_name'] = userName;
    if (softDelete != null) json['soft_delete'] = softDelete;

    return json;
  }

  /// Convert to API request format for /provide_feedback endpoint
  Map<String, dynamic> toApiRequestJson() {
    if (taskmanId != null) {
      return _toTaskmanFeedbackRequest();
    } else {
      return _toBookingFeedbackRequest();
    }
  }

  /// Booking feedback request format
  Map<String, dynamic> _toBookingFeedbackRequest() {
    final Map<String, dynamic> json = {
      'type': 'booking',
      'rating': rating,
    };
    if (bookingId != null) {
      json['booking_id'] = bookingId;
    }
    if (packageBookingId != null) {
      json['package_booking_id'] = packageBookingId;
    }
    if (quickOptions != null && quickOptions!.isNotEmpty) {
      json['quick_options'] = quickOptions;
    }
    if (description != null && description!.isNotEmpty) {
      json['description'] = description;
    }

    return json;
  }

  /// Taskman feedback request format
  Map<String, dynamic> _toTaskmanFeedbackRequest() {
    final Map<String, dynamic> json = {
      'type': 'taskman',
      'taskman_id': taskmanId,
      'rating': rating,
    };
    if (quickOptions != null && quickOptions!.isNotEmpty) {
      json['quick_options'] = quickOptions;
    }
    if (description != null && description!.isNotEmpty) {
      json['description'] = description;
    }
    if (bookingId != null) {
      json['booking_id'] = bookingId;
    }
    if (userName != null && userName!.isNotEmpty) {
      json['user_name'] = userName;
    }

    return json;
  }

  RatingModel copyWith({
    int? id,
    int? rating,
    String? userId,
    int? bookingId,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? taskmanId,
    String? description,
    List<String>? quickOptions,
    int? packageBookingId,
    String? userName,
    bool? softDelete,
  }) {
    return RatingModel(
      id: id ?? this.id,
      rating: rating ?? this.rating,
      userId: userId ?? this.userId,
      bookingId: bookingId ?? this.bookingId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      taskmanId: taskmanId ?? this.taskmanId,
      description: description ?? this.description,
      quickOptions: quickOptions ?? this.quickOptions,
      packageBookingId: packageBookingId ?? this.packageBookingId,
      userName: userName ?? this.userName,
      softDelete: softDelete ?? this.softDelete,
    );
  }
}


// class RatingModel {
//   final int? id;
//   final int? rating;
//   final String? userId;
//   final int? bookingId;
//   final DateTime? createdAt;
//   final int? taskmanId;
//   final String? description;
//   final List<String>? quickOptions;
//   final int? packageBookingId;
//
//   RatingModel({
//     this.id,
//     this.rating,
//     this.userId,
//     this.bookingId,
//     this.createdAt,
//     this.taskmanId,
//     this.description,
//     this.quickOptions,
//     this.packageBookingId,
//   });
//
//   factory RatingModel.fromJson(Map<String, dynamic> json) {
//     final rating = RatingModel(
//       id: json['id'] as int?,
//       rating: json['rating'] as int?,
//       userId: json['user_id'] as String?,
//       bookingId: json['booking_id'] as int?,
//       createdAt: json['created_at'] != null
//           ? DateTime.tryParse(json['created_at'])?.toLocal()
//           : null,
//       taskmanId: json['taskman_id'] as int?,
//       description: json['description'] as String?,
//       quickOptions: json['quick_options'] != null
//           ? List<String>.from(json['quick_options'])
//           : null,
//       packageBookingId: json['package_booking_id'] as int?,
//     );
//     return rating;
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> json = {
//       'rating': rating,
//       'user_id': userId,
//       'booking_id': bookingId,
//       'description': description,
//       'quick_options': quickOptions,
//       'package_booking_id': packageBookingId,
//     };
//
//     if (taskmanId != null) {
//       json['taskman_id'] = taskmanId;
//     }
//
//     return json;
//   }
// }
//
// enum RatingStatus {
//   ratingNotGiven,
//   ratingGiven,
// }
