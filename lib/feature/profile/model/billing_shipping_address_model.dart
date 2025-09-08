// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class BillingShippingAddressModel {
  String? zip;
  String? city;
  String? state;
  String? address;
  String? country;
  String? street2;
  String? stateCode;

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
    return <String, dynamic>{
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
