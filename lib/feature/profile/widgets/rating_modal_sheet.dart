import 'package:bookmytask/core/constants/paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/app_utiles.dart';
import '../../../core/utility/design_utility.dart';


class RatingModalSheet extends StatelessWidget {

  const RatingModalSheet({
    super.key,
  });

  static Future<void> show(BuildContext context,) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (BuildContext context) => const RatingModalSheet(),
    );
  }

  static Future<void> couponCode(BuildContext context,) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (BuildContext context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: const CouponCodeSheet(),
      ),
    );
  }

  static Future<void> successCouponCode(BuildContext context,) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (BuildContext context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: const CouponSuccessSheet(),
      ),
    );
  }

  static Future<void> referAndEarn(BuildContext context,) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (BuildContext context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child:  ReferAndEarnSheet(),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Booking #21938',
            style: appTextTheme.titleMedium,),
          verticalSpaceRegular,
          Row(
            children: [
              Text(
                'You rated ',
                style: appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
              ),
              horizontalSpaceSmall,
              Row(
                children: List.generate(
                  5,
                  (index) => const Icon(
                     Icons.star ,
                    size: 24,
                    color: AppColors.primary,
                  ),
                ),
              ),
              Spacer(),
              Text("23 Jun",style: appTextTheme.labelMedium?.copyWith(color: const Color(0xff6A6A6A)),)
            ],
          ),
          verticalSpaceMedium,
          Text(
            'Forem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, metus nec fringilla accumsan, risus sem sollicit udin lacus, ut interdum tellus elit sed risus. Maecenas eget condimentum velit, sit amet feugiat lectus. Class aptent taciti sociosqu ad litora torquent per conubia nostra, per',
            style: appTextTheme.headlineSmall?.copyWith(
              color: const Color(0xFF6A6A6A),
            ),
          ),
          verticalSpaceMedium,
          Text(
            "Thank you for your sweet words!♥️",
            style: appTextTheme.bodyMedium?.copyWith(
              color: AppColors.primary,
            ),
          ),
          verticalSpaceMedium,
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child:  Text("You're welcome!",style: appTextTheme.bodyMedium,),
            ),
          ),
        ],
      ),
    );
  }
}

class CouponCodeSheet extends StatelessWidget {
  const CouponCodeSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Apply coupon code',
              style: appTextTheme.titleMedium,
            ),
            verticalSpaceMedium,
            TextField(
              decoration: InputDecoration(
                hintText: 'Enter coupon code',
                hintStyle: appTextTheme.titleSmall?.copyWith(color: const Color(0xff6A6A6A)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                ),
              ),
            ),
            verticalSpaceMedium,
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  RatingModalSheet.successCouponCode(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  "Apply",
                  style: appTextTheme.bodyMedium?.copyWith(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReferAndEarnSheet extends StatefulWidget {
  const ReferAndEarnSheet({super.key});

  @override
  State<ReferAndEarnSheet> createState() => _ReferAndEarnSheetState();
}

class _ReferAndEarnSheetState extends State<ReferAndEarnSheet> {
  final TextEditingController _phoneController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleInvite() async {
    if (_phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a phone number')),
      );
      return;
    }
    setState(() {
      _isLoading = true;
    });
    try {
      String referralCode = 'BMT${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
      String phoneNumber = _phoneController.text;
      if (!phoneNumber.startsWith('+')) {
        phoneNumber = '+91$phoneNumber';
      }
      await AppUtils.sendSmsLink(phoneNumber, referralCode);
      if (mounted) {
        Navigator.pop(context);
        // RatingModalSheet.successCouponCode(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send invitation: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Refer & earn',
              style: appTextTheme.titleMedium,
            ),
            verticalSpaceMedium,
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                suffixIcon: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SvgPicture.asset(SvgPaths.contacts),
                ),
                prefixIcon: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(
                        SvgPaths.partner,
                        color: const Color(0xffCACACA),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "+91",
                        style: appTextTheme.titleSmall
                            ?.copyWith(color: const Color(0xffCACACA)),
                      ),
                    ],
                  ),
                ),
                hintText: "Enter your friend's phone number",
                hintStyle: appTextTheme.titleSmall?.copyWith(
                  color: const Color(0xff6A6A6A),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                ),
              ),
            ),
            verticalSpaceMedium,
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleInvite,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        "Invite!",
                        style: appTextTheme.bodyMedium?.copyWith(color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class CouponSuccessSheet extends StatelessWidget {
  const CouponSuccessSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SvgPicture.asset(SvgPaths.couponWallet),
            verticalSpaceMedium,
            Text(
              'Ka-ching! You just got richer',
              style: appTextTheme.titleMedium?.copyWith(color: Color(0xffFF9800)),
            ),
            verticalSpaceSmall,
            Text(
              "'BMT200' has been applied successfully!",
              style: appTextTheme.headlineSmall?.copyWith(color: const Color(0xff6A6A6A)),
            ),
            verticalSpaceSmall,
            Text(
              "₹200 added to your wallet",
              style: appTextTheme.titleMedium?.copyWith(color: const Color(0xff6A6A6A)),
            ),
            verticalSpaceMedium,
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  "Proceed",
                  style: appTextTheme.bodyMedium?.copyWith(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
//                Navigator.pop(context);
//                   RatingModalSheet.successCouponCode(context);