import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/providers/categories_provider.dart';
import 'package:bookmytask/feature/profile/screens/sub_screens/book_package_services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SelectCategorySheet extends StatelessWidget {
  const SelectCategorySheet({
    required this.categoriesId,
    required this.packageBookingId,
    required this.packageId,
    super.key,
  });
  final List<int> categoriesId;
  final int packageBookingId;
  final int packageId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.5,
        maxChildSize: 0.94,
        snap: true,
        snapSizes: const [0.5, 0.94],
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
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
              SelectCategoryDetails(
                categoriesId: categoriesId,
                scrollController: scrollController,
                packageBookingId: packageBookingId,
                packageId: packageId,
              ),
            ],
          );
        },
      ),
    );
  }
}

class SelectCategoryDetails extends ConsumerStatefulWidget {
  const SelectCategoryDetails(
      {required this.scrollController,
        required this.categoriesId,
        required this.packageBookingId,
        required this.packageId,
        super.key});
  final List<int> categoriesId;
  final ScrollController scrollController;
  final int packageBookingId;
  final int packageId;

  @override
  ConsumerState<SelectCategoryDetails> createState() =>
      _SelectCategoryDetailsState();
}

class _SelectCategoryDetailsState
    extends ConsumerState<SelectCategoryDetails> {

  @override
  Widget build(BuildContext context) {
    final categories =
    ref.watch(getSelectedCategoriesProvider(widget.categoriesId));

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Choose a Category",
              style: appTextTheme.titleMedium,
            ),
            verticalSpaceMedium,
            Expanded(
              child: categories.when(
                data: (categoryList) {
                  if (categoryList.isEmpty) {
                    return Center(
                      child: Text(
                        'No categories available',
                        style: appTextTheme.labelMedium
                            ?.copyWith(color: AppColors.primary),
                      ),
                    );
                  }
                  return ListView.builder(
                    controller: widget.scrollController,
                    itemCount: categoryList.length,
                    itemBuilder: (context, index) {
                      final category = categoryList[index];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CategoryServiceListScreen(
                                  packageBookingId: widget.packageBookingId,
                                  categoryId: category.id,
                                  packageId: widget.packageId,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: Colors.white,
                              border: Border.all(
                                width: 1,
                                color: const Color(0xffCACACA),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 16.0,
                                horizontal: 16,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Icon(
                                    category.icon,
                                    color: AppColors.secondary,
                                    size: 24,
                                  ),
                                  horizontalSpaceSmall,
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          category.name,
                                          style: appTextTheme.titleSmall,
                                        ),
                                        if (category.description != null) ...[
                                          verticalSpaceSmall,
                                          Text(
                                            category.description,
                                            style: appTextTheme.bodySmall
                                                ?.copyWith(
                                              color: AppColors.secondary,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const Align(
                                    alignment: Alignment.centerRight,
                                    child: Icon(
                                      Icons.chevron_right,
                                      color: AppColors.secondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
                error: (error, stackTrace) => Center(
                  child: Text('Error: ${error.toString()}'),
                ),
                loading: () => const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}