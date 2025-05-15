import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/router/app_router.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/search_profile_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../core/constants/paths.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';

class ProfileSubHeaderCommon extends StatefulWidget {
  ProfileSubHeaderCommon({required this.maxWidth,super.key});
  double maxWidth;

  @override
  State<ProfileSubHeaderCommon> createState() => _ProfileBodyState();
}

class _ProfileBodyState extends State<ProfileSubHeaderCommon> {
  String selectedCity = 'Mumbai';
  int selectedIndex = 0;


  Widget _buildCityDropdown() {
    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: selectedCity,
        icon: const Icon(
          Icons.keyboard_arrow_down,
          size: 24,
          color: AppColors.greyColor2,
        ),
        style: appTextTheme.titleMedium?.copyWith(
          color: AppColors.greyColor2,
          fontWeight: FontWeight.w400,
        ),
        items: ['Mumbai', 'Thane', 'Pune'].map((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(value),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            selectedCity = value!;
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = widget.maxWidth < 768;
    final isMediumScreen = widget.maxWidth < 1024;
    final contentWidth = isSmallScreen ? widget.maxWidth : widget.maxWidth * 0.85;
    final bool showFullMenu = widget.maxWidth >= 600;

    return Center(
      child: Container(
        width: contentWidth,
        padding: EdgeInsets.all(isSmallScreen ? 16 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                InkWell(
                  splashColor: Colors.transparent,
                  focusColor: Colors.transparent,
                  hoverColor: Colors.transparent,
                  onTap: (){
                    final currentRoute = context.router.current.name;
                    if (currentRoute != HomeRoute.name) {
                      context.router.replaceAll([const HomeRoute()]);
                    }
                  },
                  child: SvgPicture.asset(
                    SvgPaths.bookMyTask,
                    height: isSmallScreen ? 32 : 40,
                  ),
                ),
                if (!isSmallScreen) ...[
                  horizontalSpaceSmall,
                  const Expanded(
                    flex: 3,
                    child: SearchBarProfile(),
                  ),
                ],
                horizontalSpaceSmall,
                _buildCityDropdown(),
                if (showFullMenu) ...[
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      'All Services',
                      style: appTextTheme.titleMedium?.copyWith(
                        fontSize: isMediumScreen ? 16 : 19,
                        fontWeight: FontWeight.w400,
                        color: AppColors.greyColor2,
                      ),
                    ),
                  ),
                  Stack(
                    children: [
                      IconButton(
                        onPressed: () {},
                        icon: SvgPicture.asset(
                          SvgPaths.checklist,
                          height: 20,
                          width: 20,
                          color: AppColors.primary,
                        ),
                      ),
                      Positioned(
                        right: 2,
                        top: 2,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.orange,
                            shape: BoxShape.circle,
                          ),
                          child: const Text(
                            '2',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                IconButton(
                  icon: Icon(
                    Icons.person_outline,
                    color: AppColors.greyColor2,
                    size: isSmallScreen ? 22 : 25,
                  ),
                  onPressed: () {},
                ),
              ],
            ),
            if (isSmallScreen) ...[
              verticalSpaceRegular,
              const SearchBarProfile(),
            ],
            SizedBox(height: 16,),
          ],
        ),
      ),
    );
  }
}
