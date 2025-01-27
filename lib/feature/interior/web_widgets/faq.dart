
import 'package:flutter/material.dart';

import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';

class FaqWidget extends StatefulWidget {
  const FaqWidget({super.key});

  @override
  State<FaqWidget> createState() => _FAQWidgetState();
}

class _FAQWidgetState extends State<FaqWidget> {
  int? expandedIndex;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(
            "Frequently Asked Questions",
            style: appTextTheme.titleMedium,
          ),
          verticalSpaceMedium,
          _buildFAQItem(
            "Why should I subscribe to BMT Club Membership program?",
            "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed",
            0,
          ),
          const Divider(color: Colors.black, thickness: 1),
          _buildFAQItem(
            "Is there any maximum limit or cap on the benefits?",
            "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed",
            1,
          ),
          const Divider(color: Colors.black, thickness: 1),
          _buildFAQItem(
            "Can we avail the BMT Club Membership benefits with other ongoing offers?",
            "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed",
            2,
          ),
          const Divider(color: Colors.black, thickness: 1),
          _buildFAQItem(
            "Can I avail the benefits of BMT Club Membership for Task already booked?",
            "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed",
            3,
          ),
          const Divider(color: Colors.black, thickness: 1),
          _buildFAQItem(
            "Can I cancel or transfer the subscription?",
            "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed",
            4,
          ),
          const Divider(color: Colors.black, thickness: 1),
          _buildFAQItem(
            "Are there any terms and conditions that I need to know?",
            "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed",
            5,
          ),
          const Divider(color: Colors.black, thickness: 1),
          _buildFAQItem(
            "I want to know more about your BMT Superstar Club?",
            "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed",
            6,
          ),
        ],
      ),
    );
  }

  Widget _buildFAQItem(String title, String content, int index) {
    bool isExpanded = expandedIndex == index;
    return Column(
      children: [
        InkWell(
          onTap: () {
            setState(() {
              expandedIndex = isExpanded ? null : index;
            });
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: appTextTheme.bodySmall?.copyWith(
                      color: const Color(0xff6A6A6A),
                    ),
                  ),
                ),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: const Color(0xff6A6A6A),
                ),
              ],
            ),
          ),
        ),
        if (isExpanded) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              content,
              style: appTextTheme.headlineSmall?.copyWith(
                color: const Color(0xff6A6A6A),
              ),
            ),
          ),
        ],
      ],
    );
  }
}