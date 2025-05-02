import 'package:auto_route/annotations.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../../core/constants/paths.dart';
import '../../../../../../core/theme/text_theme.dart';
import '../../../../../../core/utility/design_utility.dart';
import '../../../../../../core/widgets/symmetric_padding.dart';

@RoutePage()
class HelloBMTPage extends StatefulWidget {
  const HelloBMTPage({super.key});

  @override
  State<HelloBMTPage> createState() => _HelloBMTPageState();
}

class _HelloBMTPageState extends State<HelloBMTPage> {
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
              _buildHeader(),
              verticalSpaceSmall,
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      verticalSpaceRegular,
                      _buildIntroSection(),
                      verticalSpaceRegular,
                      _buildImageBanner(context),
                      verticalSpaceMedium,
                      _buildStoryText(),
                      verticalSpaceMedium,
                      _buildCallToAction(),
                      verticalSpaceLargest,
                      // The Task Mantra Section
                      Text("The task mantra", style: appTextTheme.titleLarge),
                      verticalSpaceMedium,
                      Text(
                        """We live by a simple mantra: Life's too short to sweat the small stuff. Why juggle fixing that wobbly shelf, arranging pest control, or DIY-ing a renovation when you can simply... not? 
Our team of professional "Taskmen" are ready to roll up their sleeves and tackle whatever life throws your way. Seriously, we've got it all covered—whether it's sparking creativity with your home design, fixing that squeaky door, or even maintaining your office space.

As they say, with great power comes great responsibility! To keep things in check, we live by a few fun beliefs: """,
                        style: appTextTheme.bodySmall
                            ?.copyWith(color: const Color(0xff6A6A6A)),
                      ),
                      verticalSpaceLargest,
                      _buildCardList(context),
                      verticalSpaceRegular,
                      Text("The BMT Experience: \nTasking Like a Pro",
                          style: appTextTheme.titleLarge),
                      verticalSpaceMedium,
                      Text(
                        """Imagine this: you're chilling on your couch, to-do list in hand, and thinking, "Ugh, I have so many things to fix, clean, assemble, and organise." That's when Book My Task swoops in like a superhero—ready to save your day and your sanity! Whether it's fixing that leaky tap or fixing that mess that's been haunting your hallway, our team is all about making your life easier, one task at a time.""",
                        style: appTextTheme.bodySmall
                            ?.copyWith(color: const Color(0xff6A6A6A)),
                      ),
                      verticalSpaceMedium,
                      _buildFeatureCard(
                          'The BMT Assurance',
                          """When we say "Assurance Guaranteed," we mean it. Our trained Taskmasters are ready for anything—detailed repairs or root solutions, we nail it every time. We don't leave until you're satisfied. Plus, our custom packages are crafted to give you the best value, with all the extras included. We've got you covered!""",
                          SvgPaths.logo),
                      verticalSpaceSmall,
                      _buildFeatureCard(
                          'Feel the BMT Difference: \nTools That Mean Business',
                          """What sets us apart? Benchmark industry-grade tools and top practices. Our Taskmasters come equipped with the latest gadgets—and trust us, they know how to use them! Tools aside, it's our dedication to quality that makes the real magic. Feel the difference in every corner; every service is exceptional.""",
                          SvgPaths.vacuum2Icon),
                      verticalSpaceSmall,
                      _buildFeatureCard(
                          'No Guessing Games:\nTransparent Pricing',
                          """At BMT, there’s no fine print or surprise fees—we’re all about clear pricing and passionate service. Choose hourly rates or fixed-price packages, and know exactly what you’re paying for. Every penny is accounted for, so you can relax, knowing you’re getting top value. No surprises, just quality! """,
                          SvgPaths.rupeeIcon),
                      verticalSpaceSmall,
                      _buildFeatureCard(
                        'Your One-Stop \nDestination for Everything',
                        """Why bounce between different service providers when you can get everything under one roof with BMT? Need an electrician and a deep cleaner? Done. Plumber and an interior remodelling expert? No problem. And if you need something extra special, just let us know. We can arrange that too—because your wish is our command! """,
                        SvgPaths.threeDotIcon,
                      ),
                      verticalSpaceMedium,
                      Text(
                        """BMT isn’t just a service—it’s your personal Taskmaster in shining armour. Whether it’s your home or office, we’re always just a click away, ready to take care of all those pesky chores and tasks. Just Book My Task it! """,
                        style: appTextTheme.headlineSmall
                            ?.copyWith(color: AppColors.secondary),
                      ),
                      verticalSpaceLargest,
                      Text("The taskmen & women",
                          style: appTextTheme.titleLarge),
                      verticalSpaceMedium,
                      _buildImageBanner(context), verticalSpaceMedium
                      // Card List Section
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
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
        SvgPicture.asset(
          SvgPaths.checklists,
          color: Colors.black,
        ),
        horizontalSpaceSmall,
        const Icon(Icons.person_outline,
          color: AppColors.secondary,
        ),
      ],
    );
  }

  Widget _buildIntroSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
      ],
    );
  }

  Widget _buildImageBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      height: MediaQuery.of(context).size.height * .2,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        image: const DecorationImage(
          image: AssetImage(AppPaths.livingHome),
          fit: BoxFit.fill,
        ),
      ),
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
      style: appTextTheme.bodySmall?.copyWith(color: const Color(0xff6A6A6A)),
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
          textAlign: TextAlign.center,
          "Book your task today,\nand experience the BMT magic!",
          style: appTextTheme.bodyMedium,
        ),
      ),
    );
  }

  Widget _buildFeatureCard(String title, String description, String icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xffCACACA)),
      ),
      child: Column(
        children: [
          Padding(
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
          ),
          verticalSpaceRegular,
          Text(
            description,
            style: appTextTheme.bodySmall?.copyWith(color: AppColors.secondary),
          ),
        ],
      ),
    );
  }

  Widget _buildCardList(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * .46,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 3,
        itemBuilder: (_, index) => const Padding(
          padding: EdgeInsets.only(right: 8.0),
          child: CardWidget(),
        ),
      ),
    );
  }
}

class CardWidget extends StatelessWidget {
  const CardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 230,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: MediaQuery.of(context).size.height * .3,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              image: const DecorationImage(
                image: AssetImage(AppPaths.livingHome),
                fit: BoxFit.fill,
              ),
            ),
          ),
          verticalSpaceRegular,
          Text('Creativity Meets Convenience', style: appTextTheme.titleSmall),
          verticalSpaceRegular,
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text:
                      "Got an idea that needs a little push to become a reality? Whether it's a mini home renovation or your child's science project, we're here to help you unleash ",
                  style: appTextTheme.displaySmall
                      ?.copyWith(color: AppColors.secondary),
                ),
                TextSpan(
                  text: 'read more',
                  style: appTextTheme.displaySmall?.copyWith(
                    color: AppColors.secondary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
            ),
          ),
          verticalSpaceRegular,
        ],
      ),
    );
  }
}
