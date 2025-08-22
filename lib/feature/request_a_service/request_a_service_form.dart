import 'package:bookmytask/core/provider/supbase_provider.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/home/models/category.dart';
import 'package:bookmytask/feature/home/providers/categories_provider.dart';
import 'package:bookmytask/feature/request_a_service/service_request_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';

Future<void> requestAService(
  BuildContext context,
) async {
  final isTablet = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
  final isMobile = ResponsiveBreakpoints.of(context).smallerThan(MOBILE);

  final showAsBottomSheet = isMobile || isTablet;

  if (kIsWeb && !showAsBottomSheet) {
    // Large screen web → show dialog
    await showDialog(
      context: context,
      builder: (context) {
        return const CommonWebModalSheet(
          child: IntrinsicHeight(
            child: IntrinsicWidth(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: RequestAServiceForm(),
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
        return const CommonBottomSheet(
          child: RequestAServiceForm(),
        );
      },
    );
  }
}

class RequestAServiceForm extends HookWidget {
  const RequestAServiceForm({super.key});

  @override
  Widget build(BuildContext context) {
    final scrollController = useScrollController();
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(MOBILE);

    final withoutExpanded = isMobile || isTablet;
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          (kIsWeb && !withoutExpanded)
              ? Flexible(
                  child: _FormHeaderContent(
                    scrollController: scrollController,
                    child: _FormBody(
                      key: const ValueKey('web-form_body'),
                      onSubmit: submit,
                    ),
                  ),
                )
              : _FormHeaderContent(
                  scrollController: scrollController,
                  child: _FormBody(
                    key: const ValueKey('mobile-form-body'),
                    onSubmit: submit,
                  ),
                ),
        ],
      ),
    );
  }

  Future<void> submit(ServiceRequestModel serviceRequest) async {}
}

class _FormHeaderContent extends StatelessWidget {
  const _FormHeaderContent({
    super.key,
    required this.scrollController,
    required this.child,
  });

  final ScrollController scrollController;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: scrollController,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          verticalSpaceSmall,
          Text(
            'Request a service',
            style: appTextTheme.titleMedium
                ?.copyWith(color: AppColors.secondary, fontSize: 22),
          ),
          verticalSpaceMoreThanRegular,
          Text(
            'Tell us more about the service that you would like',
            style: appTextTheme.bodySmall?.copyWith(
              color: AppColors.secondary,
              fontSize: 12,
            ),
          ),
          verticalSpaceMoreThanRegular,
          child,
        ],
      ),
    );
  }
}

class _FormBody extends HookWidget {
  const _FormBody({
    super.key,
    required this.onSubmit,
  });

  final Function(ServiceRequestModel) onSubmit;

  static final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final serviceNameController = useTextEditingController();
    final serviceDescriptionController = useTextEditingController();
    final categoryNameController = useTextEditingController();
    final selectedCategory = useState<CategoryModel?>(null);
    return Consumer(builder: (context, ref, child) {
      final categoriesAsync = ref.watch(categoriesProvider);
      return categoriesAsync.when(
        data: (data) {
          final categoriesData = [
            ...data,
            CategoryModel(
              id: -1,
              name: 'Other',
              description: 'Other',
              createdAt: DateTime.now(),
              softDelete: false,
            ),
          ];
          return Form(
            key: _formKey,
            child: Column(
              children: [
                DropdownButtonFormField(
                  value: selectedCategory.value,
                  decoration: InputDecoration(
                    labelText: 'Category',
                    hintText: 'Select a category',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  items: categoriesData
                      .map(
                        (e) => DropdownMenuItem(
                          value: e,
                          child: Text(e.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    selectedCategory.value = value;
                  },
                ),
                if (selectedCategory.value?.id == -1) ...[
                  verticalSpaceLessThanRegular,
                  TextFormField(
                    controller: categoryNameController,
                    decoration: InputDecoration(
                      labelText: 'Category Name',
                      hintText: 'e.g. Pet cleaning',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: AppColors.primary),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Category is required';
                      }
                      return null;
                    },
                  )
                ],
                verticalSpaceLessThanRegular,
                TextFormField(
                  controller: serviceNameController,
                  decoration: InputDecoration(
                    labelText: 'Service Name',
                    hintText: 'e.g. Pet cleaning',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Service name is required';
                    }
                    return null;
                  },
                ),
                verticalSpaceLessThanRegular,
                TextFormField(
                  controller: serviceDescriptionController,
                  maxLines: 5,
                  decoration: InputDecoration(
                    labelText: 'Service Description',
                    hintText: 'Tell us a bit more about this service',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Service description is required';
                    }
                    return null;
                  },
                ),
                verticalSpaceLessThanRegular,
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState?.validate() ?? false) {
                        onSubmit(
                          ServiceRequestModel(
                            categoryId: selectedCategory.value?.id,
                            requestedCategoryName: categoryNameController.text,
                            requestedServiceName: serviceNameController.text,
                            requestedServiceDescription:
                                serviceDescriptionController.text,
                            userId:
                                ref.read(supabaseAuthProvider).currentUser?.id,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      'Submit',
                      style: appTextTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                        fontSize: kIsWeb ? 24 : 18,
                        fontWeight: kIsWeb ? FontWeight.w400 : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        error: (error, stackTrace) => Text('Error: $error'),
        loading: () => const CircularProgressIndicator(),
      );
    });
  }
}
