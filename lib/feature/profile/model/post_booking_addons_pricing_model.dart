import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';

class PostBookingAddonsPricingModel {
  final BreakDownPrice? breakdown;
  final PaymentSummary? paymentSummary;

  PostBookingAddonsPricingModel({
    this.breakdown,
    this.paymentSummary,
  });

  factory PostBookingAddonsPricingModel.fromJson(Map<String, dynamic> json) => PostBookingAddonsPricingModel(
    breakdown: json["breakdown"] == null ? null : BreakDownPrice.fromJson(json["breakdown"]),
    paymentSummary: json["payment_summary"] == null ? null : PaymentSummary.fromJson(json["payment_summary"]),
  );

  Map<String, dynamic> toJson() => {
    "breakdown": breakdown?.toJson(),
    "payment_summary": paymentSummary?.toJson(),
  };
}


class PaymentSummary {
  final double? totalPendingAmount;
  final int? pendingItemsCount;
  final int? pendingBatchesCount;
  final bool? hasPendingPayments;

  PaymentSummary({
    this.totalPendingAmount,
    this.pendingItemsCount,
    this.pendingBatchesCount,
    this.hasPendingPayments,
  });

  factory PaymentSummary.fromJson(Map<String, dynamic> json) => PaymentSummary(
    totalPendingAmount: (json["total_pending_amount"] as num?)?.toDouble(),
    pendingItemsCount: json["pending_items_count"],
    pendingBatchesCount: json["pending_batches_count"],
    hasPendingPayments: json["has_pending_payments"],
  );

  Map<String, dynamic> toJson() => {
    "total_pending_amount": totalPendingAmount,
    "pending_items_count": pendingItemsCount,
    "pending_batches_count": pendingBatchesCount,
    "has_pending_payments": hasPendingPayments,
  };
}
