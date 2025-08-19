class SlotAvailabilityResponse {
  final bool success;
  final SlotAvailabilityData? data;
  final String? message;

  SlotAvailabilityResponse({
    required this.success,
    this.data,
    this.message,
  });

  factory SlotAvailabilityResponse.fromJson(Map<String, dynamic> json) {
    return SlotAvailabilityResponse(
      success: json['success'] ?? false,
      data: json['data'] != null ? SlotAvailabilityData.fromJson(json['data']) : null,
      message: json['message'],
    );
  }
}

class SlotAvailabilityData {
  final String? pincode;
  final String? date;
  final String? timezone;
  final List<int>? serviceIds;
  final List<TimeSlot>? timeSlots;
  final int? totalSlots;
  final int? availableSlots;
  final int? unavailableSlots;

  SlotAvailabilityData({
    this.pincode,
    this.date,
    this.timezone,
    this.serviceIds,
    this.timeSlots,
    this.totalSlots,
    this.availableSlots,
    this.unavailableSlots,
  });

  factory SlotAvailabilityData.fromJson(Map<String, dynamic> json) {
    return SlotAvailabilityData(
      pincode: json['pincode'],
      date: json['date'],
      timezone: json['timezone'],
      serviceIds: json['service_ids'] != null 
          ? List<int>.from(json['service_ids'])
          : null,
      timeSlots: json['time_slots'] != null 
          ? (json['time_slots'] as List).map((slot) => TimeSlot.fromJson(slot)).toList()
          : null,
      totalSlots: json['total_slots'],
      availableSlots: json['available_slots'],
      unavailableSlots: json['unavailable_slots'],
    );
  }
}

class TimeSlot {
  final String? time;
  final String? timestamp;
  final bool? available;
  final List<int>? availableTaskmen;

  TimeSlot({
    this.time,
    this.timestamp,
    this.available,
    this.availableTaskmen,
  });

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    return TimeSlot(
      time: json['time'],
      timestamp: json['timestamp'],
      available: json['available'],
      availableTaskmen: json['available_taskmen'] != null 
          ? List<int>.from(json['available_taskmen'])
          : null,
    );
  }
} 