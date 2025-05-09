import 'package:flutter/material.dart';

class HelloBmtWeb extends StatelessWidget {
   const HelloBmtWeb({super.key,});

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


class BmtHappyCommunityWeb extends StatelessWidget {
  const BmtHappyCommunityWeb({super.key, });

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


