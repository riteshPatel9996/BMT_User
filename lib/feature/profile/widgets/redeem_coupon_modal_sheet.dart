import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/profile/provider/fetch_wallet_balance_provider.dart';
import 'package:bookmytask/feature/profile/repository/profile_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';

class RedeemCouponModalSheet extends StatefulWidget {
  const RedeemCouponModalSheet({super.key});

  @override
  State<RedeemCouponModalSheet> createState() => _RedeemCouponModalSheetState();
}

class _RedeemCouponModalSheetState extends State<RedeemCouponModalSheet> {
  bool _isKeyboardVisible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
          setState(() {
            _isKeyboardVisible = keyboardHeight > 0;
          });
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    if ((keyboardHeight > 0) != _isKeyboardVisible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _isKeyboardVisible = keyboardHeight > 0;
          });
        }
      });
    }

    final initialSize = _isKeyboardVisible ? 0.60 : 0.3;

    if (kIsWeb) {
      final isDesktopView =
          ResponsiveBreakpoints.of(context).largerThan(TABLET);
      if (isDesktopView) {
        return CommonWebModalSheet(
          paddding: 0,
          child: SizedBox(
            width: MediaQuery.of(context).size.width * 0.35,
            child: IntrinsicHeight(
              child: RedeemCouponContent(
                scrollController: ScrollController(),
                isKeyboardVisible: _isKeyboardVisible,
              ),
            ),
          ),
        );
      }
      return RedeemCouponContent(scrollController: ScrollController());
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      body: DraggableScrollableSheet(
        initialChildSize: initialSize,
        minChildSize: 0.60,
        maxChildSize: 0.61,
        snapSizes: const [0.61],
        snap: true,
        builder: (context, scrollController) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -28,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    width: 48,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.thirdColor,
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
              Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: RedeemCouponContent(
                  scrollController: scrollController,
                  isKeyboardVisible: _isKeyboardVisible,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class RedeemCouponContent extends ConsumerStatefulWidget {
  const RedeemCouponContent({
    required this.scrollController,
    this.isKeyboardVisible = false,
    super.key,
  });

  final ScrollController scrollController;
  final bool isKeyboardVisible;

  @override
  ConsumerState<RedeemCouponContent> createState() =>
      _RedeemCouponContentState();
}

class _RedeemCouponContentState extends ConsumerState<RedeemCouponContent> {
  final TextEditingController _couponController = TextEditingController();
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);
  String? _errorMessage;

  @override
  void dispose() {
    _couponController.dispose();
    _isLoadingNotifier.dispose();
    super.dispose();
  }

  // Method to redeem coupon
  Future<void> _redeemCoupon() async {
    final couponCode = _couponController.text.trim();
    if (couponCode.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter a coupon code';
      });
      return;
    }

    // Clear previous error
    setState(() {
      _errorMessage = null;
    });

    _isLoadingNotifier.value = true;

    try {
      final result =
          await ref.read(profileRepositoryProvider).redeemGiftVoucher(
                code: couponCode,
              );

      result.fold(
        (failure) {
          if (mounted) {
            setState(() {
              _errorMessage = failure.message ??
                  'Oops! This code doesn\'t seem to be valid. Please try again';
            });
          }
        },
        (success) {
          if (mounted) {
            // Extract data from success response
            final couponCode =
                success['code']?.toString() ?? _couponController.text.trim();
            final amount = (success['amount'] ?? 0).toDouble();

            // Close the current modal
            ref.invalidate(walletBalanceProvider);
            Navigator.pop(context);
            // Show success modal with dynamic data
            _showSuccessModal(context, couponCode, amount);
          }
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage =
              'Oops! This code doesn\'t seem to be valid. Please try again';
        });
      }
    } finally {
      _isLoadingNotifier.value = false;
    }
  }

  void _showSuccessModal(
      BuildContext context, String couponCode, double amount) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: false,
      backgroundColor: Colors.transparent,
      builder: (context) => CouponSuccessSheet(
        couponCode: couponCode,
        amount: amount,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
          bottomRight: kIsWeb ? Radius.circular(20) : Radius.circular(0),
          bottomLeft: kIsWeb ? Radius.circular(20) : Radius.circular(0),
        ),
      ),
      child: SingleChildScrollView(
        controller: widget.scrollController,
        child: Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SvgPicture.asset(SvgPaths.discountPercentageIcon),
                  horizontalSpaceSmall,
                  Text(
                    'Apply coupon code',
                    style: appTextTheme.titleMedium,
                  ),
                ],
              ),
              verticalSpaceMedium,
              TextField(
                controller: _couponController,
                decoration: InputDecoration(
                  hintText: 'Enter coupon code',
                  hintStyle: kIsWeb
                      ? appTextTheme.displayMedium?.copyWith(
                          fontSize: 18,
                        )
                      : appTextTheme.titleSmall
                          ?.copyWith(color: AppColors.thirdColor),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                  ),
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 8),
                Text(
                  _errorMessage!,
                  style: appTextTheme.bodySmall?.copyWith(
                    color: Colors.red,
                  ),
                ),
              ],
              verticalSpaceMedium,
              SizedBox(
                width: double.infinity,
                child: ValueListenableBuilder<bool>(
                  valueListenable: _isLoadingNotifier,
                  builder: (context, isLoading, _) {
                    return ElevatedButton(
                      onPressed: isLoading ? null : _redeemCoupon,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.0,
                              ),
                            )
                          : Text(
                              "Apply",
                              style: appTextTheme.bodyMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: kIsWeb
                                      ? FontWeight.w400
                                      : FontWeight.w500),
                            ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CouponSuccessSheet extends StatefulWidget {
  final String couponCode;
  final double amount;

  const CouponSuccessSheet({
    super.key,
    required this.couponCode,
    required this.amount,
  });

  @override
  State<CouponSuccessSheet> createState() => _CouponSuccessSheetState();
}

class _CouponSuccessSheetState extends State<CouponSuccessSheet> {
  bool _isKeyboardVisible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
          setState(() {
            _isKeyboardVisible = keyboardHeight > 0;
          });
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    if ((keyboardHeight > 0) != _isKeyboardVisible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _isKeyboardVisible = keyboardHeight > 0;
          });
        }
      });
    }

    final initialSize = _isKeyboardVisible ? 0.6 : 0.56;

    if (kIsWeb) {
      final isDesktopView =
          ResponsiveBreakpoints.of(context).largerThan(TABLET);
      if (isDesktopView) {
        return CommonWebModalSheet(
          child: IntrinsicHeight(
            child: IntrinsicWidth(
              child: CouponSuccessContent(
                couponCode: widget.couponCode,
                amount: widget.amount,
                isKeyboardVisible: _isKeyboardVisible,
              ),
            ),
          ),
        );
      }
      return CouponSuccessContent(
        couponCode: widget.couponCode,
        amount: widget.amount,
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -28,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 48,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.thirdColor,
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: CouponSuccessContent(
              couponCode: widget.couponCode,
              amount: widget.amount,
              isKeyboardVisible: _isKeyboardVisible,
            ),
          ),
        ],
      ),
    );
  }
}

