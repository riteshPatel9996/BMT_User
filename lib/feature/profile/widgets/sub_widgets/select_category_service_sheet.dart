import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/profile/screens/sub_screens/book_package_services.dart';
import 'package:bookmytask/feature/task/models/user_package.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:responsive_framework/responsive_framework.dart';

class SelectCategorySheet extends StatelessWidget {
  const SelectCategorySheet({
    required this.servingCategories,
    required this.packageBookingId,
    required this.packageId,
    super.key,
  });
  final List<ServingCategory> servingCategories;
  final int packageBookingId;
  final int packageId;

  @override
  Widget build(BuildContext context) {
    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);

    if (isDesktopView) {
      return CommonWebModalSheet(
        child: SelectCategoryDetails(
          servingCategories: servingCategories,
          scrollController: ScrollController(),
          packageBookingId: packageBookingId,
          packageId: packageId,
          isDesktop: true,
        ),
      );
    }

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
                servingCategories: servingCategories,
                scrollController: scrollController,
                packageBookingId: packageBookingId,
                packageId: packageId,
                isDesktop: false,
              ),
            ],
          );
        },
      ),
    );
  }
}

class SelectCategoryDetails extends StatelessWidget {
  const SelectCategoryDetails({
    required this.scrollController,
    required this.servingCategories,
    required this.packageBookingId,
    required this.packageId,
    required this.isDesktop,
    super.key,
  });
  final List<ServingCategory> servingCategories;
  final ScrollController scrollController;
  final int packageBookingId;
  final int packageId;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isDesktop ? MediaQuery.of(context).size.width*.5 : null,
      constraints: isDesktop
        ? BoxConstraints(
            maxWidth: 600,
            maxHeight: MediaQuery.of(context).size.height * 0.6,
          )
        : null,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(isDesktop ? 0.0 : 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Choose a Category",
                style: appTextTheme.titleMedium,
              ),
              verticalSpaceMedium,
              isDesktop
                ? SizedBox(
                    height: 400,
                    child: _buildCategoriesList(),
                  )
                : SizedBox(
                    height: MediaQuery.of(context).size.height * 0.9,
                    child: _buildCategoriesList(),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoriesList() {
    if (servingCategories.isEmpty) {
      return Center(
        child: Text(
          'No categories available',
          style: appTextTheme.labelMedium
              ?.copyWith(color: AppColors.primary),
        ),
      );
    }
    
    return ListView.builder(
      controller: scrollController,
      shrinkWrap: isDesktop,
      itemCount: servingCategories.length,
      itemBuilder: (context, index) {
        final category = servingCategories[index];

        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: GestureDetector(
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CategoryServiceListScreen(
                    packageBookingId: packageBookingId,
                    categoryId: category.id ?? 0,
                    packageId: packageId,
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
                    // Render SVG icon from icon_svg
                    if (category.iconSvg != null && category.iconSvg!.isNotEmpty)
                      SvgPicture.string(
                        category.iconSvg!,
                        height: isDesktop ? 32 : 24,
                        width: isDesktop ? 32 : 24,
                        colorFilter: const ColorFilter.mode(
                          AppColors.secondary,
                          BlendMode.srcIn,
                        ),
                        placeholderBuilder: (context) => Icon(
                          Icons.category,
                          color: AppColors.secondary,
                          size: isDesktop ? 32 : 24,
                        ),
                      ),
                    horizontalSpaceSmall,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            category.name ?? '',
                            style: appTextTheme.titleSmall?.copyWith(fontSize: isDesktop ? 18 : 16)
                          ),
                          if (category.description != null && category.description!.isNotEmpty) ...[
                            verticalSpaceSmall,
                            Text(
                              category.description!,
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
  }
}