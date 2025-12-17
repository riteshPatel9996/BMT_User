import 'package:bookmytask/core/provider/supbase_provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/utility/media_picker_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_footer.dart';
import 'package:bookmytask/feature/enquiry/service_enquiry_request.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:uuid/uuid.dart';

class UploadMediaForm extends HookWidget {
  const UploadMediaForm({
    super.key,
    required this.selectedMedia,
    required this.onProceed,
    required this.totalSteps,
    required this.currentStep,
    required this.title,
  });

  final String title;
  final ValueNotifier<EnquiryData?> selectedMedia;
  final Function(XFile) onProceed;
  final int totalSteps;
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final selectedFile = useState<XFile?>(null);
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xfff2f2f2).withOpacity(0.5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: appTextTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontSize: kIsWeb ? 22 : 22.sp,
                ),
                maxLines: 5,
              ),
              verticalSpaceSmall,
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                  border: Border.all(color: const Color(0xffCACACA)),
                ),
                child: selectedFile.value == null
                    ? InkWell(
                        onTap: () async {
                          final file = await MediaPickerUtility.pickMedia(
                            context,
                            type: FileType.custom,
                            allowedExtensions: [
                              'jpg',
                              'jpeg',
                              'png',
                              'gif',
                              'heic',
                              'pdf',
                              'dwg'
                            ],
                          );

                          if (file != null) {
                            selectedFile.value = file;
                          }
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Icon(
                              Icons.upload,
                              color: AppColors.primary,
                            ),
                            horizontalSpaceSmall,
                            Expanded(
                              child: Text(
                                'Upload JPG / PDF / AutoCad file',
                                style: appTextTheme.bodyMedium?.copyWith(
                                    color: AppColors.primary, fontSize: kIsWeb ? 16 : 16.sp),
                                maxLines: 2,
                              ),
                            ),
                          ],
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Icon(
                            Icons.check_circle,
                            color: AppColors.primary,
                          ),
                          horizontalSpaceSmall,
                          Expanded(
                            child: Text(
                              selectedFile.value?.name ??
                                  selectedFile.value?.path ??
                                  'Uploaded file',
                              style: appTextTheme.bodyMedium?.copyWith(
                                  color: AppColors.primary, fontSize: kIsWeb ? 16 : 16.sp),
                              maxLines: 2,
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
        verticalSpaceRegular,
        Consumer(
          builder: (context, ref, child) {
            return EnquiryFormFooter(
              totalSteps: totalSteps,
              currentStep: currentStep,
              onProceed: selectedFile.value == null
                  ? null
                  : () {
                      selectedMedia.value = EnquiryData(
                        type: EnquiryDataType.file,
                        title: title,
                        xFile: selectedFile.value,
                        fileMimeType: selectedFile.value!.mimeType,
                        filePath:
                            '${ref.read(supabaseAuthProvider).currentUser?.id}/${const Uuid().v4()}${path.extension(selectedFile.value!.path)}',
                      );
                      onProceed(selectedFile.value!);
                    },
            );
          },
        ),
        verticalSpaceRegular,
      ],
    );
  }
}
