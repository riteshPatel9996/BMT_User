import 'dart:developer';

import 'package:bookmytask/core/utility/app_loader.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/carpentry/carpentry_enquiry_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/chef_a_home/chef_a_home_enquiry_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/delivery_parcel/deliver_parcel_enquiry_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/electrical/electrical_enquiry_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/gardening/gardening_enquiry_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/hd_cleaning/hd_cleaning_enquiry_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/plumbing/plumbing_enquiry_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/signage_maintenance/signage_maintenance_enquiry_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_repository.dart';
import 'package:bookmytask/feature/enquiry/service_enquiry_request.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';

Future<void> enquireNow(
  BuildContext context,
  WidgetRef ref, {
  required int serviceId,
  required String serviceName,
  required String serviceDescription,
  required int flowId,
}) async {
  if (flowId == 10) {
    final enquiryRepository = ref.read(enquiryRepositoryProvider);
    final appLoader = AppLoader();
    appLoader.show(context, message: 'Submitting enquiry...');
    final submitted =
        await enquiryRepository.submitEnquiry(ServiceEnquiryRequest(
      serviceId: serviceId,
      flowId: flowId,
      enquiryData: [],
    ));
    appLoader.hide();

    submitted.fold(
      (failure) =>
          context.showErrorSnackbar(failure.message ?? 'Something went wrong'),
      (success) {
        context.showSuccessSnackbar('Enquiry submitted successfully');
      },
    );
    return;
  }

  final isTablet = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
  final isMobile = ResponsiveBreakpoints.of(context).smallerThan(MOBILE);

  final showAsBottomSheet = isMobile || isTablet;

  if (kIsWeb && !showAsBottomSheet) {
    // Large screen web → show dialog
    await showDialog(
      context: context,
      builder: (context) {
        return CommonWebModalSheet(
          child: IntrinsicHeight(
            child: IntrinsicWidth(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _EnquiryWidget(
                  serviceId: serviceId,
                  serviceName: serviceName,
                  serviceDescription: serviceDescription,
                  flowId: flowId,
                ),
              ),
            ),
          ),
        );
      },
    );
    return;
  }

  // Mobile web, mobile app, or tablet → show bottom sheet
  if (context.mounted) {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      builder: (context) {
        return CommonBottomSheet(
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: _EnquiryWidget(
              key: ValueKey('enquiry-widget-$serviceId'),
              serviceId: serviceId,
              serviceName: serviceName,
              serviceDescription: serviceDescription,
              flowId: flowId,
            ),
          ),
        );
      },
    );
  }
}

/// Flow ID to enquiry steps mapping
/// 1. Small Parcel delivery enquiry flow
/// 2. Big Parcel delivery enquiry flow
/// 3. Confidential delivery enquiry flow
/// 4. Signage Maintenance enquiry flow
/// 5. Carpentry enquiry flow
/// 6. Plumbing enquiry flow
/// 7. Electrical enquiry flow
/// 8. Gardening enquiry flow
/// 9. Chef at Home enquiry flow - (Rock the party)
/// 10. Chef at Home enquiry flow - (Monthly)
/// 11. HD Cleaning enquiry flow

class _EnquiryWidget extends HookWidget {
  const _EnquiryWidget({
    super.key,
    required this.serviceId,
    required this.serviceName,
    required this.serviceDescription,
    required this.flowId,
  });

