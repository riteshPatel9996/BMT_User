enum PaymentType {
  walletTopup('wallet_topup'),
  membership('membership'),
  completePayment('complete_payment');

  const PaymentType(this.value);
  final String value;
}
