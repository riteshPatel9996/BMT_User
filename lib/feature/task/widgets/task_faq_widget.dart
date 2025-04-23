import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/task/providers/fetch_faq_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TaskFaqWidget extends ConsumerStatefulWidget {
  const TaskFaqWidget({
    required this.serviceId,
    super.key,
  });

  final int serviceId;

  @override
  ConsumerState<TaskFaqWidget> createState() => _TaskFaqWidgetState();
}

class _TaskFaqWidgetState extends ConsumerState<TaskFaqWidget> {
  // Track expanded state for each FAQ item
  Map<int, bool> expandedItems = {};

  @override
  Widget build(BuildContext context) {
    final faqData = ref.watch(faqProvider(widget.serviceId));

    return faqData.when(
      data: (faqs) {
        if (faqs.isEmpty) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xffF2F2F2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Frequently Asked Questions",
                  style: appTextTheme.titleMedium,
                ),
                verticalSpaceMedium,
                if (faqs.isEmpty)
                  Center(
                    child: Text(
                      "No FAQs available for this service.",
                      style: appTextTheme.bodySmall?.copyWith(
                        color: const Color(0xff6A6A6A),
                      ),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: faqs.length,
                    itemBuilder: (context, index) {
                      final faq = faqs[index];
                      expandedItems[index] ??= false;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            onTap: () {
                              setState(() {
                                expandedItems[index] = !expandedItems[index]!;
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      faq.question ?? "Unknown Question",
                                      style: appTextTheme.headlineSmall?.copyWith(
                                        color: const Color(0xff6A6A6A),
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    expandedItems[index]!
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    color: const Color(0xff6A6A6A),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (expandedItems[index]!)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Text(
                                faq.answer ?? "No answer available",
                                style: appTextTheme.headlineSmall?.copyWith(
                                  color: const Color(0xff6A6A6A),
                                ),
                              ),
                            ),
                          // Add a divider between FAQ items (except after the last one)
                          if (index < faqs.length - 1)
                            const Divider(color: Color(0xFFE0E0E0)),
                        ],
                      );
                    },
                  ),
              ],
            ),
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
}