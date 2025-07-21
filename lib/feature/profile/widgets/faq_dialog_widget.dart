import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/profile/provider/fetch_profile_faq_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

class FaqDialogWidget extends ConsumerStatefulWidget {
  final FaqCategory category;
  final String iconPath;

  const FaqDialogWidget({
    super.key,
    required this.category,
    required this.iconPath,
  });

  @override
  ConsumerState<FaqDialogWidget> createState() => _FaqDialogWidgetState();
}

class _FaqDialogWidgetState extends ConsumerState<FaqDialogWidget> {
  int? expandedIndex;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final faqAsync = ref.watch(fetchProfileFAQWithSearchProvider((
      key: widget.category.key,
      searchQuery: _searchQuery,
    )));

    return CommonWebModalSheet(
      child: SizedBox(
        width: MediaQuery.of(context).size.width*.5,
        height: MediaQuery.of(context).size.height*.5,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SvgPicture.asset(
                  widget.iconPath,
                  color: const Color(0xffCACACA),
                ),
                const SizedBox(width: 12),
                Text(
                  widget.category.displayName,
                  style: appTextTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Search Bar
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE0E0E0)),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                    // Reset expanded index when searching
                    if (value.isNotEmpty) {
                      expandedIndex = null;
                    }
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search questions...',
                  hintStyle: const TextStyle(
                    color: Color(0xFF9E9E9E),
                    fontSize: 14,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFF9E9E9E),
                    size: 20,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.clear,
                            color: Color(0xFF9E9E9E),
                            size: 20,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                            });
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: faqAsync.when(
                data: (faqs) {
                  if (faqs.isEmpty && _searchQuery.isEmpty) {
                    return const Center(
                      child: Text(
                        'No FAQs available for this category.',
                        style: TextStyle(color: Color(0xff6A6A6A)),
                      ),
                    );
                  }
                  
                  if (faqs.isEmpty && _searchQuery.isNotEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.search_off,
                            size: 48,
                            color: Color(0xFF9E9E9E),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No questions found for "${_searchQuery}"',
                            style: const TextStyle(
                              color: Color(0xff6A6A6A),
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Try searching with different keywords',
                            style: TextStyle(
                              color: Color(0xFF9E9E9E),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.separated(
                    itemCount: faqs.length,
                    separatorBuilder: (context, index) => const Divider(
                      color: Color(0xffCACACA),
                      thickness: 1,
                    ),
                    itemBuilder: (context, index) {
                      final faq = faqs[index];
                      return ExpandableSection(
                        index: index,
                        expandedIndex: expandedIndex,
                        onToggle: (newIndex) {
                          setState(() {
                            expandedIndex = newIndex;
                          });
                        },
                        title: faq.question ?? "Unknown Question",
                        expandedText: faq.answer ?? "No answer available",
                      );
                    },
                  );
                },
                loading: () => const Center(
                  child: CircularProgressIndicator(),
                ),
                error: (error, stackTrace) => Center(
                  child: Text(
                    'Error loading FAQs: ${error.toString()}',
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ExpandableSection extends StatelessWidget {
  final int index;
  final int? expandedIndex;
  final Function(int) onToggle;
  final String title;
  final String expandedText;

  const ExpandableSection({
    super.key,
    required this.index,
    required this.expandedIndex,
    required this.onToggle,
    required this.title,
    required this.expandedText,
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
        if (isExpanded)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              expandedText,
              style: appTextTheme.bodySmall?.copyWith(
                color: const Color(0xff6A6A6A),
              ),
            ),
          ),
      ],
    );
  }
} 