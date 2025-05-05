import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/app_utiles.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../../core/widgets/symmetric_padding.dart';
import '../../../widgets/booking_card.dart';
import '../../../widgets/contact_details_widget.dart';

@RoutePage()
class PlanDetailsPage extends StatelessWidget {
  const PlanDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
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
                            "Booking #21938",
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
                      Text("Quarterly maintenance package",style: appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),),
                       verticalSpaceRegular,
                       Text("Electrical / Plumbing / Gardening / Carpentry",style: appTextTheme.displaySmall?.copyWith(color: Color(0xff6A6A6A)),),
                       verticalSpaceMedium,
                      const PlanDetailsSection(),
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
