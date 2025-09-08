import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:super_tooltip/super_tooltip.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../../../core/utility/app_utiles.dart';
import '../../../core/widgets/LabeledWidget.dart';
import '../../../core/widgets/symmetric_padding.dart';
import '../model/billing_shipping_address_model.dart';
import '../provider/enterprise_verification_provider.dart';
import 'address_form_widget.dart';

class BusinessDetailsSection extends ConsumerStatefulWidget {
  final TextEditingController businessNameController;
  final TextEditingController businessPhoneController;
  final TextEditingController gstNumberController;
  final TextEditingController msmeNumberController;
  final Function(BillingShippingAddressModel billingAddress, BillingShippingAddressModel? shippingAddress)? onAddressChanged;

  const BusinessDetailsSection({
    Key? key,
    required this.businessNameController,
    required this.businessPhoneController,
    required this.gstNumberController,
    required this.msmeNumberController,
    this.onAddressChanged,
  }) : super(key: key);

  @override
  ConsumerState<BusinessDetailsSection> createState() => _BusinessDetailsSectionState();
}

class _BusinessDetailsSectionState extends ConsumerState<BusinessDetailsSection> {
  bool _isExpanded = false;
  bool _useSameAddress = true;
  final _tooltipController = SuperTooltipController();
  final _formKey = GlobalKey<FormState>();
  
  // Billing Address Controllers (only for editable fields)
  final TextEditingController _billingZipController = TextEditingController();
  final TextEditingController _billingAddressController = TextEditingController();
  final TextEditingController _billingCountryController = TextEditingController();
  final TextEditingController _billingStreet2Controller = TextEditingController();
  
  // Shipping Address Controllers (only for editable fields)
  final TextEditingController _shippingZipController = TextEditingController();
  final TextEditingController _shippingAddressController = TextEditingController();
  final TextEditingController _shippingCountryController = TextEditingController();
  final TextEditingController _shippingStreet2Controller = TextEditingController();

  Future<bool> _willPopCallback() async {
    if (_tooltipController.isVisible) {
      await _tooltipController.hideTooltip();
      return false;
    }
    return true;
  }

