// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class AddressModel {
  final String id;
  final String buildingNo;
  final String houseNo;
  final String addressType;
  final String nearestLandmark;
  final String fullAddress;
  final String latitude;
  final String longitude;
  final String city;
  final String state;
  final String country;
  final String pincode;
  final String createdBy;
  final bool isDeleted;
  AddressModel({
    required this.id,
    required this.buildingNo,
    required this.houseNo,
    required this.addressType,
    required this.nearestLandmark,
    required this.fullAddress,
    required this.latitude,
    required this.longitude,
    required this.city,
    required this.state,
    required this.country,
    required this.pincode,
    required this.createdBy,
    required this.isDeleted,
  });

  AddressModel copyWith({
    String? id,
    String? buildingNo,
    String? houseNo,
    String? addressType,
    String? nearestLandmark,
    String? fullAddress,
    String? latitude,
    String? longitude,
    String? city,
    String? state,
    String? country,
    String? pincode,
    String? createdBy,
    bool? isDeleted,
  }) {
    return AddressModel(
      id: id ?? this.id,
      buildingNo: buildingNo ?? this.buildingNo,
      houseNo: houseNo ?? this.houseNo,
      addressType: addressType ?? this.addressType,
      nearestLandmark: nearestLandmark ?? this.nearestLandmark,
      fullAddress: fullAddress ?? this.fullAddress,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      pincode: pincode ?? this.pincode,
      createdBy: createdBy ?? this.createdBy,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'buildingNo': buildingNo,
      'houseNo': houseNo,
      'addressType': addressType,
      'nearestLandmark': nearestLandmark,
      'fullAddress': fullAddress,
      'latitude': latitude,
      'longitude': longitude,
      'city': city,
      'state': state,
      'country': country,
      'pincode': pincode,
      'createdBy': createdBy,
      'isDeleted': isDeleted,
    };
  }

  factory AddressModel.fromMap(Map<String, dynamic> map) {
    return AddressModel(
      id: map['id'] as String,
      buildingNo: map['buildingNo'] as String,
      houseNo: map['houseNo'] as String,
      addressType: map['addressType'] as String,
      nearestLandmark: map['nearestLandmark'] as String,
      fullAddress: map['fullAddress'] as String,
      latitude: map['latitude'] as String,
      longitude: map['longitude'] as String,
      city: map['city'] as String,
      state: map['state'] as String,
      country: map['country'] as String,
      pincode: map['pincode'] as String,
      createdBy: map['createdBy'] as String,
      isDeleted: map['isDeleted'] as bool,
    );
  }

  String toJson() => json.encode(toMap());

  factory AddressModel.fromJson(String source) =>
      AddressModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'AddressModel(id: $id, buildingNo: $buildingNo, houseNo: $houseNo, addressType: $addressType, nearestLandmark: $nearestLandmark, fullAddress: $fullAddress, latitude: $latitude, longitude: $longitude, city: $city, state: $state, country: $country, pincode: $pincode, createdBy: $createdBy, isDeleted: $isDeleted)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is AddressModel &&
        other.id == id &&
        other.buildingNo == buildingNo &&
        other.houseNo == houseNo &&
        other.addressType == addressType &&
        other.nearestLandmark == nearestLandmark &&
        other.fullAddress == fullAddress &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.city == city &&
        other.state == state &&
        other.country == country &&
        other.pincode == pincode &&
        other.createdBy == createdBy &&
        other.isDeleted == isDeleted;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        buildingNo.hashCode ^
        houseNo.hashCode ^
        addressType.hashCode ^
        nearestLandmark.hashCode ^
        fullAddress.hashCode ^
        latitude.hashCode ^
        longitude.hashCode ^
        city.hashCode ^
        state.hashCode ^
        country.hashCode ^
        pincode.hashCode ^
        createdBy.hashCode ^
        isDeleted.hashCode;
  }
}
