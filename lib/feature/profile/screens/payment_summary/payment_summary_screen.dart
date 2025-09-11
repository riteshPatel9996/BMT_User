import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/profile/screens/payment_summary/widget/payment_summary_body_mobile.dart';
import 'package:bookmytask/feature/profile/screens/payment_summary/widget/payment_summary_body_web.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/profile_sub_header_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../home/widgets/top_nav_bar_web.dart';

@RoutePage()
class PaymentSummaryPage extends ConsumerStatefulWidget {
  const PaymentSummaryPage({required this.bookingId,super.key});
  final int bookingId;


  @override
  ConsumerState<PaymentSummaryPage> createState() => _PaymentSummaryPageState();
}

class _PaymentSummaryPageState extends ConsumerState<PaymentSummaryPage> {
  @override
  Widget build(BuildContext context) {
    return kIsWeb
        ? Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            children: [
              const TopNavBarWeb(),
              verticalSpaceSemiLarge,
              const ProfileSubHeaderCommon(),
              verticalSpaceMediumLarge,
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                       PaymentSummaryBodyWeb(bookingId: widget.bookingId),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    )
        : Scaffold(
      body: SafeArea(
        bottom: false,
        child: PaymentSummaryMobileBody(bookingId: widget.bookingId),
      ),
    );
  }
}