  @override
  void initState() {
    super.initState();
    // Fetch enterprise verification status when widget initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(enterpriseVerificationProvider.notifier).fetchEnterpriseStatus();
    });
  }

  @override
  void dispose() {
    _tooltipController.dispose();
    _billingZipController.dispose();
    _billingAddressController.dispose();
    _billingCountryController.dispose();
    _billingStreet2Controller.dispose();
    _shippingZipController.dispose();
    _shippingAddressController.dispose();
    _shippingCountryController.dispose();
    _shippingStreet2Controller.dispose();
    super.dispose();
  }

  BillingShippingAddressModel _getBillingAddress() {
    return BillingShippingAddressModel(
      zip: _billingZipController.text,
      city: "Mumbai", // Static value
      state: "MH", // Static value
      address: _billingAddressController.text,
      country: _billingCountryController.text,
      street2: _billingStreet2Controller.text,
      stateCode: "27", // Static value
    );
  }

  BillingShippingAddressModel _getShippingAddress() {
    return BillingShippingAddressModel(
      zip: _shippingZipController.text,
      city: "Mumbai", // Static value
      state: "MH", // Static value
      address: _shippingAddressController.text,
      country: _shippingCountryController.text,
      street2: _shippingStreet2Controller.text,
      stateCode: "27", // Static value
    );
  }

  void _onAddressChanged() {
    final billingAddress = _getBillingAddress();
    final shippingAddress = _useSameAddress ? null : _getShippingAddress();
    widget.onAddressChanged?.call(billingAddress, shippingAddress);
  }

  void _onSameAddressChanged(bool? value) {
    setState(() {
      _useSameAddress = value ?? false;
      if (_useSameAddress) {
        // Copy billing address to shipping address (only editable fields)
        _shippingZipController.text = _billingZipController.text;
        _shippingAddressController.text = _billingAddressController.text;
        _shippingCountryController.text = _billingCountryController.text;
        _shippingStreet2Controller.text = _billingStreet2Controller.text;
      }
    });
    _onAddressChanged();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final verificationState = ref.watch(enterpriseVerificationProvider);
    
    // Listen to state changes and show snackbars
    ref.listen<EnterpriseVerificationState>(enterpriseVerificationProvider, (previous, next) {
      if (previous?.status != next.status) {
        if (next.status == EnterpriseVerificationStatus.pending && next.message != null) {
          context.showSuccessSnackbar(next.message!);
        } else if (next.status == EnterpriseVerificationStatus.error && next.message != null) {
          context.showErrorSnackbar(next.message!);
        }
      }
    });

    // Show loading indicator if refreshing
    if (verificationState.isLoading) {
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          color: const Color(0xffF2F2F2),
        ),
        child: SymmetricPadding(
          vertical: 24,
          horizontal: 16,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(
                  color: AppColors.primary,
                ),
                verticalSpaceSmall,
                Text(
                  'Refreshing verification status...',
                  style: appTextTheme.bodyMedium?.copyWith(
                    color: const Color(0xff6A6A6A),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return WillPopScope(
      onWillPop: _willPopCallback,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          color: const Color(0xffF2F2F2),
        ),
        child: SymmetricPadding(
          vertical: 24,
          horizontal: 16,
          child: verificationState.status == EnterpriseVerificationStatus.pending ?
          Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.orange.shade200),
        ),
        child: Row(
          children: [
            Icon(
              Icons.pending_actions,
              color: Colors.orange.shade600,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                verificationState.message ?? "Your enterprise request has been submitted and is under verification. We will let you know once the verification is done.",
                style: appTextTheme.bodyMedium?.copyWith(
                  color: Colors.orange.shade700,
                ),
              ),
            ),
          ],
        ),
      ):
      verificationState.status == EnterpriseVerificationStatus.verified ?
             Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.green.shade200),
        ),
        child: Row(
          children: [
            Icon(
              Icons.verified,
              color: Colors.green.shade600,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                verificationState.message ?? "Congratulations! Your enterprise has been verified successfully.",
                style: appTextTheme.bodyMedium?.copyWith(
                  color: Colors.green.shade700,
                ),
              ),
            ),
          ],
        ),
      )
      : verificationState.status == EnterpriseVerificationStatus.error ?
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.red.shade200),
          ),
          child: Row(
            children: [
              Icon(
                Icons.error_outline,
                color: Colors.red.shade600,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  verificationState.message ?? "Your verification request was rejected. Please contact support for more information.",
                  style: appTextTheme.bodyMedium?.copyWith(
                    color: Colors.red.shade700,
                  ),
                ),
              ),
            ],
          ),
        )
          :  Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    "Add business details to receive a GST invoice",
                    style: appTextTheme.titleSmall?.copyWith(
                      color: const Color(0xff6A6A6A),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                kIsWeb
                    ? GestureDetector(
                  onTap: () async {
                    await _tooltipController.showTooltip();
                  },
                  child: SuperTooltip(
                    controller: _tooltipController,
                    showBarrier: true,
                    barrierColor: Colors.transparent,
                    backgroundColor: const Color(0xFFEBEBEB),
                    popupDirection: TooltipDirection.down,
                    arrowLength: 20,
                    arrowBaseWidth: 40,
                    borderColor: Color(0xFFEBEBEB),
                    arrowTipDistance: 15,
                    borderRadius: 10,
                    hasShadow: false,
                    shadowColor: Color(0xFFEBEBEB),
                    shadowBlurRadius: 10,
                    content: Container(
                      width: 300,
                      child: RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.5,
                            color: Color(0xFF6A6A6A),
                            fontWeight: FontWeight.w400,
                          ),
                          children: [
                            const TextSpan(
                              text:
                              "Add your business details to receive a GST invoice for all your bookings. Not just that! Avail exclusive discounts by simply providing us with your MSME number. Know more ",
                            ),
                            TextSpan(
                              text: "here",
                              style: const TextStyle(
                                color: Color(0xFF61007D),
                                decoration: TextDecoration.underline,
                                decorationColor: Color(0xFF61007D),
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () async {
                                  print("Know more clicked");
                                  await _tooltipController
                                      .hideTooltip();
                                },
                            ),
                          ],
                        ),
                      ),
                    ),
                    child: const Icon(
                      Icons.info_outline_rounded,
                      color: Color(0xff6A6A6A),
                    ),
                  ),
                )
                    : const SizedBox.shrink(),

                Icon(
                  _isExpanded
                      ? Icons.remove_circle_outline_rounded
                      : Icons.add_circle_outline_rounded,
                  size: isMobile ? 24 : 32,
                  color: Colors.grey,
                ),
              ],
            ),
          ),
          verticalSpaceSmall,
          if (_isExpanded) ...[
            Form(
              key: _formKey,
              child: Column(
                children: [
                  kIsWeb
                      ? const SizedBox.shrink()
                      : RichText(
                    text: TextSpan(
                      text:
                      "Add your business details to receive a GST invoice for all your bookings. Not just that! Avail exclusive discounts by simply providing us with your MSME number. Know more ",
                      style: appTextTheme.headlineSmall?.copyWith(
                        color: const Color(0xff6A6A6A),
                      ),
                      children: [
                        TextSpan(
                          text: "here",
                          style: appTextTheme.headlineSmall?.copyWith(
                            color: AppColors.primary,
                            decoration: TextDecoration.underline,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () {
                              print("Redirect to GST details page");
                            },
                        ),
                      ],
                    ),
                  ),
                  verticalSpaceMedium,
                  kIsWeb
                      ? Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: LabeledWidget(
                              label: "Business name",
                              child: TextField(
                                style: appTextTheme.labelMedium?.copyWith(
                                    color: AppColors.secondary,
                                    fontSize: isMobile ? 16 : 18),
                                controller: widget.businessNameController,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(8)),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(8)),
                                    borderSide: BorderSide(
                                        color: Color(0xffCACACA)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(8)),
                                    borderSide: BorderSide(
                                        color: Color(0xffCACACA)),
                                  ),
                                ),
                                // decoration: const InputDecoration(
                                //   border: OutlineInputBorder(
                                //     borderRadius: BorderRadius.all(
                                //         Radius.circular(8)),
                                //   ),
                                //   contentPadding: EdgeInsets.symmetric(
                                //       horizontal: 16, vertical: 12),
                                // ),
                              ),
                            ),
                          ),
                          isMobile
                              ? horizontalSpaceSmall
                              : horizontalSpaceRegular,
                          Expanded(
                            child: LabeledWidget(
                              label: "Business contact number",
                              child: TextField(
                                style: appTextTheme.labelMedium?.copyWith(
                                    color: AppColors.secondary,
                                    fontSize: isMobile ? 16 : 18),
                                controller: widget.businessPhoneController,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(8)),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(8)),
                                    borderSide: BorderSide(
                                        color: Color(0xffCACACA)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(8)),
                                    borderSide: BorderSide(
                                        color: Color(0xffCACACA)),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      isMobile ? verticalSpaceSmall : verticalSpaceMedium,
                      Row(
                        children: [
                          Expanded(
                            child: LabeledWidget(
                              label: "GST number",
                              child: TextField(
                                style: appTextTheme.labelMedium?.copyWith(
                                    color: AppColors.secondary,
                                    fontSize: isMobile ? 16 : 18),
                                controller: widget.gstNumberController,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(8)),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(8)),
                                    borderSide: BorderSide(
                                        color: Color(0xffCACACA)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.all(
                                        Radius.circular(8)),
                                    borderSide: BorderSide(
                                        color: Color(0xffCACACA)),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          isMobile
                              ? horizontalSpaceSmall
                              : horizontalSpaceRegular,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                RichText(
                                  text: TextSpan(
                                    text: "MSME Number ",
                                    style:
                                    appTextTheme.displaySmall?.copyWith(
                                      color: const Color(0xff6A6A6A),
                                    ),
                                    children: [
                                      TextSpan(
                                        text:
                                        "(Avail exclusive discounts for your MSME)",
                                        style: appTextTheme.displaySmall
                                            ?.copyWith(
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                verticalSpaceSmall,
                                TextField(
                                  style: appTextTheme.labelMedium?.copyWith(
                                      color: AppColors.secondary,
                                      fontSize: isMobile ? 16 : 18),
                                  controller: widget.msmeNumberController,
                                  decoration: const InputDecoration(
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.all(
                                          Radius.circular(8)),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.all(
                                          Radius.circular(8)),
                                      borderSide: BorderSide(
                                          color: Color(0xffCACACA)),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.all(
                                          Radius.circular(8)),
                                      borderSide: BorderSide(
                                          color: Color(0xffCACACA)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        ],
                      )
                    ],
                  )
                      : Column(
                    children: [
                      LabeledWidget(
                        label: "Business name",
                        child: TextField(
                          style: appTextTheme.labelMedium?.copyWith(
                              color: AppColors.secondary,
                              fontSize: isMobile ? 16 : 18),
                          controller: widget.businessNameController,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.all(Radius.circular(8)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.all(Radius.circular(8)),
                              borderSide:
                              BorderSide(color: Color(0xffCACACA)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.all(Radius.circular(8)),
                              borderSide:
                              BorderSide(color: Color(0xffCACACA)),
                            ),
                          ),
                        ),
                      ),
                      verticalSpaceRegular,
                      LabeledWidget(
                        label: "Business contact number",
                        child: TextField(
                          style: appTextTheme.labelMedium?.copyWith(
                              color: AppColors.secondary,
                              fontSize: isMobile ? 16 : 18),
                          controller: widget.businessPhoneController,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.all(Radius.circular(8)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.all(Radius.circular(8)),
                              borderSide:
                              BorderSide(color: Color(0xffCACACA)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.all(Radius.circular(8)),
                              borderSide:
                              BorderSide(color: Color(0xffCACACA)),
                            ),
                          ),
                        ),
                      ),
                      verticalSpaceRegular,
                      LabeledWidget(
                        label: "GST number",
                        child: TextField(
                          style: appTextTheme.labelMedium?.copyWith(
                              color: AppColors.secondary,
                              fontSize: isMobile ? 16 : 18),
                          controller: widget.gstNumberController,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.all(Radius.circular(8)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.all(Radius.circular(8)),
                              borderSide:
                              BorderSide(color: Color(0xffCACACA)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius:
                              BorderRadius.all(Radius.circular(8)),
                              borderSide:
                              BorderSide(color: Color(0xffCACACA)),
                            ),
                          ),
                        ),
                      ),
                      verticalSpaceRegular,
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RichText(
                            text: TextSpan(
                              text: "MSME Number ",
                              style: appTextTheme.displaySmall?.copyWith(
                                color: const Color(0xff6A6A6A),
                              ),
                              children: [
                                TextSpan(
                                  text:
                                  "(Avail exclusive discounts for your MSME)",
                                  style:
                                  appTextTheme.displaySmall?.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          verticalSpaceSmall,
                          TextField(
                            style: appTextTheme.labelMedium?.copyWith(
                                color: AppColors.secondary,
                                fontSize: isMobile ? 16 : 18),
                            controller: widget.msmeNumberController,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.all(Radius.circular(8)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.all(Radius.circular(8)),
                                borderSide:
                                BorderSide(color: Color(0xffCACACA)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.all(Radius.circular(8)),
                                borderSide:
                                BorderSide(color: Color(0xffCACACA)),
                              ),
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                  verticalSpaceMedium,
                  AddressFormWidget(
                    title: "Billing Address",
                    addressController: _billingAddressController,
                    street2Controller: _billingStreet2Controller,
                    zipController: _billingZipController,
                    countryController: _billingCountryController,
                    onChanged: _onAddressChanged,
                  ),
                  verticalSpaceMedium,
                  // Same Address Checkbox
                  Row(
                    children: [
                      Checkbox(
                        value: _useSameAddress,
                        onChanged: _onSameAddressChanged,
                        activeColor: AppColors.primary,
                      ),
                      Expanded(
                        child: Text(
                          "Use same address for shipping",
                          style: appTextTheme.titleSmall?.copyWith(
                            color: const Color(0xff6A6A6A),
                          ),
                        ),
                      ),
                    ],
                  ),
                  verticalSpaceMedium,
                  if (!_useSameAddress)
                    AddressFormWidget(
                      title: "Shipping Address",
                      addressController: _shippingAddressController,
                      street2Controller: _shippingStreet2Controller,
                      zipController: _shippingZipController,
                      countryController: _shippingCountryController,
                      onChanged: _onAddressChanged,
                    ),
                ],
              ),
            ),
            verticalSpaceMedium,
            // Submit Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: verificationState.isLoading ? null : _submitEnterpriseVerification,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: verificationState.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        "Submit for Verification",
                        style: appTextTheme.bodyMedium,
                      ),
              ),
            ),
            verticalSpaceSmall,
          ],
        ],
      )
        ),
      ),
    );
  }

  void _submitEnterpriseVerification() {
    // Validate form
    if (_formKey.currentState!.validate()) {
      final billingAddress = _getBillingAddress();
      final shippingAddress = _useSameAddress ? null : _getShippingAddress();
      // Submit the verification using the provider
      ref.read(enterpriseVerificationProvider.notifier).submitEnterpriseVerification(
        businessName: widget.businessNameController.text,
        businessContactNumber: widget.businessPhoneController.text,
        gstNumber: widget.gstNumberController.text,
        msmeNumber: widget.msmeNumberController.text,
        billingAddress: billingAddress,
        shippingAddress: shippingAddress,
      );
    }
  }
}
