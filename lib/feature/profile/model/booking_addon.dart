import 'package:bookmytask/feature/cart/addons/model/addon_model.dart';

class BookingAddon {
  final int id;
  final int bookingId;
  final int addonId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool softDelete;
  final String type;
  final int? batchId;
  final String status;
  final AddOnModel? addon;

  BookingAddon({
    required this.id,
    required this.bookingId,
    required this.addonId,
    required this.createdAt,
    required this.updatedAt,
    required this.softDelete,
    required this.type,
    required this.batchId,
    required this.status,
    this.addon,
  });

  factory BookingAddon.fromJson(Map<String, dynamic> json) {
    return BookingAddon(
      id: json['id'],
      bookingId: json['booking_id'],
      addonId: json['addon_id'],
      createdAt: DateTime.parse(json['created_at']).toLocal(),
      updatedAt: DateTime.parse(json['updated_at']).toLocal(),
      softDelete: json['soft_delete'],
      type: json['type'],
      batchId: json['batch_id'],
      status: json['status'],
      addon: json['addon'] != null
          ? AddOnModel.fromMap(json['addon'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'booking_id': bookingId,
      'addon_id': addonId,
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
      'soft_delete': softDelete,
      'type': type,
      'batch_id': batchId,
      'status': status,
      'addon': addon?.toMap(),
    };
  }
}
