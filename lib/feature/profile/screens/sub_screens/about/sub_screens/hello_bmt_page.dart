import 'package:auto_route/annotations.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../../core/constants/paths.dart';
import '../../../../../../core/theme/text_theme.dart';
import '../../../../../../core/utility/design_utility.dart';
import '../../../../../../core/widgets/symmetric_padding.dart';

@RoutePage()
class HelloBMTPage extends StatelessWidget {
  const HelloBMTPage({super.key});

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
                    'Hello BMT!',
                    style: appTextTheme.titleSmall,
                  ),
                  const Spacer(),
                  SvgPicture.asset(SvgPaths.checklists,color: Colors.black,),
                  horizontalSpaceSmall,
                  const Icon(Icons.person_outline),
                ],
              ),
              verticalSpaceMedium,
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Any ',
                      style: appTextTheme.titleLarge,
                    ),
                    TextSpan(
                      text: 'task',
                      style: appTextTheme.titleLarge?.copyWith(
                        color: Colors.orange,
                      ),
                    ),
                    TextSpan(
                      text: ', just ask!',
                      style: appTextTheme.titleLarge,
                    ),
                  ],
                ),
              ),
              verticalSpaceSmall,
              Text(
                'And you did! Not once, not twice...\nover 80,000 time & counting! That\'s how it all started',
                style: appTextTheme.titleSmall?.copyWith(
                  fontSize: 14,
                  color: AppColors.primary,
                ),
              ),
              verticalSpaceMedium,
              Text(
                'Imagine this: you\'re sipping your morning coffee, ready to tackle the day\'s to-do list. But instead of diving into endless chores, you simply tap on your phone, smile, and relax. Why? Because Book My Task has got your back!',
                style: appTextTheme.bodySmall?.copyWith(color: Color(0xff6A6A6A)),
              ),
              verticalSpaceMedium,
              Text(
                'At BMT, we believe life\'s too short for fixing leaky taps or stressing over that cluttered garage. We\'re your personal superheroes—Your taskmen—who swoop in to take care of the small stuff (and the big stuff), leaving you with more time for what really matters.',
                style: appTextTheme.bodySmall?.copyWith(color: Color(0xff6A6A6A)),
              ),
              verticalSpaceMedium,
              Text(
                'Our team? Think of us as the Swiss Army knife of services, but way cooler. Whether it\'s zapping a wiring issue, creating the perfect Zen garden, deep-cleaning your entire home, or even whipping up a gourmet meal at home, we do it all—and with a smile!',
                style: appTextTheme.bodySmall?.copyWith(color: Color(0xff6A6A6A)),
              ),
              verticalSpaceMedium,
              Text(
                'Born in the vibrant hustle and bustle of Mumbai, BMT was created with a simple mission: make life easier, one task at a time. From interior makeovers to pest control, we offer everything under the sun. No matter the task, big or small, we\'ve got the skills and the muscle to get it done right.',
                style: appTextTheme.bodySmall?.copyWith(color: Color(0xff6A6A6A)),
              ),
              verticalSpaceMedium,
              Text(
                'The best part? Our in-house team is not only trained but vetted by a global agency to ensure you\'re in the safest, most capable hands. We\'re passionate about delivering top-notch service that keeps you coming back for more.',
                style: appTextTheme.bodySmall?.copyWith(color: Color(0xff6A6A6A)),
              ),
            ],
          ),
        ),
      ),
    );
  }
} 