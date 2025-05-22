import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/app_utiles.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../../core/widgets/symmetric_padding.dart';
import '../../../../task/models/user_package.dart';
import '../../../widgets/booking_card.dart';
import '../../../widgets/contact_details_widget.dart';

@RoutePage()
class PlanDetailsPage extends StatefulWidget {
   const PlanDetailsPage({super.key, required this.userPackage});
final UserPackage userPackage ;

  @override
  State<PlanDetailsPage> createState() => _PlanDetailsPageState();
}

class _PlanDetailsPageState extends State<PlanDetailsPage> {

  @override
  Widget build(BuildContext context) {
    final package = widget.userPackage.package;
    final services = package?.categoryNames?.join(' / ') ?? '';
    final pricingBreakdown = widget.userPackage.pricingBreakdown;
    num packageAmount = 0;
    if (pricingBreakdown != null &&
        pricingBreakdown.items != null &&
        pricingBreakdown.items!.isNotEmpty) {
      final packageItem = pricingBreakdown.items!.firstWhere(
            (item) => item.type == 'package',
        orElse: () => pricingBreakdown.items!.first,
      );
      packageAmount = packageItem.amount ?? 0;
    }

    return  Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: SymmetricPadding(
                  vertical: 24,
                  horizontal: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          InkWell(
                            onTap: () => Navigator.pop(context),
                            child: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 20,
                            ),
                          ),
                          Text(
                            "Booking #${package?.id}",
                            style: appTextTheme.titleSmall,
                          ),
                          const Spacer(),
                          Text(
                            "Active",
                            style: appTextTheme.titleSmall?.copyWith(
                              color: const Color(0xFF6A6A6A),
                            ),
                          ),
                        ],
                      ),
                      verticalSpaceMedium,
                      Text(package?.name ?? "Quarterly maintenance package",style: appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),),
                       verticalSpaceRegular,
                       Text(services,style: appTextTheme.displaySmall?.copyWith(color: Color(0xff6A6A6A)),),
                       verticalSpaceMedium,
                       PlanDetailsSection(
                         service: services,
                         price: packageAmount.toString(),
                       ),
                      verticalSpaceMedium,
                      const ClubCard(),
                      verticalSpaceMedium,
                      BookingCard(
                        bookingId: 0,
                        scheduleSlot: '',
                        status: 'Booked',
                        price: '3234',
                        services: [
                          ServiceInfo(
                            icon: Icons.electrical_services,
                            title: 'Electrician',
                            serviceName: ""
                          ),
                          ServiceInfo(
                            icon: Icons.handyman,
                            title: 'Carpenty',
                            serviceName: ""
                          ),
                        ],
                        onBookingDetails: () {},
                        onBookAgain: () {},
                      ),
                      verticalSpaceMedium,
                      BookingCard(
                        scheduleSlot:"" ,
                        bookingId: 0,
                        status: 'Booked',
                        price: '3234',
                        services: [
                          ServiceInfo(
                            icon: Icons.electrical_services,
                            title: 'Electrician',
                            serviceName: ""
                          ),

                          ServiceInfo(
                            icon: Icons.handyman,
                            title: 'Carpenty',
                            serviceName: ""
                          ),
                        ],
                        onBookingDetails: () {},
                        onBookAgain: () {},
                      ),
                      verticalSpaceLarge,
                    ],
                  ),
                ),
              ),
            ),
            AppUtils.ContainerActionButton(context: context,text: "Renew now to continue saving",
            onPressed: (){}),

          ],
        ),
      ),
    );
  }
}
