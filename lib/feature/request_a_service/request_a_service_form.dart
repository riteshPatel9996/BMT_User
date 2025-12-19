// import 'dart:developer';
//
// import 'package:bookmytask/core/extensions/list.dart';
// import 'package:bookmytask/core/provider/supbase_provider.dart';
// import 'package:bookmytask/core/theme/app_colors.dart';
// import 'package:bookmytask/core/theme/text_theme.dart';
// import 'package:bookmytask/core/utility/app_loader.dart';
// import 'package:bookmytask/core/utility/app_utiles.dart';
// import 'package:bookmytask/core/utility/design_utility.dart';
// import 'package:bookmytask/core/widgets/common_model_sheet.dart';
// import 'package:bookmytask/feature/home/models/category.dart';
// import 'package:bookmytask/feature/home/providers/categories_provider.dart';
// import 'package:bookmytask/feature/request_a_service/service_request_model.dart';
// import 'package:bookmytask/feature/request_a_service/service_request_repository.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_hooks/flutter_hooks.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:responsive_framework/responsive_framework.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
//
// Future<void> requestAService(
//   BuildContext context,
// ) async {
//   final isTablet = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
//   final isMobile = ResponsiveBreakpoints.of(context).smallerThan(MOBILE);
//
//   final showAsBottomSheet = isMobile || isTablet;
//
//   if (kIsWeb && !showAsBottomSheet) {
//     // Large screen web → show dialog
//     await showDialog(
//       context: context,
//       builder: (context) {
//         return const CommonWebModalSheet(
//           child: IntrinsicHeight(
//             child: IntrinsicWidth(
//               child: Padding(
//                 padding: EdgeInsets.all(16),
//                 child: RequestAServiceForm(),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//     return;
//   }
//
//   // Mobile web, mobile app, or tablet → show bottom sheet
//   if (context.mounted) {
//     await showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       constraints: BoxConstraints(
//         maxHeight: MediaQuery.of(context).size.height * 0.9,
//       ),
//       builder: (context) {
//         return const CommonBottomSheet(
//           child: RequestAServiceForm(),
//         );
//       },
//     );
//   }
// }
//
// class RequestAServiceForm extends HookWidget {
//   const RequestAServiceForm({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final scrollController = useScrollController();
//     final isTablet = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
//     final isMobile = ResponsiveBreakpoints.of(context).smallerThan(MOBILE);
//
//     final withoutExpanded = isMobile || isTablet;
//     return Container(
//       decoration: const BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       width: double.infinity,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           (kIsWeb && !withoutExpanded)
//               ? Flexible(
//                   child: _FormHeaderContent(
//                     scrollController: scrollController,
//                     child: const _FormBody(
//                       key: ValueKey('web-form_body'),
//                     ),
//                   ),
//                 )
//               : _FormHeaderContent(
//                   scrollController: scrollController,
//                   child: const _FormBody(
//                     key: ValueKey('mobile-form-body'),
//                   ),
//                 ),
//         ],
//       ),
//     );
//   }
// }
//
// class _FormHeaderContent extends StatelessWidget {
//   const _FormHeaderContent({
//     super.key,
//     required this.scrollController,
//     required this.child,
//   });
//
//   final ScrollController scrollController;
//   final Widget child;
//
//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//       controller: scrollController,
//       child: Padding(
//         padding: EdgeInsets.only(
//           bottom: MediaQuery.of(context).viewInsets.bottom,
//         ),
//         child: ConstrainedBox(
//           constraints: BoxConstraints(
//             minHeight: MediaQuery.of(context).size.height * 0.3,
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               verticalSpaceSmall,
//               Text(
//                 'Request a service',
//                 style: appTextTheme.titleMedium
//                     ?.copyWith(color: AppColors.secondary, fontSize: kIsWeb ? 22 : 22.sp),
//               ),
//               verticalSpaceMoreThanRegular,
//               Text(
//                 'Tell us more about the service that you would like',
//                 style: appTextTheme.bodySmall?.copyWith(
//                   color: AppColors.secondary,
//                   fontSize: kIsWeb ? 12 : 12.sp,
//                 ),
//               ),
//               verticalSpaceMoreThanRegular,
//               child,
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _FormBody extends HookWidget {
//   const _FormBody({
//     super.key,
//   });
//
//   static final _formKey = GlobalKey<FormState>();
//
//   @override
//   Widget build(BuildContext context) {
//     final serviceNameController = useTextEditingController();
//     final serviceDescriptionController = useTextEditingController();
//     final categoryNameController = useTextEditingController();
//     final selectedCategory = useState<CategoryModel?>(null);
//     return Consumer(builder: (context, ref, child) {
//       final categoriesAsync = ref.watch(categoriesProvider);
//       return categoriesAsync.when(
//         data: (data) {
//           final categoriesData = [
//             ...data,
//             CategoryModel(
//               id: -1,
//               name: 'Other',
//               description: 'Other',
//               createdAt: DateTime.now(),
//               softDelete: false,
//               // iconSvg: Icons.category,
//               updatedAt: DateTime.now(),
//             ),
//           ];
//           return Form(
//             key: _formKey,
//             child: Column(
//               children: [
//                 DropdownButtonFormField(
//                   value: selectedCategory.value?.id,
//                   decoration: InputDecoration(
//                     labelText: 'Category',
//                     hintText: 'Select a category',
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(6),
//                     ),
//                     focusedBorder: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(6),
//                       borderSide: const BorderSide(color: AppColors.primary),
//                     ),
//                     enabledBorder: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(6),
//                     ),
//                   ),
//                   items: categoriesData
//                       .map(
//                         (e) => DropdownMenuItem(
//                           value: e.id,
//                           child: Text(e.name),
//                         ),
//                       )
//                       .toList(),
//                   onChanged: (value) {
//                     selectedCategory.value =
//                         categoriesData.firstWhereOrNull((e) => e.id == value);
//                     log('selectedCategory: ${selectedCategory.value?.name}');
//                   },
//                 ),
//                 if (selectedCategory.value?.id == -1) ...[
//                   verticalSpaceLessThanRegular,
//                   TextFormField(
//                     controller: categoryNameController,
//                     decoration: InputDecoration(
//                       labelText: 'Category Name',
//                       hintText: 'e.g. Pet cleaning',
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(6),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(6),
//                         borderSide: const BorderSide(color: AppColors.primary),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(6),
//                       ),
//                     ),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Category is required';
//                       }
//                       return null;
//                     },
//                   )
//                 ],
//                 verticalSpaceLessThanRegular,
//                 TextFormField(
//                   controller: serviceNameController,
//                   decoration: InputDecoration(
//                     labelText: 'Service Name',
//                     hintText: 'e.g. Pet cleaning',
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(6),
//                     ),
//                     focusedBorder: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(6),
//                       borderSide: const BorderSide(color: AppColors.primary),
//                     ),
//                     enabledBorder: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(6),
//                     ),
//                   ),
//                   validator: (value) {
//                     if (value == null || value.isEmpty) {
//                       return 'Service name is required';
//                     }
//                     return null;
//                   },
//                 ),
//                 verticalSpaceLessThanRegular,
//                 TextFormField(
//                   controller: serviceDescriptionController,
//                   maxLines: 5,
//                   decoration: InputDecoration(
//                     labelText: 'Service Description',
//                     hintText: 'Tell us a bit more about this service',
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(6),
//                     ),
//                     focusedBorder: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(6),
//                       borderSide: const BorderSide(color: AppColors.primary),
//                     ),
//                     enabledBorder: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(6),
//                     ),
//                   ),
//                   validator: (value) {
//                     if (value == null || value.isEmpty) {
//                       return 'Service description is required';
//                     }
//                     return null;
//                   },
//                 ),
//                 verticalSpaceLessThanRegular,
//                 SizedBox(
//                   width: double.infinity,
//                   child: ElevatedButton(
//                     onPressed: () {
//                       if (_formKey.currentState?.validate() ?? false) {
//                         submit(
//                           ServiceRequestModel(
//                             categoryId: selectedCategory.value?.id == -1
//                                 ? null
//                                 : selectedCategory.value?.id,
//                             requestedCategoryName: categoryNameController.text,
//                             requestedServiceName: serviceNameController.text,
//                             requestedServiceDescription:
//                                 serviceDescriptionController.text,
//                             userId:
//                                 ref.read(supabaseAuthProvider).currentUser?.id,
//                           ),
//                           context,
//                           ref,
//                         );
//                       }
//                     },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: AppColors.primary,
//                       padding: const EdgeInsets.symmetric(vertical: 16),
//                     ),
//                     child: Text(
//                       'Submit',
//                       style: appTextTheme.bodyMedium?.copyWith(
//                         color: Colors.white,
//                         fontSize: kIsWeb ? 24 : 18,
//                         fontWeight: kIsWeb ? FontWeight.w400 : FontWeight.w500,
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           );
//         },
//         error: (error, stackTrace) => Text('Error: $error'),
//         loading: () => const Center(
//           child: CircularProgressIndicator(),
//         ),
//       );
//     });
//   }
//
//   Future<void> submit(ServiceRequestModel serviceRequest, BuildContext context,
//       WidgetRef ref) async {
//     final AppLoader appLoader = AppLoader();
//     try {
//       appLoader.show(context);
//       await ref
//           .read(serviceRequestRepositoryProvider)
//           .createServiceRequest(serviceRequest);
//       appLoader.hide();
//       if (context.mounted) {
//         context.showSuccessSnackbar('Service request submitted successfully');
//         Navigator.pop(context);
//       }
//     } catch (e) {
//       log('Error submitting service request: $e');
//       appLoader.hide();
//       if (context.mounted) {
//         context.showErrorSnackbar('Error submitting service request');
//       }
//     }
//   }
// }
