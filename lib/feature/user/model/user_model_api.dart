import 'dart:convert';

class UserDetailsModel {
  final String? id;
  final String? name;
  final String? email;
  final String? createdAt;
  final String? updatedAt;
  final bool? softDelete;
  final String? username;
  final String? profileUrl;
  final String? phoneNumber;
  final double? totalReferralEarnings;
  final double? totalClubMembershipSavings;
  final double? totalEnterpriseMembershipSavings;
  final Membership? membership;

  UserDetailsModel({
    this.id,
    this.name,
    this.email,
    this.createdAt,
    this.updatedAt,
    this.softDelete,
    this.username,
    this.profileUrl,
    this.phoneNumber,
    this.totalReferralEarnings,
    this.totalClubMembershipSavings,
    this.totalEnterpriseMembershipSavings,
    this.membership,
  });

  UserDetailsModel copyWith({
    String? id,
    String? name,
    String? email,
    String? createdAt,
    String? updatedAt,
    bool? softDelete,
    String? username,
    String? profileUrl,
    String? phoneNumber,
    double? totalReferralEarnings,
    double? totalClubMembershipSavings,
    double? totalEnterpriseMembershipSavings,
    Membership? membership,
  }) =>
      UserDetailsModel(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        softDelete: softDelete ?? this.softDelete,
        username: username ?? this.username,
        profileUrl: profileUrl ?? this.profileUrl,
        phoneNumber: phoneNumber ?? this.phoneNumber,
        totalReferralEarnings: totalReferralEarnings ?? this.totalReferralEarnings,
        totalClubMembershipSavings: totalClubMembershipSavings ?? this.totalClubMembershipSavings,
        totalEnterpriseMembershipSavings: totalEnterpriseMembershipSavings ?? this.totalEnterpriseMembershipSavings,
        membership: membership ?? this.membership,
      );

  factory UserDetailsModel.fromRawJson(String str) => UserDetailsModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory UserDetailsModel.fromJson(Map<String, dynamic> json) => UserDetailsModel(
    id: json["id"],
    name: json["name"],
    email: json["email"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"],
    softDelete: json["soft_delete"],
    username: json["username"],
    profileUrl: json["profile_url"],
    phoneNumber: json["phone_number"],
    totalReferralEarnings: json["total_referral_earnings"]?.toDouble(),
    totalClubMembershipSavings: json["total_club_membership_savings"]?.toDouble(),
    totalEnterpriseMembershipSavings: json["total_enterprise_membership_savings"]?.toDouble(),
    membership: json["membership"] == null
        ? null
        : Membership.fromJson(json["membership"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "email": email,
    "created_at": createdAt,
    "updated_at": updatedAt,
    "soft_delete": softDelete,
    "username": username,
    "profile_url": profileUrl,
    "phone_number": phoneNumber,
    "total_referral_earnings": totalReferralEarnings,
    "total_club_membership_savings": totalClubMembershipSavings,
    "total_enterprise_membership_savings": totalEnterpriseMembershipSavings,
    "membership": membership?.toJson(),
  };
}

class Membership {
  final int? id;
  final String? name;
  final String? activeFrom;
  final String? activeTo;

  Membership({
    this.id,
    this.name,
    this.activeFrom,
    this.activeTo,
  });

  Membership copyWith({
    int? id,
    String? name,
    String? activeFrom,
    String? activeTo,
  }) =>
      Membership(
        id: id ?? this.id,
        name: name ?? this.name,
        activeFrom: activeFrom ?? this.activeFrom,
        activeTo: activeTo ?? this.activeTo,
      );

  factory Membership.fromRawJson(String str) =>
      Membership.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Membership.fromJson(Map<String, dynamic> json) => Membership(
    id: json["id"],
    name: json["name"],
    activeFrom: json["active_from"],
    activeTo: json["active_to"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "active_from": activeFrom,
    "active_to": activeTo,
  };
}