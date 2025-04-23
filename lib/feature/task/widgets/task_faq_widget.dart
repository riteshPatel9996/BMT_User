import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/task/providers/fetch_faq_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TaskFaqWidget extends StatelessWidget {
  const TaskFaqWidget({
    required this.serviceId,
    super.key,
  });

  final int serviceId;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xffF2F2F2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: FaqBodyWidget(serviceId: serviceId),
      ),
    );
  }
}

class FaqBodyWidget extends ConsumerStatefulWidget {
  const FaqBodyWidget({
    required this.serviceId,
    super.key,
  });

  final int serviceId;

  @override
  ConsumerState<FaqBodyWidget> createState() => _FaqWidgetState();
}

class _FaqWidgetState extends ConsumerState<FaqBodyWidget> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final faqData = ref.watch(faqProvider(widget.serviceId));

    return faqData.when(
      data: (faq) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Frequently Asked Questions",
                style: appTextTheme.titleMedium,
              ),
              verticalSpaceMedium,
              if (faq.question == null || faq.question!.isEmpty)
                Center(
                  child: Text(
                    "No FAQs available for this service.",
                    style: appTextTheme.bodySmall?.copyWith(
                      color: const Color(0xff6A6A6A),
                    ),
                  ),
                )
              else
                _buildFAQItem(
                  faq.question ?? "Unknown Question",
                  faq.answer ?? "No answer available",
                ),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Text(
          "Error loading FAQs: ${error.toString()}",
          style: appTextTheme.bodySmall?.copyWith(color: Colors.red),
        ),
      ),
    );
  }

  Widget _buildFAQItem(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () {
            setState(() {
              isExpanded = !isExpanded;
            });
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: appTextTheme.headlineSmall?.copyWith(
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
        if (isExpanded)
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
    );
  }
}
