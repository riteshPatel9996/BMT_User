import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

class ServiceEnquiryRequest {
  final int serviceId;
  final int flowId;
  final List<EnquiryData> enquiryData;

  ServiceEnquiryRequest({
    required this.serviceId,
    required this.flowId,
    required this.enquiryData,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ServiceEnquiryRequest &&
        other.serviceId == serviceId &&
        other.flowId == flowId &&
        listEquals(other.enquiryData, enquiryData);
  }

  @override
  int get hashCode =>
      serviceId.hashCode ^ flowId.hashCode ^ enquiryData.hashCode;

  ServiceEnquiryRequest copyWith({
    int? serviceId,
    int? flowId,
    List<EnquiryData>? enquiryData,
  }) =>
      ServiceEnquiryRequest(
        serviceId: serviceId ?? this.serviceId,
        flowId: flowId ?? this.flowId,
        enquiryData: enquiryData ?? this.enquiryData,
      );

  ServiceEnquiryRequest addEnquiryData(List<EnquiryData> enquiryData) =>
      copyWith(
        enquiryData: [...this.enquiryData, ...enquiryData],
      );

  Map<String, dynamic> toJson() => {
        'service_id': serviceId,
        'flow_id': flowId,
        'enquiry_data': enquiryData.map((e) => e.toJson()).toList(),
      };

  @override
  String toString() => toJson().toString();
}

enum EnquiryDataType {
  singleSelect,
  multiSelect,
  multiAddress,
  file,
  inputs,
}

extension EnquiryDataTypeX on EnquiryDataType {
  String get apiLabel => switch (this) {
        EnquiryDataType.singleSelect => 'single_select',
        EnquiryDataType.multiSelect => 'multi_select',
        EnquiryDataType.multiAddress => 'multi_address',
        EnquiryDataType.file => 'file',
        EnquiryDataType.inputs => 'inputs',
      };
}

class EnquiryData {
  final EnquiryDataType type;
  final String title;
  final String? selectedOption;
  final List<String>? selectedOptions;
  final List<InputFlowElement>? inputs;
  final List<AddressPoint>? addressPoints;
  final XFile? xFile;
  final String? filePath;
  final String? fileMimeType;

  EnquiryData({
    required this.type,
    required this.title,
    this.selectedOption,
    this.selectedOptions,
    this.inputs,
    this.addressPoints,
    this.filePath,
    this.fileMimeType,
    this.xFile,
  });

  EnquiryData copyWith({
    EnquiryDataType? type,
    String? title,
    String? selectedOption,
    List<String>? selectedOptions,
    List<InputFlowElement>? inputs,
    List<AddressPoint>? addressPoints,
    String? fileUrl,
    String? fileType,
    XFile? xFile,
  }) =>
      EnquiryData(
        type: type ?? this.type,
        title: title ?? this.title,
        selectedOption: selectedOption ?? this.selectedOption,
        selectedOptions: selectedOptions ?? this.selectedOptions,
        inputs: inputs ?? this.inputs,
        addressPoints: addressPoints ?? this.addressPoints,
        filePath: fileUrl ?? filePath,
        fileMimeType: fileType ?? fileMimeType,
        xFile: xFile ?? this.xFile,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is EnquiryData &&
        other.type == type &&
        other.title == title &&
        other.selectedOption == selectedOption &&
        other.selectedOptions == selectedOptions &&
        other.inputs == inputs &&
        other.addressPoints == addressPoints &&
        other.filePath == filePath &&
        other.fileMimeType == fileMimeType &&
        other.xFile == xFile;
  }

  @override
  int get hashCode =>
      type.hashCode ^
      title.hashCode ^
      selectedOption.hashCode ^
      selectedOptions.hashCode ^
      inputs.hashCode ^
      addressPoints.hashCode ^
      filePath.hashCode ^
      fileMimeType.hashCode ^
      xFile.hashCode;

