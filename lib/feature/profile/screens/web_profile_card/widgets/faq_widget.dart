import 'package:flutter/material.dart';

import '../../../../../core/theme/text_theme.dart';

class FAQWidget extends StatefulWidget {
  const FAQWidget({super.key});

  @override
  _FAQWidgetState createState() => _FAQWidgetState();
}

class _FAQWidgetState extends State<FAQWidget> {
  int? expandedIndex;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        _buildFAQItem(
          "Borem ipsum dolor sit amet, consectetur adipiscing elit vulputate libero et velit interdum, ac aliquet odio mattis.",
          "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed",
          0,
        ),
        const Divider(color: Color(0xffCACACA), thickness: 1),
        _buildFAQItem(
          "Borem ipsum dolor sit amet, consectetur adipiscing elit vulputate libero et velit interdum, ac aliquet odio mattis.",
          "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed",
          1,
        ),
        const Divider(color: Color(0xffCACACA), thickness: 1),
        _buildFAQItem(
          "Borem ipsum dolor sit amet, consectetur adipiscing elit vulputate libero et velit interdum, ac aliquet odio mattis.",
          "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed",
          2,
        ),
        const Divider(color: Color(0xffCACACA), thickness: 1),
        _buildFAQItem(
          "Borem ipsum dolor sit amet, consectetur adipiscing elit vulputate libero et velit interdum, ac aliquet odio mattis.",
          "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed",
          3,
        ),
        const Divider(color: Color(0xffCACACA), thickness: 1),
        _buildFAQItem(
          "Borem ipsum dolor sit amet, consectetur adipiscing elit vulputate libero et velit interdum, ac aliquet odio mattis.",
          "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed",
          4,
        ),
        const Divider(color: Color(0xffCACACA), thickness: 1),
        _buildFAQItem(
          "Borem ipsum dolor sit amet, consectetur adipiscing elit vulputate libero et velit interdum, ac aliquet odio mattis.",
          "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed",
          5,
        ),
      ],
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
                      fontSize: 16,
                      color: const Color(0xff6A6A6A),
                    ),
                  ),
                ),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  size: 32,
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
                fontSize: 16,
                color: const Color(0xff6A6A6A),
              ),
            ),
          ),
        ],
      ],
    );
  }

}
