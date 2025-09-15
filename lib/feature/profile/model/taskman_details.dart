import 'dart:convert';

import 'package:bookmytask/feature/profile/model/rating_model.dart';

class Taskman {
  final int? id;
  final String? name;
  final String? email;
  final RatingModel? rating;
  final String? authId;
  final String? createdAt;
  final double? ratingAvg;
  final String? updatedAt;
  final String? description;
  final String? phoneNumber;
  final int? ratingCount;
  final List<String>? appreciatedFor;
  final List<String>? professionalSkillset;
  final int? numberHoursCompleted;

  Taskman({
    this.id,
    this.name,
    this.email,
    this.rating,
    this.authId,
    this.createdAt,
    this.ratingAvg,
    this.updatedAt,
    this.description,
    this.phoneNumber,
    this.ratingCount,
    this.appreciatedFor,
    this.professionalSkillset,
    this.numberHoursCompleted,
  });

  Taskman copyWith({
    int? id,
    String? name,
    String? email,
    RatingModel? rating,
    String? authId,
    String? createdAt,
    double? ratingAvg,
    String? updatedAt,
    String? description,
    String? phoneNumber,
    int? ratingCount,
    List<String>? appreciatedFor,
    List<String>? professionalSkillset,
    int? numberHoursCompleted,
  }) =>
      Taskman(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        rating: rating ?? this.rating,
        authId: authId ?? this.authId,
        createdAt: createdAt ?? this.createdAt,
        ratingAvg: ratingAvg ?? this.ratingAvg,
        updatedAt: updatedAt ?? this.updatedAt,
        description: description ?? this.description,
        phoneNumber: phoneNumber ?? this.phoneNumber,
        ratingCount: ratingCount ?? this.ratingCount,
        appreciatedFor: appreciatedFor ?? this.appreciatedFor,
        professionalSkillset: professionalSkillset ?? this.professionalSkillset,
        numberHoursCompleted: numberHoursCompleted ?? this.numberHoursCompleted,
      );

  factory Taskman.fromRawJson(String str) => Taskman.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Taskman.fromJson(Map<String, dynamic> json) => Taskman(
    id: (json["id"] as num?)?.toInt(),
    name: json["name"],
    email: json["email"],
    rating: json["rating"] != null ? RatingModel.fromJson(json["rating"]) : null,
    authId: json["auth_id"],
    createdAt: json["created_at"],
    ratingAvg: (json["rating_avg"] as num?)?.toDouble(),
    updatedAt: json["updated_at"],
    description: json["description"],
    phoneNumber: json["phone_number"],
    ratingCount: (json["rating_count"] as num?)?.toInt(),
    appreciatedFor: json["appreciated_for"] == null ? [] : List<String>.from(json["appreciated_for"]!.map((x) => x)),
    professionalSkillset: json["professional_skillset"] == null ? [] : List<String>.from(json["professional_skillset"]!.map((x) => x)),
    numberHoursCompleted: (json["number_hours_completed"] as num?)?.toInt(),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "email": email,
    "rating": rating?.toJson(),
    "auth_id": authId,
    "created_at": createdAt,
    "rating_avg": ratingAvg,
    "updated_at": updatedAt,
    "description": description,
    "phone_number": phoneNumber,
    "rating_count": ratingCount,
    "appreciated_for": appreciatedFor == null ? [] : List<dynamic>.from(appreciatedFor!.map((x) => x)),
    "professional_skillset": professionalSkillset == null ? [] : List<dynamic>.from(professionalSkillset!.map((x) => x)),
    "number_hours_completed": numberHoursCompleted,
  };
}
