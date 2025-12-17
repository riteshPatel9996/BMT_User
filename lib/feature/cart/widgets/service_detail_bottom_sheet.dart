import 'package:bookmytask/feature/cart/widgets/service_detail_sheet_body_mobile.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ServiceDetailBottomSheet extends StatelessWidget {
  final int? serviceId;
  
  const ServiceDetailBottomSheet({this.serviceId, super.key});

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.4,
        ),
        child: IntrinsicHeight(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.all(20),
            child: _buildDummyWebContent(),
          ),
        ),
      );
    }
    return ServiceDetailSheetBodyMobile(serviceId: serviceId);
  }

  Widget _buildDummyWebContent() {
    return  SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Service Details Web soon',
            style: TextStyle(
              fontSize: kIsWeb ? 24 : 24.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          )
        ],
      ),
    );
  }
}
