class ServiceRequestModel {
  final int? categoryId;
  final String? requestedCategoryName;
  final String? requestedServiceName;
  final String? requestedServiceDescription;
  final String? userId;

  ServiceRequestModel({
    this.categoryId,
    this.requestedCategoryName,
    this.requestedServiceName,
    this.requestedServiceDescription,
    this.userId,
  });

  Map<String, dynamic> toJson() => {
        'category_id': categoryId,
        'requested_category_name': requestedCategoryName,
        'requested_service_name': requestedServiceName,
        'requested_service_description': requestedServiceDescription,
        'user_id': userId,
      };

  @override
  String toString() {
    return 'ServiceRequestModel(categoryId: $categoryId, requestedCategoryName: $requestedCategoryName, requestedServiceName: $requestedServiceName, requestedServiceDescription: $requestedServiceDescription, userId: $userId)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ServiceRequestModel &&
        other.categoryId == categoryId &&
        other.requestedCategoryName == requestedCategoryName &&
        other.requestedServiceName == requestedServiceName &&
        other.requestedServiceDescription == requestedServiceDescription &&
        other.userId == userId;
  }

  @override
  int get hashCode =>
      categoryId.hashCode ^
      requestedCategoryName.hashCode ^
      requestedServiceName.hashCode ^
      requestedServiceDescription.hashCode ^
      userId.hashCode;
}
