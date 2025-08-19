import 'dart:convert';

class PlanMetadataModel {
  final int? id;
  final String? planId;
  final double? offerPrice;      // numeric in DB
  final int? durationMonths;
  final String? promotionalTitle;
  final String? promotionalDescription;
  final String? buttonText;
  final String? annualSavingsText;
  final bool? isActive;
  final DateTime? createdAt;     // timestamp in DB
  final DateTime? updatedAt;     // timestamp in DB
  final double? nonOfferPrice;   // numeric in DB

  PlanMetadataModel({
    this.id,
    this.planId,
    this.offerPrice,
    this.durationMonths,
    this.promotionalTitle,
    this.promotionalDescription,
    this.buttonText,
    this.annualSavingsText,
    this.isActive,
    this.createdAt,
    this.updatedAt,
    this.nonOfferPrice,
  });

  PlanMetadataModel copyWith({
    int? id,
    String? planId,
    double? offerPrice,
    int? durationMonths,
    String? promotionalTitle,
    String? promotionalDescription,
    String? buttonText,
    String? annualSavingsText,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    double? nonOfferPrice,
  }) =>
      PlanMetadataModel(
        id: id ?? this.id,
        planId: planId ?? this.planId,
        offerPrice: offerPrice ?? this.offerPrice,
        durationMonths: durationMonths ?? this.durationMonths,
        promotionalTitle: promotionalTitle ?? this.promotionalTitle,
        promotionalDescription: promotionalDescription ?? this.promotionalDescription,
        buttonText: buttonText ?? this.buttonText,
        annualSavingsText: annualSavingsText ?? this.annualSavingsText,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        nonOfferPrice: nonOfferPrice ?? this.nonOfferPrice,
      );

  factory PlanMetadataModel.fromRawJson(String str) => PlanMetadataModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PlanMetadataModel.fromJson(Map<String, dynamic> json) => PlanMetadataModel(
    id: json["id"],
    planId: json["plan_id"],
    offerPrice: json["offer_price"]?.toDouble(),
    durationMonths: json["duration_months"],
    promotionalTitle: json["promotional_title"],
    promotionalDescription: json["promotional_description"],
    buttonText: json["button_text"],
    annualSavingsText: json["annual_savings_text"],
    isActive: json["is_active"],
    createdAt: json["created_at"] != null ? DateTime.parse(json["created_at"]) : null,
    updatedAt: json["updated_at"] != null ? DateTime.parse(json["updated_at"]) : null,
    nonOfferPrice: json["non_offer_price"]?.toDouble(),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "plan_id": planId,
    "offer_price": offerPrice,
    "duration_months": durationMonths,
    "promotional_title": promotionalTitle,
    "promotional_description": promotionalDescription,
    "button_text": buttonText,
    "annual_savings_text": annualSavingsText,
    "is_active": isActive,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
    "non_offer_price": nonOfferPrice,
  };
}

// Helper function to parse a list of subscription offers
List<PlanMetadataModel> subscriptionOffersFromJson(String str) =>
    List<PlanMetadataModel>.from(json.decode(str).map((x) => PlanMetadataModel.fromJson(x)));

String subscriptionOffersToJson(List<PlanMetadataModel> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));