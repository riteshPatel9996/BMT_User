import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../core/constants/paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MobileHelloBMTBody extends StatelessWidget {
  final bool isTablet;
  final bool isMobile;

  const MobileHelloBMTBody(
      {required this.isTablet, required this.isMobile, super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          isTablet ? verticalSpaceRegular : const SizedBox.shrink(),
          Padding(
            padding: EdgeInsets.symmetric(
                horizontal: isTablet || isMobile ? 16 : 140),
            child: _buildIntroSection(isTablet: isTablet),
          ),
          isTablet ? verticalSpaceRegular : verticalSpaceMediumLarge,
          Padding(
            padding: EdgeInsets.symmetric(
                horizontal: isTablet || isMobile ? 16 : 140),
            child: _buildImageBanner(context),
          ),
          isTablet ? verticalSpaceMedium : verticalSpaceMediumLarge,
          Padding(
            padding: EdgeInsets.symmetric(
                horizontal: isTablet || isMobile ? 16 : 140),
            child: _buildStoryText(),
          ),
          verticalSpaceMedium,
          Padding(
            padding: EdgeInsets.symmetric(
                horizontal: isTablet || isMobile ? 16 : 140),
            child: _buildCallToAction(),
          ),
          isTablet
              ? verticalSpaceLargest
              : const SizedBox(
                  height: 140,
                ),
          Padding(
            padding: EdgeInsets.symmetric(
                horizontal: isTablet || isMobile ? 16 : 140),
            child: _buildTaskMantraSection(),
          ),
          isTablet ? verticalSpaceLargest : verticalSpaceMediumLarge,
          _buildCardList(context),
          isTablet
              ? verticalSpaceLargest
              : const SizedBox(
                  height: 140,
                ),
          Padding(
            padding: EdgeInsets.symmetric(
                horizontal: isTablet || isMobile ? 16 : 140),
            child: _buildExperienceTitle(),
          ),
          verticalSpaceMedium,
          Padding(
            padding: EdgeInsets.symmetric(
                horizontal: isTablet || isMobile ? 16 : 140),
            child: _buildExperienceDescription(),
          ),
          verticalSpaceMedium,
          Padding(
            padding: EdgeInsets.symmetric(
                horizontal: isTablet || isMobile ? 16 : 140),
            child: _buildFeatureCards(),
          ),
          isTablet
              ? verticalSpaceLargest
              : const SizedBox(
                  height: 140,
                ),
          Padding(
            padding: EdgeInsets.symmetric(
                horizontal: isTablet || isMobile ? 16 : 140),
            child: Text("The taskmen & women", style: appTextTheme.titleLarge),
          ),
          verticalSpaceMedium,
          Padding(
            padding: EdgeInsets.symmetric(
                horizontal: isTablet || isMobile ? 16 : 140),
            child: _buildTaskmenImage(context),
          ),
          verticalSpaceMedium
        ],
      ),
    );
  }

  Widget _buildIntroSection({required bool isTablet}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Any ',
                style: appTextTheme.titleLarge
                    ?.copyWith(fontSize: isTablet ? 32 : 64),
              ),
              TextSpan(
                text: 'task',
                style: appTextTheme.titleLarge?.copyWith(
                  fontSize: isTablet ? 32 : 64,
                  color: Colors.orange,
                ),
              ),
              TextSpan(
                text: ', just ask!',
                style: appTextTheme.titleLarge
                    ?.copyWith(fontSize: isTablet ? 32 : 64),
              ),
            ],
          ),
        ),
        verticalSpaceSmall,
        Text(
          isTablet
              ? 'And you did! Not once, not twice...\nover 80,000 time & counting! That\'s how it all started'
              : "And you did! Not once, not twice… over 80,000 time & counting! That’s how it all started",
          style: appTextTheme.titleSmall?.copyWith(
            fontSize: isTablet ? 14 : 32,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildImageBanner(BuildContext context) {
    final bannerWidth = isTablet
        ? MediaQuery.of(context).size.width * .9
        : MediaQuery.of(context).size.width * 0.45;
    final bannerHeight = isTablet
        ? MediaQuery.of(context).size.height * .2
        : MediaQuery.of(context).size.height * .4;

    return SizedBox(
      height: bannerHeight,
      child: ListView.builder(
        shrinkWrap: true,
        scrollDirection: Axis.horizontal,
        itemCount: 3,
        itemBuilder: (context, index) {
          return Container(
            width: bannerWidth,
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              image: const DecorationImage(
                image: AssetImage(AppPaths.livingHome),
                fit: BoxFit.cover,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTaskMantraSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "The task mantra",
          style:
              appTextTheme.titleLarge?.copyWith(fontSize: isTablet ? 32 : 48),
        ),
        verticalSpaceMedium,
        Text(
          """We live by a simple mantra: Life's too short to sweat the small stuff. Why juggle fixing that wobbly shelf, arranging pest control, or DIY-ing a renovation when you can simply... not? 
Our team of professional "Taskmen" are ready to roll up their sleeves and tackle whatever life throws your way. Seriously, we've got it all covered—whether it's sparking creativity with your home design, fixing that squeaky door, or even maintaining your office space.

As they say, with great power comes great responsibility! To keep things in check, we live by a few fun beliefs: """,
          style: appTextTheme.bodySmall?.copyWith(
              fontSize: isTablet ? 14 : 18, color: const Color(0xff6A6A6A)),
        ),
      ],
    );
  }

  Widget _buildStoryText() {
    return Text(
      """Imagine this: you're sipping your morning coffee, ready to tackle the day's to-do list. But instead of diving into endless chores, you simply tap on your phone, smile, and relax. Why? Because Book My Task has got your back!
      
At BMT, we believe life's too short for fixing leaky taps or stressing over that cluttered garage. We're your personal superheroes—Your taskmen—who swoop in to take care of the small stuff (and the big stuff), leaving you with more time for what really matters.
      
Our team? Think of us as the Swiss Army knife of services, but way cooler. Whether it's zapping a wiring issue, creating the perfect Zen garden, deep-cleaning your entire home, or even whipping up a gourmet meal at home, we do it all—and with a smile!
      
Born in the vibrant hustle and bustle of Mumbai, BMT was created with a simple mission: make life easier, one task at a time. From interior makeovers to pest control, we offer everything under the sun. No matter the task, big or small, we've got the skills and the muscle to get it done right.
      
The best part? Our in-house team is not only trained but vetted by a global agency to ensure you're in the safest, most capable hands. We're passionate about delivering top-notch service that keeps you coming back for more.
      
So go ahead, scratch that task off your list, and leave the rest to us. With BMT, your life just got a whole lot smarter, faster, and stress-free. Because hey, why do the chores yourself when we're just one click away?""",
      style: appTextTheme.bodySmall?.copyWith(
          fontSize: isTablet ? 14 : 18, color: const Color(0xff6A6A6A)),
    );
  }

  Widget _buildCallToAction() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 24),
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: AppColors.primary,
      ),
      child: Center(
        child: Text(
          isTablet
              ? "Book your task today,\nand experience the BMT magic!"
              : "Book your task today, and experience the BMT magic!",
          textAlign: TextAlign.center,
          style:
              appTextTheme.bodyMedium?.copyWith(fontSize: isTablet ? 18 : 24),
        ),
      ),
    );
  }

  Widget _buildExperienceTitle() {
    return Text(
      isTablet
          ? "The BMT Experience: \nTasking Like a Pro"
          : "The BMT Experience: Tasking Like a Pro",
      style: appTextTheme.titleLarge?.copyWith(
        fontSize: isTablet ? 32 : 48,
      ),
    );
  }

  Widget _buildExperienceDescription() {
    return Text(
      """Imagine this: you're chilling on your couch, to-do list in hand, and thinking, "Ugh, I have so many things to fix, clean, assemble, and organise." That's when Book My Task swoops in like a superhero—ready to save your day and your sanity! Whether it's fixing that leaky tap or fixing that mess that's been haunting your hallway, our team is all about making your life easier, one task at a time.""",
      style: appTextTheme.bodySmall?.copyWith(color: const Color(0xff6A6A6A)),
    );
  }

  Widget _buildFeatureCards() {
    return isTablet ? _buildTabletFeatureCards() : _buildWebFeatureCards();
  }

  Widget _buildTabletFeatureCards() {
    return Column(
      children: [
        _buildFeatureCard(
            isTablet,
            'The BMT Assurance',
            """When we say "Assurance Guaranteed," we mean it. Our trained Taskmasters are ready for anything—detailed repairs or root solutions, we nail it every time. We don't leave until you're satisfied. Plus, our custom packages are crafted to give you the best value, with all the extras included. We've got you covered!""",
            SvgPaths.logo),
        verticalSpaceSmall,
        _buildFeatureCard(
            isTablet,
            isTablet
                ? 'Feel the BMT Difference: \nTools That Mean Business'
                : "Feel the BMT Difference: Tools That Mean Business",
            """What sets us apart? Benchmark industry-grade tools and top practices. Our Taskmasters come equipped with the latest gadgets—and trust us, they know how to use them! Tools aside, it's our dedication to quality that makes the real magic. Feel the difference in every corner; every service is exceptional.""",
            SvgPaths.vacuum2Icon),
        verticalSpaceSmall,
        _buildFeatureCard(
            isTablet,
            isTablet
                ? 'No Guessing Games:\nTransparent Pricing'
                : 'No Guessing Games: Transparent Pricing',
            """At BMT, there's no fine print or surprise fees—we're all about clear pricing and passionate service. Choose hourly rates or fixed-price packages, and know exactly what you're paying for. Every penny is accounted for, so you can relax, knowing you're getting top value. No surprises, just quality! """,
            SvgPaths.rupeeIcon),
        verticalSpaceSmall,
        _buildFeatureCard(
          isTablet,
          isTablet
              ? 'Your One-Stop \nDestination for Everything'
              : 'Your One-Stop Destination for Everything',
          """Why bounce between different service providers when you can get everything under one roof with BMT? Need an electrician and a deep cleaner? Done. Plumber and an interior remodelling expert? No problem. And if you need something extra special, just let us know. We can arrange that too—because your wish is our command! """,
          SvgPaths.threeDotIcon,
        ),
        verticalSpaceMedium,
        _buildConclusion(),
      ],
    );
  }

  Widget _buildWebFeatureCards() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildFeatureCard(
                  isTablet,
                  'The BMT Assurance',
                  """When we say "Assurance Guaranteed," we mean it. Our trained Taskmasters are ready for anything—detailed repairs or root solutions, we nail it every time. We don't leave until you're satisfied. Plus, our custom packages are crafted to give you the best value, with all the extras included. We've got you covered!""",
                  SvgPaths.logo),
            ),
            horizontalSpaceRegular,
            Expanded(
              child: _buildFeatureCard(
                  isTablet,
                  isTablet
                      ? 'No Guessing Games:\nTransparent Pricing'
                      : "No Guessing Games:Transparent Pricing",
                  """At BMT, there's no fine print or surprise fees—we're all about clear pricing and passionate service. Choose hourly rates or fixed-price packages, and know exactly what you're paying for. Every penny is accounted for, so you can relax, knowing you're getting top value. No surprises, just quality! """,
                  SvgPaths.rupeeIcon),
            ),
          ],
        ),
        verticalSpaceRegular,
        Row(
          children: [
            Expanded(
              child: _buildFeatureCard(
                  isTablet,
                  isTablet
                      ? 'Feel the BMT Difference: \nTools That Mean Business'
                      : "Feel the BMT Difference: Tools That Mean Business",
                  """What sets us apart? Benchmark industry-grade tools and top practices. Our Taskmasters come equipped with the latest gadgets—and trust us, they know how to use them! Tools aside, it's our dedication to quality that makes the real magic. Feel the difference in every corner; every service is exceptional.""",
                  SvgPaths.vacuum2Icon),
            ),
            horizontalSpaceRegular,
            Expanded(
              child: _buildFeatureCard(
                isTablet,
                isTablet
                    ? 'Your One-Stop \nDestination for Everything'
                    : 'Your One-Stop Destination for Everything',
                """Why bounce between different service providers when you can get everything under one roof with BMT? Need an electrician and a deep cleaner? Done. Plumber and an interior remodelling expert? No problem. And if you need something extra special, just let us know. We can arrange that too—because your wish is our command! """,
                SvgPaths.threeDotIcon,
              ),
            ),
          ],
        ),
        verticalSpaceMedium,
        _buildConclusion(),
      ],
    );
  }

  Widget _buildConclusion() {
    return Text(
      """BMT isn't just a service—it's your personal Taskmaster in shining armour. Whether it's your home or office, we're always just a click away, ready to take care of all those pesky chores and tasks. Just Book My Task it! """,
      style: appTextTheme.headlineSmall
          ?.copyWith(color: AppColors.secondary, fontSize: isTablet ? 14 : 18),
    );
  }

  Widget _buildTaskmenImage(BuildContext context) {
    return Container(
      width: double.infinity,
      height: isTablet
          ? MediaQuery.of(context).size.height * 0.25
          : MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        image: const DecorationImage(
          image: AssetImage(AppPaths.livingHome),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildFeatureCard(
      bool isTablet, String title, String description, String icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xffCACACA)),
      ),
      child: Column(
        children: [
          isTablet
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        icon,
                        color: const Color(0xffFF9800),
                        width: 36,
                        height: 36,
                      ),
                      horizontalSpaceRegular,
                      Expanded(
                        child: Text(title, style: appTextTheme.titleSmall),
                      ),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: SvgPicture.asset(
                        icon,
                        color: const Color(0xffFF9800),
                        width: 36,
                        height: 36,
                      ),
                    ),
                    verticalSpaceLarge,
                    Text(title, style: appTextTheme.titleSmall),
                  ],
                ),
          verticalSpaceRegular,
          Text(
            description,
            style: appTextTheme.bodySmall?.copyWith(color: AppColors.secondary,fontSize: kIsWeb ? 12 : 12.sp),
          ),
        ],
      ),
    );
  }

  Widget _buildCardList(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(
          8,
          (index) => Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: CardWidget(isTablet: isTablet),
          ),
        ),
      ),
    );
  }
}

