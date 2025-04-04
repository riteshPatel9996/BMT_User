import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/wallet_widget.dart';
import 'package:flutter/material.dart';
import '../../../../core/constants/paths.dart';
import '../../../../core/utility/design_utility.dart';
import '../../widgets/payment_method_item.dart';
import '../../widgets/payment_methods_section.dart';
import '../../widgets/wallet_card.dart';

class PaymentCard extends StatelessWidget {
   PaymentCard({required this.maxWidth,super.key});
  double maxWidth;
  @override
  Widget build(BuildContext context) {
    final isSmallScreen = maxWidth < 768;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WalletScreenWidgets(
          maxWidth:maxWidth,
        ),
        verticalSpaceRegular,
        const PaymentMethodsSection(
          title: "Cards",
          widget: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cards Section
              PaymentMethodItem(
                icon: SvgPaths.visa1,
                title: "John's credit card",
                subtitle:
                "Amazon Pay ICICI Bank Credit Card ending in 7007",
              ),
              PaymentMethodItem(
                icon: SvgPaths.visa1,
                title: "John's credit card",
                subtitle:
                "Amazon Pay ICICI Bank Credit Card ending in 7007",
              ),
              PaymentMethodItem(
                icon: SvgPaths.credit_card,
                title: "Add credit or debit cards",
                showAddButton: true,
                showArrow: false,
              ),
            ],
          ),
        ),
        verticalSpaceRegular,
        const PaymentMethodsSection(
            title: "UPI",
            widget: Column(
              children: [
                PaymentMethodItem(
                  icon: SvgPaths.pay,
                  title: "BHIM UPI",
                ),
                PaymentMethodItem(
                  icon: SvgPaths.pay,
                  title: "Add new UPI ID",
                  showAddButton: true,
                  showArrow: false,
                ),
              ],
            )),
        verticalSpaceRegular,

        const PaymentMethodsSection(
          title: "Wallet",
          widget: PaymentMethodItem(
            icon: SvgPaths.pay,
            title: "Amazon pay balance",
            balance: "₹89.23",
          ),
        ),
        verticalSpaceRegular,
        const PaymentMethodsSection(
          title: "Netbanking",
          widget: PaymentMethodItem(
            icon: SvgPaths.accountBalance,
            title: "Netbanking",
            showAddButton: true,
            showArrow: false,
          ),
        )
      ],
    );
  }
}
