import '../../task/models/service_model.dart';

enum SectionType {
  VIDEO_BANNER,
  FEATURED_TASKS,
  TESTIMONIAL_CAROUSEL,
  DYNAMIC_DISCOUNTED_SERVICES,
  STATIC_INTERIOR_SECTION,
  INFO_CHIPS,
  AGGREGATED_SERVICE_LIST,
  CURATED_SERVICE_LIST,
  ENTERPRISE_ONLY_DYNAMIC_DISCOUNTED_SERVICES,
}

// Enums for item types
enum ItemType {
  video_banner,
  featured_task,
  testimonial,
  info_chip,
  service_item,
}

// Enums for action types
enum ActionType {
  VIEW_SERVICE,
  NAVIGATE_TO_SCREEN,
}

// Enums for price units
enum PriceUnit {
  HOUR,
  VISIT,
  HOURS,
}

// Enums for style types
enum StyleType {
  club,
  enterprise,
  general,
}

// Action Model
class ActionModel {
  final ActionType? type;
  final String? value;

  ActionModel({
    this.type,
    this.value,
  });

  factory ActionModel.fromJson(Map<String, dynamic> json) {
    return ActionModel(
      type: json['type'] != null
          ? ActionType.values.firstWhere(
            (e) => e.name == json['type'],
        orElse: () => ActionType.VIEW_SERVICE,
      )
          : null,
      value: json['value'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type?.name,
      'value': value,
    };
  }
}

class ItemDataModel {
  final ItemType? itemType;
  final String? videoUrl;
  final String? name;
  final ActionModel? action;
  final String? imageUrl;
  final PriceUnit? priceUnit;
  final String? discountText;
  final int? originalPrice;
  final int? discountedPrice;
  final int? rating;
  final String? description;
  final String? text;
  final StyleType? styleType;
  final List<String>? tags;
  final int? serviceId;
  final String? serviceName;
  final ServiceModel? service;

  ItemDataModel({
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

  factory ItemDataModel.fromJson(Map<String, dynamic> json) {
    return ItemDataModel(
      itemType: json['item_type'] != null
          ? ItemType.values.firstWhere(
            (e) => e.name == json['item_type'],
        orElse: () => ItemType.video_banner,
      )
          : null,
      videoUrl: json['video_url'] as String?,
      name: json['name'] as String?,
      action: json['action'] != null
          ? ActionModel.fromJson(json['action'])
          : null,
      imageUrl: json['image_url'] as String?,
      priceUnit: json['price_unit'] != null
          ? PriceUnit.values.firstWhere(
            (e) => e.name == json['price_unit'],
        orElse: () => PriceUnit.HOUR,
      )
          : null,
      discountText: json['discount_text'] as String?,
      originalPrice: json['original_price'] as int?,
      discountedPrice: json['discounted_price'] as int?,
      rating: json['rating'] as int?,
      description: json['description'] as String?,
      text: json['text'] as String?,
      styleType: json['style_type'] != null
          ? StyleType.values.firstWhere(
            (e) => e.name == json['style_type'],
        orElse: () => StyleType.general,
      )
          : null,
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
      'item_type': itemType?.name,
      'video_url': videoUrl,
      'name': name,
      'action': action?.toJson(),
      'image_url': imageUrl,
      'price_unit': priceUnit?.name,
      'discount_text': discountText,
      'original_price': originalPrice,
      'discounted_price': discountedPrice,
      'rating': rating,
      'description': description,
      'text': text,
      'style_type': styleType?.name,
      'tags': tags,
      'service_id': serviceId,
      'service_name': serviceName,
      'service': service?.toJson(),
    };
  }
}

// Item Model
class ItemModel {
  final String? id;
  final String? sectionId;
  final int? displayOrder;
  final ItemDataModel? data;
  final bool? isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ItemModel({
    this.id,
    this.sectionId,
    this.displayOrder,
    this.data,
    this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  factory ItemModel.fromJson(Map<String, dynamic> json) {
    return ItemModel(
      id: json['id'] as String?,
      sectionId: json['section_id'] as String?,
      displayOrder: json['display_order'] as int?,
      data: json['data'] != null
          ? ItemDataModel.fromJson(json['data'])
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

// Filter Model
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

// Section Model
class SectionModel {
  final String? id;
  final String? title;
  final SectionType? type;
  final int? displayOrder;
  final bool? isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<ItemModel>? items;
  final List<FilterModel>? filters;

  SectionModel({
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

  factory SectionModel.fromJson(Map<String, dynamic> json) {
    return SectionModel(
      id: json['id'] as String?,
      title: json['title'] as String?,
      type: json['type'] != null
          ? SectionType.values.firstWhere(
            (e) => e.name == json['type'],
        orElse: () => SectionType.VIDEO_BANNER,
      )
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
          .map((item) => ItemModel.fromJson(item))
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
      'type': type?.name,
      'display_order': displayOrder,
      'is_active': isActive,
      'created_at': createdAt?.toUtc().toIso8601String(),
      'updated_at': updatedAt?.toUtc().toIso8601String(),
      'items': items?.map((item) => item.toJson()).toList(),
      'filters': filters?.map((filter) => filter.toJson()).toList(),
    };
  }
}

// Main Home Data Model
class HomeDataModel {
  final List<SectionModel>? sections;

  HomeDataModel({
    this.sections,
  });

  factory HomeDataModel.fromJson(Map<String, dynamic> json) {
    return HomeDataModel(
      sections: json['sections'] != null
          ? (json['sections'] as List)
          .map((section) => SectionModel.fromJson(section))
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