import 'package:bookmytask/feature/about_us/web_widgets/hello_bmt_web.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AboutUsBody extends ConsumerStatefulWidget {
  const AboutUsBody({required this.maxWidth, super.key});
  final double maxWidth;

  @override
  ConsumerState<AboutUsBody> createState() => _AboutUsBodyState();
}

class _AboutUsBodyState extends ConsumerState<AboutUsBody> {
  int selectedIndex = 0;

  final List<String> tabTitles = [
    'Hello BMT!',
    'BMT Happy Community',
    'BMT GOALS',
    'Investor Relations'
  ];

  Widget _getSelectedContent() {
    switch (selectedIndex) {
      case 0:
        return HelloBmtWeb(maxWidth: widget.maxWidth);
      case 1:
        return BmtHappyCommunityWeb(maxWidth: widget.maxWidth);
      case 2:
        return BmtGoalWeb(maxWidth: widget.maxWidth);
      case 3:
        return InvestorRelationsWeb(maxWidth: widget.maxWidth);
      default:
        return HelloBmtWeb(maxWidth: widget.maxWidth);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;
    final bool isTablet = screenWidth >= 600 && screenWidth < 1024;
    final bool isDesktop = screenWidth >= 1024;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Custom tab bar
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Colors.grey, width: 0.5),
            ),
          ),
          child: isMobile
              ? Column(
                  children: List.generate(
                    tabTitles.length,
                    (index) => Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 8),
                      child: _buildTabItem(index),
                    ),
                  ),
                )
              : Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 16,
                  children: List.generate(
                    tabTitles.length,
                    (index) => _buildTabItem(index),
                  ),
                ),
        ),
        
        // Content based on selected tab
        Padding(
          padding: EdgeInsets.symmetric(
            vertical: 24, 
            horizontal: isMobile ? 16 : 32,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isDesktop ? 1200 : widget.maxWidth,
            ),
            child: Center(
              child: _getSelectedContent(),
            ),
          ),
        )
      ],
    );
  }

  Widget _buildTabItem(int index) {
    final bool isSelected = selectedIndex == index;
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;
    
    return InkWell(
      onTap: () {
        setState(() {
          selectedIndex = index;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 16 : 24, 
          vertical: 8,
        ),
        decoration: BoxDecoration(
          border: isSelected
              ? const Border(
                  bottom: BorderSide(
                    color: Color(0xFF662D91), // Purple color from the images
                    width: 3,
                  ),
                )
              : null,
        ),
        child: Text(
          tabTitles[index],
          style: TextStyle(
            fontSize: isMobile ? 14 : 16,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? const Color(0xFF662D91) : Colors.black87,
          ),
        ),
      ),
    );
  }
}