  Map<String, dynamic> toJson() {
    Map<String, dynamic> data = {
      'type': type.apiLabel,
      'title': title,
    };

    if (addressPoints != null && addressPoints!.isNotEmpty) {
      var addressPointsData = [];
      for (var i = 0; i < addressPoints!.length; i++) {
        addressPointsData.add(addressPoints![i]
            .copyWith(
                title: i == 0
                    ? 'Pick-up point'
                    : i == 1
                        ? 'Delivery point'
                        : 'Additional Delivery point')
            .toJson());
      }
      data['points'] = addressPointsData;
    }

    if (inputs != null && inputs!.isNotEmpty) {
      data['inputs'] = inputs!.map((e) => e.toJson()).toList();
    }

    if (filePath != null) {
      data['file_path'] = filePath;
      data['file_mime_type'] = fileMimeType;
    }

    if (selectedOption != null) {
      data['selected_option'] = selectedOption;
    }

    if (selectedOptions != null && selectedOptions!.isNotEmpty) {
      data['selected_options'] = selectedOptions;
    }

    return data;
  }

  bool get containsFile => filePath != null || xFile != null;

  @override
  String toString() => toJson().toString();

  EnquiryData addInput(InputFlowElement input) {
    return copyWith(
      inputs: [...(inputs ?? []), input],
    );
  }

  EnquiryData addAddressPoint(AddressPoint addressPoint) {
    return copyWith(
      addressPoints: [...(addressPoints ?? []), addressPoint],
    );
  }
}

enum InputType {
  dateTime,
  text,
  radio,
  checkbox,
}

class InputFlowElement {
  final InputType type;
  final String key;
  final String value;

  InputFlowElement({
    required this.type,
    required this.key,
    required this.value,
  });

  InputFlowElement copyWith({
    InputType? type,
    String? key,
    String? value,
  }) =>
      InputFlowElement(
        type: type ?? this.type,
        key: key ?? this.key,
        value: value ?? this.value,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is InputFlowElement &&
        other.type == type &&
        other.key == key &&
        other.value == value;
  }

  @override
  int get hashCode => type.hashCode ^ key.hashCode ^ value.hashCode;

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'key': key,
        'value': value,
      };

  @override
  String toString() => toJson().toString();
}

class AddressPoint {
  final int? addressId;
  final String? address;
  final String? addressName;
  final String? title;
  final num? lat;
  final num? lng;
  final String? contactNumber;
  final String? contactName;

  AddressPoint({
    this.addressId,
    this.address,
    this.addressName,
    this.title,
    this.lat,
    this.lng,
    this.contactNumber,
    this.contactName,
  });

  bool get isValid =>
      addressId != null || (address != null && lat != null && lng != null);

  AddressPoint copyWith({
    int? addressId,
    String? address,
    String? addressName,
    String? title,
    num? lat,
    num? lng,
    String? contactNumber,
    String? contactName,
  }) =>
      AddressPoint(
        addressId: addressId ?? this.addressId,
        address: address ?? this.address,
        addressName: addressName ?? this.addressName,
        title: title ?? this.title,
        lat: lat ?? this.lat,
        lng: lng ?? this.lng,
        contactNumber: contactNumber ?? this.contactNumber,
        contactName: contactName ?? this.contactName,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AddressPoint &&
        other.addressId == addressId &&
        other.address == address &&
        other.addressName == addressName &&
        other.title == title &&
        other.lat == lat &&
        other.lng == lng &&
        other.contactNumber == contactNumber &&
        other.contactName == contactName;
  }

  @override
  int get hashCode =>
      addressId.hashCode ^
      address.hashCode ^
      addressName.hashCode ^
      title.hashCode ^
      lat.hashCode ^
      lng.hashCode ^
      contactNumber.hashCode ^
      contactName.hashCode;

  Map<String, dynamic> toJson() => {
        'address_id': addressId,
        'address': address,
        'address_name': addressName,
        'label': title,
        'lat': lat,
        'lng': lng,
        'contact_number': contactNumber,
        'contact_name': contactName,
      };

  @override
  String toString() => toJson().toString();
}
