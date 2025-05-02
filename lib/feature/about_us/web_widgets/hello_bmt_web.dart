import 'package:flutter/material.dart';

class HelloBmtWeb extends StatelessWidget {
   const HelloBmtWeb({super.key, required this.maxWidth});
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Main heading
        Text(
          'Any task, just ask!',
          style: TextStyle(
            fontSize: isMobile ? 32 : 42,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF662D91),
          ),
        ),
        const SizedBox(height: 16),
        
        // Subheading
        Text(
          'And you did! Not once, not twice... over 80,000 time & counting!\nThat\'s how it all started',
          style: TextStyle(
            fontSize: isMobile ? 18 : 24,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF662D91),
          ),
        ),
        const SizedBox(height: 32),
        
        // Content blocks
        _buildContentBlock(
          'Imagine this: you\'re sipping your morning coffee, ready to tackle the day\'s to-do list. But instead of diving into endless chores, you simply tap on your phone, smile, and relax. Why? Because Book My Task has got your back!',
          isMobile,
        ),
        const SizedBox(height: 16),
        
        _buildContentBlock(
          'At BMT, we believe life\'s too short for fixing leaky taps or stressing over that cluttered garage. We\'re your personal superheroes—Your taskmen—who swoop in to take care of the small stuff (and the big stuff), leaving you with more time for what really matters.',
          isMobile,
        ),
        const SizedBox(height: 16),
        
        _buildContentBlock(
          'Our team? Think of us as the Swiss Army knife of services, but way cooler. Whether it\'s zapping a wiring issue, creating the perfect Zen garden, deep-cleaning your entire home, or even whipping up a gourmet meal at home, we do it all—and with a smile!',
          isMobile,
        ),
        const SizedBox(height: 16),
        
        _buildContentBlock(
          'Born in the vibrant hustle and bustle of Mumbai, BMT was created with a simple mission: make life easier, one task at a time. From interior makeovers to pest control, we offer everything under the sun. No matter the task, big or small, we\'ve got the skills and the muscle to get it done right.',
          isMobile,
        ),
        const SizedBox(height: 16),
        
        _buildContentBlock(
          'The best part? Our in-house team is not only trained but vetted by a global agency to ensure you\'re in the safest, most capable hands. We\'re passionate about delivering top-notch service that keeps you coming back for more.',
          isMobile,
        ),
        const SizedBox(height: 16),
        
        _buildContentBlock(
          'So go ahead, scratch that task off your list, and leave the rest to us. With BMT, your life just got a whole lot smarter, faster, and stress-free. Because hey, why do the chores yourself when we\'re just one click away?',
          isMobile,
        ),
        const SizedBox(height: 32),
        
        // CTA button
        Center(
          child: Container(
            padding: EdgeInsets.symmetric(
              vertical: isMobile ? 12 : 16, 
              horizontal: isMobile ? 16 : 24,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF662D91),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'Book your task today, and experience the BMT magic!',
              style: TextStyle(
                fontSize: isMobile ? 16 : 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildContentBlock(String text, bool isMobile) {
    return Text(
      text,
      style: TextStyle(
        fontSize: isMobile ? 14 : 16,
        color: Colors.black87,
        height: 1.5,
      ),
    );
  }
}

class BmtGoalWeb extends StatelessWidget {
  const BmtGoalWeb({super.key, required this.maxWidth});
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;
    final bool isTablet = screenWidth >= 600 && screenWidth < 1024;
    
    // Determine how many items per row based on screen size
    final int itemsPerRow = isMobile ? 2 : isTablet ? 3 : 5;
    
    // Create the goal items list
    final List<Map<String, dynamic>> goalItems = [
      {'title': 'No Poverty', 'icon': Icons.money_off, 'color': const Color(0xFF662D91)},
      {'title': 'Zero Hunger', 'icon': Icons.fastfood, 'color': const Color(0xFFF7941D)},
      {'title': 'Good Health & Well Being', 'icon': Icons.favorite, 'color': const Color(0xFF662D91)},
      {'title': 'Quality Education', 'icon': Icons.school, 'color': const Color(0xFFF7941D)},
      {'title': 'Clean Energy', 'icon': Icons.wb_sunny, 'color': const Color(0xFF662D91)},
      {'title': 'Reduce Inequality', 'icon': Icons.balance, 'color': const Color(0xFFF7941D)},
      {'title': 'Sustainability', 'icon': Icons.recycling, 'color': const Color(0xFF662D91)},
      {'title': 'Climate Action', 'icon': Icons.thermostat, 'color': const Color(0xFFF7941D)},
      {'title': 'Hygiene & Sanitisation', 'icon': Icons.cleaning_services, 'color': const Color(0xFF662D91)},
      {'title': 'Support Social Initiatives', 'icon': Icons.people, 'color': const Color(0xFFF7941D)},
    ];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Main heading
        Text(
          'BMT - GOALS',
          style: TextStyle(
            fontSize: isMobile ? 32 : 42,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF662D91),
          ),
        ),
        const SizedBox(height: 16),
        
        // Subheading
        Text(
          'Book My Task – Global Objectives and Actions for Large Social Impact',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: isMobile ? 16 : 20,
            fontWeight: FontWeight.w500,
            color: const Color(0xFFF7941D), // Orange color from image
          ),
        ),
        const SizedBox(height: 40),
        
        // Responsive grid of goals
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 16,
          runSpacing: 24,
          children: List.generate(
            goalItems.length,
            (index) => _buildGoalItem(
              goalItems[index]['title'],
              goalItems[index]['icon'],
              goalItems[index]['color'],
              isMobile,
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildGoalItem(String title, IconData icon, Color color, bool isMobile) {
    return Container(
      width: isMobile ? 140 : 180,
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: isMobile ? 36 : 48, color: color),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: isMobile ? 14 : 16,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}

class BmtHappyCommunityWeb extends StatelessWidget {
  const BmtHappyCommunityWeb({super.key, required this.maxWidth});
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Main heading
        Text(
          'BMT Happy Community',
          style: TextStyle(
            fontSize: isMobile ? 32 : 42,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF662D91),
          ),
        ),
        const SizedBox(height: 24),
        
        // Content
        Text(
          'Join thousands of satisfied customers who have experienced the BMT difference!',
          style: TextStyle(
            fontSize: isMobile ? 16 : 20,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 40),
        
        // Testimonials or community features could be added here
        Container(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            'Community content coming soon!',
            style: TextStyle(
              fontSize: isMobile ? 16 : 18,
              fontWeight: FontWeight.w500,
              color: Colors.black54,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

class InvestorRelationsWeb extends StatelessWidget {
  const InvestorRelationsWeb({super.key, required this.maxWidth});
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Main heading
        Text(
          'Investor Relations',
          style: TextStyle(
            fontSize: isMobile ? 32 : 42,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF662D91),
          ),
        ),
        const SizedBox(height: 24),
        
        // Subheading
        Text(
          'We also help you accomplish the task of achieving a high ROI on your investments!',
          style: TextStyle(
            fontSize: isMobile ? 20 : 26,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF662D91),
          ),
        ),
        const SizedBox(height: 32),
        
        // Content paragraphs
        _buildParagraph(
          'We\'re beyond thrilled to announce that BookMyTask is gearing up for its next big leap! Our mission to make life simpler by redefining how everyday tasks get done is already making waves—and now, we\'re ready to take it to the next level.',
          isMobile,
        ),
        const SizedBox(height: 16),
        
        _buildParagraph(
          'As we expand, we\'re on the lookout for visionary investors who are as excited as we are about disrupting the on-demand services industry. If you\'ve ever wished you could be part of something game-changing—this is your chance!',
          isMobile,
        ),
        const SizedBox(height: 16),
        
        _buildParagraph(
          'Interested in learning more? Let\'s talk! Reach out to our CEO at ceo@bookmytask.com and let\'s explore how we can join forces to shape the future of hassle-free task completion, one click at a time.',
          isMobile,
        ),
        const SizedBox(height: 16),
        
        _buildParagraph(
          'Thank you for considering BookMyTask as your next big investment adventure. We can\'t wait to grow, innovate, and conquer the market with you!',
          isMobile,
        ),
      ],
    );
  }
  
  Widget _buildParagraph(String text, bool isMobile) {
    return Text(
      text,
      style: TextStyle(
        fontSize: isMobile ? 14 : 16,
        color: Colors.black87,
        height: 1.5,
      ),
    );
  }
}

