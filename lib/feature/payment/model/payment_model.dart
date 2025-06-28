class Payment {
  final int? id;
  final String? razorpayOrderId;
  final String? razorpayPaymentId;
  final double? amount;
  final String status;
  final String paymentFor;
  final String? userId;
  final DateTime? createdAt;
  final int refId;

  Payment({
    this.id,
    this.razorpayOrderId,
    this.razorpayPaymentId,
    this.amount,
    required this.status,
    required this.paymentFor,
    this.userId,
    this.createdAt,
    required this.refId,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'],
      razorpayOrderId: json['razorpay_order_id'],
      razorpayPaymentId: json['razorpay_payment_id'],
      amount: json['amount'] != null ? double.tryParse(json['amount'].toString()) : null,
      status: json['status'] ?? 'pending',
      paymentFor: json['payment_for'] ?? '',
      userId: json['user_id'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      refId: json['ref_id'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'razorpay_order_id': razorpayOrderId,
      'razorpay_payment_id': razorpayPaymentId,
      'amount': amount,
      'status': status,
      'payment_for': paymentFor,
      'user_id': userId,
      'created_at': createdAt?.toIso8601String(),
      'ref_id': refId,
    };
  }
}