  final int serviceId;
  final int flowId;
  final String serviceName;
  final String serviceDescription;
  @override
  Widget build(BuildContext context) {
    final serviceEnquiryRequest = useState<ServiceEnquiryRequest>(
      ServiceEnquiryRequest(
        serviceId: serviceId,
        flowId: flowId,
        enquiryData: [],
      ),
    );
    return Consumer(
      builder: (context, ref, child) {
        switch (flowId) {
          case (1 || 2 || 3):
            return DeliverParcelEnquiryForm(
              flowId: flowId,
              serviceName: serviceName,
              serviceDescription: serviceDescription,
              onFlowStepCompleted:
                  (List<EnquiryData> flowSteps, bool isTheLastStep) async {
                serviceEnquiryRequest.value =
                    serviceEnquiryRequest.value.addEnquiryData(flowSteps);
                log('Service enquiry request - ${serviceEnquiryRequest.value}');
                if (isTheLastStep) {
                  await _submitEnquiryRequest(
                    ref,
                    context,
                    serviceEnquiryRequest,
                  );
                }
              },
            );
          case (4):
            return SignageMaintenanceEnquiryForm(
              flowId: flowId,
              serviceName: serviceName,
              serviceDescription: serviceDescription,
              onFlowStepCompleted:
                  (List<EnquiryData> flowSteps, bool isTheLastStep) async {
                serviceEnquiryRequest.value =
                    serviceEnquiryRequest.value.addEnquiryData(flowSteps);
                if (isTheLastStep) {
                  await _submitEnquiryRequest(
                    ref,
                    context,
                    serviceEnquiryRequest,
                  );
                }
              },
            );
          case (5):
            return CarpentryEnquiryForm(
              serviceName: serviceName,
              serviceDescription: serviceDescription,
              onFlowStepCompleted:
                  (List<EnquiryData> flowSteps, bool isTheLastStep) async {
                serviceEnquiryRequest.value =
                    serviceEnquiryRequest.value.addEnquiryData(flowSteps);
                if (isTheLastStep) {
                  await _submitEnquiryRequest(
                    ref,
                    context,
                    serviceEnquiryRequest,
                  );
                }
              },
            );
          case (6):
            return PlumbingEnquiryForm(
              serviceName: serviceName,
              serviceDescription: serviceDescription,
              onFlowStepCompleted:
                  (List<EnquiryData> flowSteps, bool isTheLastStep) async {
                serviceEnquiryRequest.value =
                    serviceEnquiryRequest.value.addEnquiryData(flowSteps);
                if (isTheLastStep) {
                  await _submitEnquiryRequest(
                    ref,
                    context,
                    serviceEnquiryRequest,
                  );
                }
              },
            );
          case (7):
            return ElectricalEnquiryForm(
              serviceName: serviceName,
              serviceDescription: serviceDescription,
              onFlowStepCompleted:
                  (List<EnquiryData> flowSteps, bool isTheLastStep) async {
                serviceEnquiryRequest.value =
                    serviceEnquiryRequest.value.addEnquiryData(flowSteps);

                if (isTheLastStep) {
                  await _submitEnquiryRequest(
                    ref,
                    context,
                    serviceEnquiryRequest,
                  );
                }
              },
            );
          case (8):
            return GardeningEnquiryForm(
              serviceName: serviceName,
              serviceDescription: serviceDescription,
              onFlowStepCompleted:
                  (List<EnquiryData> flowSteps, bool isTheLastStep) {
                serviceEnquiryRequest.value =
                    serviceEnquiryRequest.value.addEnquiryData(flowSteps);
                if (isTheLastStep) {
                  _submitEnquiryRequest(ref, context, serviceEnquiryRequest);
                }
              },
            );
          case (9):
            return ChefAHomeEnquiryForm(
              serviceName: serviceName,
              serviceDescription: serviceDescription,
              onFlowStepCompleted:
                  (List<EnquiryData> flowSteps, bool isTheLastStep) {
                serviceEnquiryRequest.value =
                    serviceEnquiryRequest.value.addEnquiryData(flowSteps);
                if (isTheLastStep) {
                  _submitEnquiryRequest(ref, context, serviceEnquiryRequest);
                }
              },
            );
          case (11):
            return HdCleaningEnquiryForm(
              serviceName: serviceName,
              serviceDescription: serviceDescription,
              onFlowStepCompleted:
                  (List<EnquiryData> flowSteps, bool isTheLastStep) {
                serviceEnquiryRequest.value =
                    serviceEnquiryRequest.value.addEnquiryData(flowSteps);
                if (isTheLastStep) {
                  _submitEnquiryRequest(ref, context, serviceEnquiryRequest);
                }
              },
            );
          default:
            return const SizedBox(
              child: Center(
                child: Text('Enquiry form not found'),
              ),
            );
        }
      },
    );
  }

  Future<void> _submitEnquiryRequest(WidgetRef ref, BuildContext context,
      ValueNotifier<ServiceEnquiryRequest> serviceEnquiryRequest) async {
    final enquiryRepository = ref.read(enquiryRepositoryProvider);
    final appLoader = AppLoader();
    final files = serviceEnquiryRequest.value.enquiryData
        .where((element) => element.containsFile)
        .toList();
    bool fileUploadFailed = false;
    if (files.isNotEmpty) {
      for (var index = 0; index < files.length; index++) {
        final file = files[index];
        if (context.mounted) {
          appLoader.show(context,
              message: 'Uploading ${index + 1} of ${files.length} file(s)...');
          final fileBytes = await file.xFile?.readAsBytes();
          final fileUpload = await ref
              .read(enquiryRepositoryProvider)
              .uploadEnquiryMedia(
                  fileBytes ?? Uint8List(0), file.filePath ?? '');
          appLoader.hide();
          if (context.mounted) {
            if (fileUpload.isLeft()) {
              context.showErrorSnackbar('Failed to upload file');
              fileUploadFailed = true;
              break;
            } else {
              context.showSuccessSnackbar('File uploaded successfully');
            }
          }
        }
      }
    }
    if (context.mounted && !fileUploadFailed) {
      appLoader.show(context, message: 'Submitting enquiry...');
      final submitted =
          await enquiryRepository.submitEnquiry(serviceEnquiryRequest.value);
      appLoader.hide();

      submitted.fold(
        (failure) => context
            .showErrorSnackbar(failure.message ?? 'Something went wrong'),
        (success) {
          context.showSuccessSnackbar('Enquiry submitted successfully');

          Navigator.of(context).pop();
        },
      );
    }
  }
}
