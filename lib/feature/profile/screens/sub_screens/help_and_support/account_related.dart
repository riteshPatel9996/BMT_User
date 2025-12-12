import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../../core/widgets/symmetric_padding.dart';
import '../../../provider/fetch_profile_faq_provider.dart';
import '../../../widgets/contact_details_widget.dart';

class AccountRelated extends ConsumerStatefulWidget {
  const AccountRelated({super.key});

  @override
  ConsumerState<AccountRelated> createState() => _AccountRelatedState();
}

class _AccountRelatedState extends ConsumerState<AccountRelated> {
  int? expandedIndex;

  @override
  Widget build(BuildContext context) {
    final faqAsync = ref.watch(fetchProfileFAQWithSearchProvider((
      key: FaqCategory.accountRelated.key,
      searchQuery: '',
    )));

    return Scaffold(
      body: SafeArea(
        child: SymmetricPadding(
          vertical: 24,
          horizontal: 16,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.arrow_back_ios_new_rounded,size: 16,color: AppColors.secondary,),
                      ),
                      horizontalSpaceTiny,
                      Text(
                        'Account related',
                        style: appTextTheme.titleSmall,
                      ),
                    ],
                  ),
                  verticalSpaceMedium,
                  faqAsync.when(
                    data: (faqs) => ListView.separated(
                      shrinkWrap: true,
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
                          title: faq.question ?? "No question available",
                          expandedText: faq.answer ?? "No answer available",
                        );
                      },
                    ),
                    loading: () => const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20.0),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    error: (error, stack) => Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 48,
                              color: Color(0xFF9E9E9E),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Failed to load FAQs',
                              style: appTextTheme.titleSmall?.copyWith(
                                color: const Color(0xff6A6A6A),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  verticalSpaceMedium,
                  Text(
                    'Need more help?',
                    style: appTextTheme.titleSmall?.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  verticalSpaceMedium,
                  const SupportButtonsWidget(),
                  verticalSpaceLarge
                ],
              ),
            ),
          ),
        ),
      );
  }
}

class ExpandableSection extends StatelessWidget {
  final int index;
  final int? expandedIndex;
  final ValueChanged<int?> onToggle;
  final String title;
  final String expandedText;

  const ExpandableSection({
    Key? key,
    required this.index,
    required this.expandedIndex,
    required this.onToggle,
    required this.title,
    required this.expandedText,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isExpanded = expandedIndex == index;

    return Column(
      children: [
        InkWell(
          onTap: () => onToggle(isExpanded ? null : index),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
              style: appTextTheme.headlineSmall?.copyWith(
                color: const Color(0xff2A2A2A),
              ),
                  ),
                ),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: const Color(0xff6A6A6A),
                ),
              ],
            ),
          ),
        ),
        if (isExpanded) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Text(
              expandedText,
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
