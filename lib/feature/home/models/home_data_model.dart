import 'package:bookmytask/feature/home/models/enum/home_section_enum.dart';

import '../../task/models/service_model.dart';

class HomeDataModel {
  final List<HomeSectionModel>? sections;

  HomeDataModel({this.sections});

  factory HomeDataModel.fromJson(Map<String, dynamic> json) {
    return HomeDataModel(
      sections: json['sections'] != null
          ? (json['sections'] as List)
          .map((section) => HomeSectionModel.fromJson(section))
          .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sections': sections?.map((section) => section.toJson()).toList(),
    };
  }
}

class HomeSectionModel {
  final String? id;
  final String? title;
  final HomeSectionEnum? type;
  final int? displayOrder;
  final bool? isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<HomeItemModel>? items;
  final List<FilterModel>? filters;

  HomeSectionModel({
    this.id,
    this.title,
    this.type,
    this.displayOrder,
    this.isActive,
    this.createdAt,
    this.updatedAt,
    this.items,
    this.filters,
  });

  factory HomeSectionModel.fromJson(Map<String, dynamic> json) {
    return HomeSectionModel(
      id: json['id'] as String?,
      title: json['title'] as String?,
      type: json['type'] != null
          ? HomeSectionEnum.fromString(json['type'])
          : null,
      displayOrder: json['display_order'] as int?,
      isActive: json['is_active'] as bool?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])?.toLocal()
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])?.toLocal()
          : null,
      items: json['items'] != null
          ? (json['items'] as List)
          .map((item) => HomeItemModel.fromJson(item))
          .toList()
          : null,
      filters: json['filters'] != null
          ? (json['filters'] as List)
          .map((filter) => FilterModel.fromJson(filter))
          .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type?.value,
      'display_order': displayOrder,
      'is_active': isActive,
      'created_at': createdAt?.toUtc().toIso8601String(),
      'updated_at': updatedAt?.toUtc().toIso8601String(),
      'items': items?.map((item) => item.toJson()).toList(),
      'filters': filters?.map((filter) => filter.toJson()).toList(),
    };
  }
}

// Item Model
class HomeItemModel {
  final String? id;
  final String? sectionId;
  final int? displayOrder;
  final HomeItemDataModel? data;
  final bool? isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  HomeItemModel({
    this.id,
    this.sectionId,
    this.displayOrder,
    this.data,
    this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  factory HomeItemModel.fromJson(Map<String, dynamic> json) {
    // Handle both string UUIDs and integer IDs
    String? idValue;
    if (json['id'] != null) {
      if (json['id'] is String) {
        idValue = json['id'] as String;
      } else if (json['id'] is int) {
        idValue = (json['id'] as int).toString();
      }
    }

    return HomeItemModel(
      id: idValue,
      sectionId: json['section_id'] as String?,
      displayOrder: json['display_order'] as int?,
      data: json['data'] != null
          ? HomeItemDataModel.fromJson(json['data'])
          : null,
      isActive: json['is_active'] as bool?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])?.toLocal()
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])?.toLocal()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'section_id': sectionId,
      'display_order': displayOrder,
      'data': data?.toJson(),
      'is_active': isActive,
      'created_at': createdAt?.toUtc().toIso8601String(),
      'updated_at': updatedAt?.toUtc().toIso8601String(),
    };
  }
}

// Item Data Model (handles all different item types)
class HomeItemDataModel {
  final String? itemType;
  final String? videoUrl;
  final String? name;
  final ActionModel? action;
  final String? imageUrl;
  final String? priceUnit;
  final String? discountText;
  final double? originalPrice;
  final double? discountedPrice;
  final int? rating;
  final String? description;
  final String? text;
  final String? styleType;
  final List<String>? tags;
  final int? serviceId;
  final String? serviceName;
  final ServiceModel? service;

  HomeItemDataModel({
    this.itemType,
    this.videoUrl,
    this.name,
    this.action,
    this.imageUrl,
    this.priceUnit,
    this.discountText,
    this.originalPrice,
    this.discountedPrice,
    this.rating,
    this.description,
    this.text,
    this.styleType,
    this.tags,
    this.serviceId,
    this.serviceName,
    this.service,
  });

  factory HomeItemDataModel.fromJson(Map<String, dynamic> json) {
    return HomeItemDataModel(
      itemType: json['item_type'] as String?,
      videoUrl: json['video_url'] as String?,
      name: json['name'] as String?,
      action: json['action'] != null
          ? ActionModel.fromJson(json['action'])
          : null,
      imageUrl: json['image_url'] as String?,
      priceUnit: json['price_unit'] as String?,
      discountText: json['discount_text'] as String?,
      originalPrice: (json['original_price'] as num?)?.toDouble(),
      discountedPrice: (json['discounted_price'] as num?)?.toDouble(),
      rating: json['rating'] as int?,
      description: json['description'] as String?,
      text: json['text'] as String?,
      styleType: json['style_type'] as String?,
      tags: json['tags'] != null
          ? List<String>.from(json['tags'])
          : null,
      serviceId: json['service_id'] as int?,
      serviceName: json['service_name'] as String?,
      service: json['service'] != null
          ? ServiceModel.fromJson(json['service'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'item_type': itemType,
      'video_url': videoUrl,
      'name': name,
      'action': action?.toJson(),
      'image_url': imageUrl,
      'price_unit': priceUnit,
      'discount_text': discountText,
      'original_price': originalPrice,
      'discounted_price': discountedPrice,
      'rating': rating,
      'description': description,
      'text': text,
      'style_type': styleType,
      'tags': tags,
      'service_id': serviceId,
      'service_name': serviceName,
      'service': service?.toJson(),
    };
  }
}

class ActionModel {
  final String? type;
  final String? value;
  final List<int>? categoryIds;

  ActionModel({this.type, this.value, this.categoryIds});

  factory ActionModel.fromJson(Map<String, dynamic> json) {
    return ActionModel(
      type: json['type'] as String?,
      value: json['value'] as String?,
      categoryIds: json['category_ids'] != null
          ? List<int>.from(json['category_ids'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'value': value,
      'category_ids': categoryIds,
    };
  }
}

class FilterModel {
  final String? id;
  final String? sectionId;
  final String? title;
  final String? filterKey;
  final int? displayOrder;
  final bool? isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  FilterModel({
    this.id,
    this.sectionId,
    this.title,
    this.filterKey,
    this.displayOrder,
    this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  factory FilterModel.fromJson(Map<String, dynamic> json) {
    return FilterModel(
      id: json['id'] as String?,
      sectionId: json['section_id'] as String?,
      title: json['title'] as String?,
      filterKey: json['filter_key'] as String?,
      displayOrder: json['display_order'] as int?,
      isActive: json['is_active'] as bool?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])?.toLocal()
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])?.toLocal()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'section_id': sectionId,
      'title': title,
      'filter_key': filterKey,
      'display_order': displayOrder,
      'is_active': isActive,
      'created_at': createdAt?.toUtc().toIso8601String(),
      'updated_at': updatedAt?.toUtc().toIso8601String(),
    };
  }
}