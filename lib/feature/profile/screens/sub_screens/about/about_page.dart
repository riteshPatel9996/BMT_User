import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';
import '../../../../../core/constants/paths.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../../core/widgets/symmetric_padding.dart';
import '../../../widgets/profile_menu_item.dart';
import 'sub_screens/bmt_goals_page.dart';
import 'sub_screens/hello_bmt_page.dart';

@RoutePage()
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SymmetricPadding(
          vertical: 24,
          horizontal: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      size: 20,
                      Icons.arrow_back_ios_new_rounded,
                      color: Color(0xff6A6A6A),
                    ),
                  ),
                  Text(
                    'About',
                    style: appTextTheme.titleSmall,
                  ),
                ],
              ),
              verticalSpaceMedium,
              AboutMenuItem(
                title: "Hello BMT!",
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context)=>const HelloBMTPage()));
                },
              ),
              const Divider(
                color: Color(0xff6A6A6A),
              ),
              verticalSpaceRegular,
              AboutMenuItem(
                title: "BMT GOALS",
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context)=>const BMTGoalsPage()));
                },
              ),
              const Divider(
                color: Color(0xff6A6A6A),
              ),
              verticalSpaceRegular,

              AboutMenuItem(
                title: "Investor relations",
                onTap: () {
                },
              ),
              const Divider(
                color: Color(0xff6A6A6A),
              ),
              verticalSpaceRegular,

              AboutMenuItem(
                title: "Partner with us",
                onTap: () {
                },
              ),
              const Divider(
                color: Color(0xff6A6A6A),
              ),
              verticalSpaceRegular,

              AboutMenuItem(
                title: "Terms of Service",
                onTap: () {
                },
              ),
              const Divider(
                color: Color(0xff6A6A6A),
              ),
              verticalSpaceRegular,

              AboutMenuItem(
                title: "Privacy Policy",
                onTap: () {
                },
              ),
              const Divider(
                color: Color(0xff6A6A6A),
              ),
              verticalSpaceRegular,

              AboutMenuItem(
                title: "Terms & Conditions",
                onTap: () {
                },
              ),
              const Divider(
                color: Color(0xff6A6A6A),
              ),
              verticalSpaceRegular,
              AboutMenuItem(
                title: "Anti-discriminatory Policy",
                onTap: () {
                },
              ),
              verticalSpaceLarge
            ],
          ),
        ),
      ),
    );
  }
}



class AboutMenuItem extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const AboutMenuItem({
    super.key,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,style: appTextTheme.bodySmall?.copyWith(color: const Color(0xff6A6A6A)),),
          const Icon(Icons.arrow_forward_ios_rounded,color: Color(0xffCACACA),)
        ],
      ),
    );
  }
}
