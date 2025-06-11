import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/wallet_widget.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../core/constants/paths.dart';
import '../../../../core/utility/design_utility.dart';
import '../../widgets/payment_method_item.dart';
import '../../widgets/payment_methods_section.dart';
import '../../widgets/wallet_card.dart';

class PaymentCard extends StatelessWidget {
   PaymentCard({super.key});
  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        isMobile || isTablet ? verticalSpaceRegular : const SizedBox.shrink(),
        const WalletScreenWidgets(
        ),
        verticalSpaceSemiLarge,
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
        verticalSpaceMediumLarge,
        const PaymentMethodsSection(
            title: "UPI",
            widget: Column(
              children: [
                PaymentMethodItem(
                  icon: SvgPaths.upi,
                  title: "BHIM UPI",
                ),
                PaymentMethodItem(
                  icon: SvgPaths.upi,
                  title: "Add new UPI ID",
                  showAddButton: true,
                  showArrow: false,
                ),
              ],
            )),
        verticalSpaceMediumLarge,
        const PaymentMethodsSection(
          title: "Wallet",
          widget: PaymentMethodItem(
            icon: SvgPaths.pay,
            title: "Amazon pay balance",
            balance: "₹89.23",
          ),
        ),
        verticalSpaceMediumLarge,
        const PaymentMethodsSection(
          title: "Netbanking",
          widget: PaymentMethodItem(
            icon: SvgPaths.bankAccount,
            title: "Netbanking",
            showAddButton: true,
            showArrow: false,
          ),
        )
      ],
    );
  }
}