class CardWidget extends StatelessWidget {
  final bool isTablet;

  const CardWidget({required this.isTablet, super.key});

  @override
  Widget build(BuildContext context) {
    final width = isTablet
        ? MediaQuery.of(context).size.width * 0.6
        : screenWidth(context) * 0.5;
    final height =
        isTablet ? screenHeight(context) * .36 : screenHeight(context) * .6;
    final maxWidth = isTablet
        ? MediaQuery.of(context).size.width * 0.6
        : screenWidth(context) * 0.25;
    final minWidth = isTablet
        ? MediaQuery.of(context).size.width * 0.4
        : screenWidth(context) * 0.2;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: maxWidth,
        minWidth: minWidth,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              image: const DecorationImage(
                image: AssetImage(AppPaths.livingHome),
                fit: BoxFit.cover,
              ),
            ),
          ),
          verticalSpaceRegular,
          Text(
            'Creativity Meets Convenience',
            style:
                appTextTheme.titleSmall?.copyWith(fontSize: isTablet ? 16 : 18),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          verticalSpaceRegular,
          Text(
            "Got an idea that needs a little push to become a reality? Whether it's a mini home renovation or your child's science project, we're here to help you unleash ",
            style: appTextTheme.displaySmall?.copyWith(
              color: AppColors.secondary,
              fontSize: isTablet ? 12 : 14,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          verticalSpaceRegular,
        ],
      ),
    );
  }
}
