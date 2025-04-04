import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/search_profile_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../core/constants/paths.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';

class SubHeader extends StatefulWidget {
  SubHeader({required this.maxWidth,super.key});
  double maxWidth;

  @override
  State<SubHeader> createState() => _ProfileBodyState();
}

class _ProfileBodyState extends State<SubHeader> {
  String selectedCity = 'Mumbai';
  int selectedIndex = 0;


  Widget _buildCityDropdown() {
    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: selectedCity,
        icon: Icon(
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
    final bool showFullMenu = widget.maxWidth >= 600;
    return Center(
      child: Container(
        color: Colors.white,
        width: double.infinity,
        padding: EdgeInsets.all(isSmallScreen ? 16 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SvgPicture.asset(
                  SvgPaths.bookMyTask,
                  height: isSmallScreen ? 32 : 40,
                ),
                const Spacer(),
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
                      IconButton(
                        onPressed: () {},
                        icon: SvgPicture.asset(
                          SvgPaths.checklist,
                          height: 20,
                          width: 20,
                          color: AppColors.primary,
                        ),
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
          ],
        ),
      ),
    );
  }
}
