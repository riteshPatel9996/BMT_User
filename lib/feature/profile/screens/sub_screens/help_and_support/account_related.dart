import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../../core/widgets/symmetric_padding.dart';
import '../../../widgets/contact_details_widget.dart';

class AccountRelated extends StatefulWidget {
  const AccountRelated({super.key});

  @override
  State<AccountRelated> createState() => _AccountRelatedState();
}

class _AccountRelatedState extends State<AccountRelated> {
  int? expandedIndex;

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
              Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Color(0xff6A6A6A),
                    ),
                  ),
                  Text(
                    'Account related',
                    style: appTextTheme.titleSmall,
                  ),
                ],
              ),
              verticalSpaceMedium,
              Expanded(
                child: ListView.separated(
                  itemCount: 7,
                  separatorBuilder: (context, index) => const Divider(
                    color: Color(0xffCACACA),
                    thickness: 1,
                  ),
                  itemBuilder: (context, index) {
                    return ExpandableSection(
                      index: index,
                      expandedIndex: expandedIndex,
                      onToggle: (newIndex) {
                        setState(() {
                          expandedIndex = newIndex;
                        });
                      },
                      title:
                          "Torem ipsum dolor sit amet, consectetur adipiscing elit.",
                      expandedText:
                          "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed ",
                    );
                  },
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
