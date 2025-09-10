import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/task/models/faq_model.dart';
import 'package:flutter/material.dart';

class CommonFaqWidget extends StatefulWidget {
  const CommonFaqWidget({
    super.key,
    required this.faqList,
    this.title = "Frequently Asked Questions",
    this.showTitle = true,
    this.titleStyle,
    this.useExpansionTile = true,
    this.dividerColor = const Color(0xffCACACA),
    this.dividerThickness = 1.0,
    this.padding,
    this.backgroundColor,
    this.borderRadius,
    this.questionStyle,
    this.answerStyle,
    this.emptyWidget,
  });

  /// List of FAQ items to display
  final List<FaqModel> faqList;
  final String title;
  final bool showTitle;
  final TextStyle? titleStyle;
  final bool useExpansionTile;
  final Color dividerColor;
  final double dividerThickness;
  final EdgeInsets? padding;
  final Color? backgroundColor;
  final BorderRadius? borderRadius;
  final TextStyle? questionStyle;
  final TextStyle? answerStyle;
  final Widget? emptyWidget;

  @override
  State<CommonFaqWidget> createState() => _CommonFaqWidgetState();
}

class _CommonFaqWidgetState extends State<CommonFaqWidget> {
  int? expandedIndex;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: widget.padding,
      decoration: BoxDecoration(
        color: widget.backgroundColor,
        borderRadius: widget.borderRadius,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.showTitle) ...[
            Text(
              widget.title,
              style: widget.titleStyle ?? appTextTheme.titleMedium?.copyWith(
                color: const Color(0xff6A6A6A),
              ),
            ),
            verticalSpaceMedium,
          ],
          if (widget.faqList.isEmpty)
            widget.emptyWidget ?? const SizedBox.shrink()
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.faqList.length,
              separatorBuilder: (context, index) => Divider(
                color: widget.dividerColor,
                thickness: widget.dividerThickness,
              ),
              itemBuilder: (context, index) {
                final faq = widget.faqList[index];
                return ExpandableSection(
                  index: index,
                  expandedIndex: expandedIndex,
                  onToggle: (newIndex) {
                    setState(() {
                      expandedIndex = newIndex;
                    });
                  },
                  title: faq.question ?? "Question not available",
                  expandedText: faq.answer ?? "Answer not available",
                  questionStyle: widget.questionStyle,
                  answerStyle: widget.answerStyle,
                );
              },
            ),
        ],
      ),
    );
  }

}

/// Reusable expandable section widget (same as in FaqDialogWidget)
class ExpandableSection extends StatelessWidget {
  final int index;
  final int? expandedIndex;
  final Function(int) onToggle;
  final String title;
  final String expandedText;
  final TextStyle? questionStyle;
  final TextStyle? answerStyle;

  const ExpandableSection({
    super.key,
    required this.index,
    required this.expandedIndex,
    required this.onToggle,
    required this.title,
    required this.expandedText,
    this.questionStyle,
    this.answerStyle,
  });

  @override
  Widget build(BuildContext context) {
    final isExpanded = expandedIndex == index;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => onToggle(isExpanded ? -1 : index),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: questionStyle ?? appTextTheme.bodySmall?.copyWith(
                      color: const Color(0xff222222),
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
        if (isExpanded)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              expandedText,
              style: answerStyle ?? appTextTheme.headlineSmall?.copyWith(
                color: const Color(0xff6A6A6A),
              ),
            ),
          ),
      ],
    );
  }
}
