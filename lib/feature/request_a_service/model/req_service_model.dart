class RequestServiceModel {
  String? messageDescription;
  String? serviceRequestForName;
  String? serviceRequestForPhone;
  int? addressId;
  DateTime? scheduleFor;
  DateTime? createdAt;
  DateTime? updatedAt;
  bool? softDelete;

  RequestServiceModel({
    this.messageDescription,
    this.serviceRequestForName,
    this.serviceRequestForPhone,
    this.addressId,
    this.scheduleFor,
    this.createdAt,
    this.updatedAt,
    this.softDelete,
  });

  factory RequestServiceModel.fromJson(Map<String, dynamic> json) {
    return RequestServiceModel(
      messageDescription: json['message_description'],
      serviceRequestForName: json['service_request_for_name'],
      serviceRequestForPhone: json['service_request_for_phone'],
      addressId: json['address_id'],
      scheduleFor: json['schedule_for'] != null
          ? DateTime.tryParse(json['schedule_for'])?.toLocal()
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])?.toLocal()
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])?.toLocal()
          : null,
      softDelete: json['soft_delete'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message_description': messageDescription,
      'service_request_for_name': serviceRequestForName,
      'service_request_for_phone': serviceRequestForPhone,
      'address_id': addressId,
      'schedule_for': scheduleFor?.toUtc().toIso8601String(),
      'created_at': createdAt?.toUtc().toIso8601String(),
      'updated_at': updatedAt?.toUtc().toIso8601String(),
      'soft_delete': softDelete,
    };
  }
}