class CouponSuccessContent extends StatelessWidget {
  final String couponCode;
  final double amount;
  final bool isKeyboardVisible;

  const CouponSuccessContent({
    super.key,
    required this.couponCode,
    required this.amount,
    this.isKeyboardVisible = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: kIsWeb ? 0 : 24,
        right: kIsWeb ? 0 : 24,
        top: kIsWeb ? 0 : 24,
        bottom: kIsWeb ? 0 : MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: kIsWeb
          ? CoupanSuccessWebContent(
              couponCode: couponCode,
              amount: amount,
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SvgPicture.asset(SvgPaths.moneyWalletIcon),
                CouponSuccessBody(
                  couponCode: couponCode,
                  amount: amount,
                ),
                verticalSpaceRegular,
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      "Proceed",
                      style: appTextTheme.bodyMedium
                          ?.copyWith(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class CoupanSuccessWebContent extends StatelessWidget {
  const CoupanSuccessWebContent({
    super.key,
    required this.couponCode,
    required this.amount,
  });
  final String couponCode;
  final double amount;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          children: [
            SvgPicture.asset(SvgPaths.moneyWalletIcon),
            horizontalSpaceMedium,
            CouponSuccessBody(
              couponCode: couponCode,
              amount: amount,
            ),
          ],
        ),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              "Proceed",
              style: appTextTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: kIsWeb ? FontWeight.w400 : FontWeight.w500,
                  fontSize: kIsWeb ? 24 : 18),
            ),
          ),
        ),
      ],
    );
  }
}

class CouponSuccessBody extends StatelessWidget {
  const CouponSuccessBody({
    super.key,
    required this.couponCode,
    required this.amount,
  });
  final String couponCode;
  final double amount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          kIsWeb ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        verticalSpaceMediumLarge,
        Text(
          'Ka-ching! You just got richer',
          style:
              appTextTheme.titleMedium?.copyWith(color: AppColors.orangeColor),
        ),
        kIsWeb ? verticalSpaceLessThanRegular : verticalSpaceSmall,
        Text(
          "'$couponCode' has been applied successfully!",
          style:
              appTextTheme.headlineSmall?.copyWith(color: AppColors.secondary),
        ),
        kIsWeb ? verticalSpaceSmall : verticalSpaceSmall,
        Text(
          "₹${amount.toInt()} added to your wallet",
          style: appTextTheme.titleMedium?.copyWith(color: AppColors.secondary),
        ),
        kIsWeb ? verticalSpaceMedium : SizedBox(),
      ],
    );
  }
}
