// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class AddressModel {
  int? id;
  String? userId;
  String? addressName;
  String? buildingName;
  String? houseFlatFloorNo;
  String? directionsToLocation;
  String? pincode;
  String? area;
  String? coordinates;
  DateTime? createdAt;
  DateTime? updatedAt;

  AddressModel({
    this.id,
    this.userId,
    this.addressName,
    this.buildingName,
    this.houseFlatFloorNo,
    this.directionsToLocation,
    this.pincode,
    this.area,
    this.coordinates,
    this.createdAt,
    this.updatedAt,
  });

  AddressModel copyWith({
    int? id,
    String? userId,
    String? addressName,
    String? buildingName,
    String? houseFlatFloorNo,
    String? directionsToLocation,
    String? pincode,
    String? area,
    String? coordinates,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AddressModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      addressName: addressName ?? this.addressName,
      buildingName: buildingName ?? this.buildingName,
      houseFlatFloorNo: houseFlatFloorNo ?? this.houseFlatFloorNo,
      directionsToLocation: directionsToLocation ?? this.directionsToLocation,
      pincode: pincode ?? this.pincode,
      area: area ?? this.area,
      coordinates: coordinates ?? this.coordinates,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'user_id': userId,
      'name': addressName,
      'building_name': buildingName,
      'house_flat_floor': houseFlatFloorNo,
      'directions_to_reach': directionsToLocation,
      'pincode': pincode,
      'area': area,
      'coordinates': coordinates,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };

    // Only include ID if it's not null (for updates)
    if (id != null) {
      map['id'] = id;
    }

    return map;
  }

  factory AddressModel.fromMap(Map<String, dynamic> map) {
    return AddressModel(
      id: map['id'] as int?,
      userId: map['user_id'] as String?,
      addressName: map['name'] as String?,
      buildingName: map['building_name'] as String?,
      houseFlatFloorNo: map['house_flat_floor'] as String?,
      directionsToLocation: map['directions_to_reach'] as String?,
      pincode: map['pincode'] as String?,
      area: map['area'] as String?,
      coordinates: map['coordinates'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'])
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.tryParse(map['updated_at'])
          : null,
    );
  }

  String toJson() => json.encode(toMap());

  factory AddressModel.fromJson(String source) =>
      AddressModel.fromMap(json.decode(source));

  @override
  String toString() {
    return 'AddressModel(id: $id, userId: $userId, addressName: $addressName, buildingName: $buildingName, houseFlatFloorNo: $houseFlatFloorNo, directionsToLocation: $directionsToLocation, pincode: $pincode, area: $area, coordinates: $coordinates, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is AddressModel &&
        other.id == id &&
        other.userId == userId &&
        other.addressName == addressName &&
        other.buildingName == buildingName &&
        other.houseFlatFloorNo == houseFlatFloorNo &&
        other.directionsToLocation == directionsToLocation &&
        other.pincode == pincode &&
        other.area == area &&
        other.coordinates == coordinates &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        userId.hashCode ^
        addressName.hashCode ^
        buildingName.hashCode ^
        houseFlatFloorNo.hashCode ^
        directionsToLocation.hashCode ^
        pincode.hashCode ^
        area.hashCode ^
        coordinates.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode;
  }


  String get verbatimAddress => [
        buildingName,
        houseFlatFloorNo,
        directionsToLocation,
        pincode,
        area,
      ].where((e) => e != null && e.isNotEmpty).join(', ');
}
