// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class EnterpriseVerificationModel {
  String? id;
  String? businessName;
  String? businessContactNumber;
  String? gstNumber;
  String? msmeNumber;
  BillingShippingAddressModel? billingAddress;
  BillingShippingAddressModel? shippingAddress;
  String? status;
  String? requestId;
  String? actionId;
  String? message;
  DateTime? createdAt;
  DateTime? updatedAt;

  EnterpriseVerificationModel({
    this.id,
    this.businessName,
    this.businessContactNumber,
    this.gstNumber,
    this.msmeNumber,
    this.billingAddress,
    this.shippingAddress,
    this.status,
    this.requestId,
    this.actionId,
    this.message,
    this.createdAt,
    this.updatedAt,
  });

  EnterpriseVerificationStatus get verificationStatus {
    switch (status?.toLowerCase()) {
      case 'pending':
        return EnterpriseVerificationStatus.pending;
      case 'verified':
        return EnterpriseVerificationStatus.verified;
      case 'rejected':
        return EnterpriseVerificationStatus.error;
      default:
        return EnterpriseVerificationStatus.none;
    }
  }

  bool get isLoading => false; // This will be handled by the provider

  EnterpriseVerificationModel copyWith({
    String? id,
    String? businessName,
    String? businessContactNumber,
    String? gstNumber,
    String? msmeNumber,
    BillingShippingAddressModel? billingAddress,
    BillingShippingAddressModel? shippingAddress,
    String? status,
    String? requestId,
    String? actionId,
    String? message,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return EnterpriseVerificationModel(
      id: id ?? this.id,
      businessName: businessName ?? this.businessName,
      businessContactNumber: businessContactNumber ?? this.businessContactNumber,
      gstNumber: gstNumber ?? this.gstNumber,
      msmeNumber: msmeNumber ?? this.msmeNumber,
      billingAddress: billingAddress ?? this.billingAddress,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      status: status ?? this.status,
      requestId: requestId ?? this.requestId,
      actionId: actionId ?? this.actionId,
      message: message ?? this.message,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'business_name': businessName,
      'business_contact_number': businessContactNumber,
      'gst_number': gstNumber,
      'msme_number': msmeNumber,
      'billing_address': billingAddress?.toMap(),
      'shipping_address': shippingAddress?.toMap(),
      'status': status,
      'request_id': requestId,
      'action_id': actionId,
      'message': message,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory EnterpriseVerificationModel.fromMap(Map<String, dynamic> map) {
    return EnterpriseVerificationModel(
      id: map['id'] as String?,
      businessName: map['business_name'] as String?,
      businessContactNumber: map['business_contact_number'] as String?,
      gstNumber: map['gst_number'] as String?,
      msmeNumber: map['msme_number'] as String?,
      billingAddress: map['billing_address'] != null
          ? BillingShippingAddressModel.fromMap(map['billing_address'] as Map<String, dynamic>)
          : null,
      shippingAddress: map['shipping_address'] != null
          ? BillingShippingAddressModel.fromMap(map['shipping_address'] as Map<String, dynamic>)
          : null,
      status: map['status'] as String?,
      requestId: map['request_id'] as String?,
      actionId: map['action_id'] as String?,
      message: map['message'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'])
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.tryParse(map['updated_at'])
          : null,
    );
  }

  String toJson() => json.encode(toMap());

  factory EnterpriseVerificationModel.fromJson(String source) =>
      EnterpriseVerificationModel.fromMap(json.decode(source));

  @override
  String toString() {
    return 'EnterpriseVerificationModel(id: $id, businessName: $businessName, businessContactNumber: $businessContactNumber, gstNumber: $gstNumber, msmeNumber: $msmeNumber, billingAddress: $billingAddress, shippingAddress: $shippingAddress, status: $status, requestId: $requestId, actionId: $actionId, message: $message, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is EnterpriseVerificationModel &&
        other.id == id &&
        other.businessName == businessName &&
        other.businessContactNumber == businessContactNumber &&
        other.gstNumber == gstNumber &&
        other.msmeNumber == msmeNumber &&
        other.billingAddress == billingAddress &&
        other.shippingAddress == shippingAddress &&
        other.status == status &&
        other.requestId == requestId &&
        other.actionId == actionId &&
        other.message == message &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        businessName.hashCode ^
        businessContactNumber.hashCode ^
        gstNumber.hashCode ^
        msmeNumber.hashCode ^
        billingAddress.hashCode ^
        shippingAddress.hashCode ^
        status.hashCode ^
        requestId.hashCode ^
        actionId.hashCode ^
        message.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode;
  }
}

enum EnterpriseVerificationStatus {
  none,
  pending,
  verified,
  error
}

class BillingShippingAddressModel {
  final String? zip;
  final String? city;
  final String? state;
  final String? address;
  final String? country;
  final String? street2;
  final String? stateCode;

  BillingShippingAddressModel({
    this.zip,
    this.city,
    this.state,
    this.address,
    this.country,
    this.street2,
    this.stateCode,
  });

  BillingShippingAddressModel copyWith({
    String? zip,
    String? city,
    String? state,
    String? address,
    String? country,
    String? street2,
    String? stateCode,
  }) {
    return BillingShippingAddressModel(
      zip: zip ?? this.zip,
      city: city ?? this.city,
      state: state ?? this.state,
      address: address ?? this.address,
      country: country ?? this.country,
      street2: street2 ?? this.street2,
      stateCode: stateCode ?? this.stateCode,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'zip': zip,
      'city': city,
      'state': state,
      'address': address,
      'country': country,
      'street2': street2,
      'state_code': stateCode,
    };
  }

  factory BillingShippingAddressModel.fromMap(Map<String, dynamic> map) {
    return BillingShippingAddressModel(
      zip: map['zip'] as String?,
      city: map['city'] as String?,
      state: map['state'] as String?,
      address: map['address'] as String?,
      country: map['country'] as String?,
      street2: map['street2'] as String?,
      stateCode: map['state_code'] as String?,
    );
  }

  String toJson() => json.encode(toMap());

  factory BillingShippingAddressModel.fromJson(String source) =>
      BillingShippingAddressModel.fromMap(json.decode(source));

  @override
  String toString() {
    return 'BillingShippingAddressModel(zip: $zip, city: $city, state: $state, address: $address, country: $country, street2: $street2, stateCode: $stateCode)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is BillingShippingAddressModel &&
        other.zip == zip &&
        other.city == city &&
        other.state == state &&
        other.address == address &&
        other.country == country &&
        other.street2 == street2 &&
        other.stateCode == stateCode;
  }

  @override
  int get hashCode {
    return zip.hashCode ^
        city.hashCode ^
        state.hashCode ^
        address.hashCode ^
        country.hashCode ^
        street2.hashCode ^
        stateCode.hashCode;
  }
}
