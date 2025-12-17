import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/feature/profile/provider/fetch_profile_faq_provider.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/wallet_widget.dart';
import 'package:bookmytask/feature/profile/widgets/faq_dialog_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utility/design_utility.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HelpAndSupportWeb extends ConsumerStatefulWidget {
  final VoidCallback? onWalletTap;
  final VoidCallback? onReferEarnTap;
  
  const HelpAndSupportWeb({super.key, this.onWalletTap, this.onReferEarnTap});

  @override
  ConsumerState<HelpAndSupportWeb> createState() => _HelpAndSupportWebState();
}

class _HelpAndSupportWebState extends ConsumerState<HelpAndSupportWeb> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int? expandedIndex;
  List<dynamic> _cachedSearchResults = [];
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          isMobile || isTablet ? verticalSpaceRegular : const SizedBox.shrink(),
          WalletScreenWidgets(
            onWalletTap: widget.onWalletTap,
            onReferEarnTap: widget.onReferEarnTap,
          ),
          verticalSpaceSemiLarge,
          _buildSupportCard(
            isMobile: isMobile,
            icon: Icons.phone_outlined,
            title: "Call your personal relationship manager",
            content: "Ashish Dave | +91 82938 39384",
          ),
          verticalSpaceRegular,
          _buildSupportCard(
            isMobile: isMobile,
            icon: SvgPaths.checklistPurple,
            title: "Chat with us",
            content: "Next support executive is available in 2 min",
          ),
          verticalSpaceSemiLarge,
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
                // Trigger search when query changes
                if (value.isNotEmpty) {
                  _performSearch(value);
                } else {
                  setState(() {
                    _cachedSearchResults = [];
                    _isSearching = false;
                  });
                }
              },
              decoration: InputDecoration(
                hintText: 'Search all FAQs...',
                hintStyle:  TextStyle(
                  color: Color(0xFF9E9E9E),
                  fontSize: kIsWeb ? 14 : 14.sp,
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
                      _cachedSearchResults = [];
                      _isSearching = false;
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
          verticalSpaceSemiLarge,
          // Show search results if there's a search query
          if (_searchQuery.isNotEmpty) ...[
            _buildSearchResults(),
            verticalSpaceSemiLarge,
          ],
          // // Help Categories
          _buildHelpCategory(
            isTablet: isTablet,
            isMobile: isMobile,
            icon: SvgPaths.person,
            title: FaqCategory.accountRelated.displayName,
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => const FaqDialogWidget(
                  category: FaqCategory.accountRelated,
                  iconPath: SvgPaths.person,
                ),
              );
            },
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Divider(
              color: Color(
                0xFFCACACA,
              ),
              height: 0,
            ),
          ),
          _buildHelpCategory(
            isTablet: isTablet,
            isMobile: isMobile,
            icon: SvgPaths.book,
            title: FaqCategory.gettingYourTaskDone.displayName,
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => const FaqDialogWidget(
                  category: FaqCategory.gettingYourTaskDone,
                  iconPath: SvgPaths.book,
                ),
              );
            },
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Divider(
              color: Color(
                0xFFCACACA,
              ),
              height: 0,
            ),
          ),
          _buildHelpCategory(
            isTablet: isTablet,
            isMobile: isMobile,
            icon: SvgPaths.wallet,
            title: FaqCategory.paymentAndBilling.displayName,
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => const FaqDialogWidget(
                  category: FaqCategory.paymentAndBilling,
                  iconPath: SvgPaths.wallet,
                ),
              );
            },
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Divider(
              color: Color(
                0xFFCACACA,
              ),
              height: 0,
            ),
          ),
          _buildHelpCategory(
            isTablet: isTablet,
            isMobile: isMobile,
            icon: SvgPaths.tickIcon,
            title: FaqCategory.clubMembership.displayName,
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => const FaqDialogWidget(
                  category: FaqCategory.clubMembership,
                  iconPath: SvgPaths.tickIcon,
                ),
              );
            },
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Divider(
              color: Color(
                0xFFCACACA,
              ),
              height: 0,
            ),
          ),
          _buildHelpCategory(
            isTablet: isTablet,
            isMobile: isMobile,
            icon: SvgPaths.local_police,
            title: FaqCategory.bmtAssurance.displayName,
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => const FaqDialogWidget(
                  category: FaqCategory.bmtAssurance,
                  iconPath: SvgPaths.local_police,
                ),
              );
            },
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Divider(
              color: Color(
                0xFFCACACA,
              ),
              height: 0,
            ),
          ),
          _buildHelpCategory(
            isTablet: isTablet,
            isMobile: isMobile,
            icon: SvgPaths.group,
            title: "Our warranty",
            onTap: () {},
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Divider(
              color: Color(
                0xFFCACACA,
              ),
              height: 0,
            ),
          ),
          _buildHelpCategory(
            isTablet: isTablet,
            isMobile: isMobile,
            icon: SvgPaths.error,
            title: "Other queries",
            onTap: () {},
          ),
          verticalSpaceRegular,
        ],
      ),
    );
  }

  Future<void> _performSearch(String query) async {
    setState(() {
      _isSearching = true;
    });
    
    try {
      final results = await _searchAllCategories();
      setState(() {
        _cachedSearchResults = results;
        _isSearching = false;
      });
    } catch (e) {
      setState(() {
        _isSearching = false;
      });
      print('Search error: $e');
    }
  }

  Widget _buildSearchResults() {
    if (_isSearching) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_cachedSearchResults.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              const Icon(
                Icons.search_off,
                size: 48,
                color: Color(0xFF9E9E9E),
              ),
              const SizedBox(height: 16),
              Text(
                'No results found for "${_searchQuery}"',
                style:  TextStyle(
                  color: Color(0xff6A6A6A),
                  fontSize: kIsWeb ? 16 : 16.sp,
                ),
              ),
              const SizedBox(height: 8),
               Text(
                'Try searching with different keywords',
                style: TextStyle(
                  color: Color(0xFF9E9E9E),
                  fontSize: kIsWeb ? 14 : 14.sp,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Search Results for "${_searchQuery}"',
          style: appTextTheme.titleMedium?.copyWith(
          ),
        ),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _cachedSearchResults.length,
          separatorBuilder: (context, index) => const Divider(
            color: Color(0xffCACACA),
            thickness: 1,
          ),
          itemBuilder: (context, index) {
            final faq = _cachedSearchResults[index];
            return _buildExpandableFaq(index, faq);
          },
        ),
      ],
    );
  }

  Widget _buildExpandableFaq(int index, dynamic faq) {
    final isExpanded = expandedIndex == index;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
                    faq['question'] ?? "Unknown Question",
                      style:appTextTheme.bodySmall?.copyWith(color:Color(0xff222222))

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
              faq['answer'] ?? "No answer available",
                style:appTextTheme.headlineSmall?.copyWith(color:AppColors.secondary)

            ),
          ),
      ],
    );
  }

  Future<List<dynamic>> _searchAllCategories() async {
    final allResults = <dynamic>[];
    
    for (final category in FaqCategory.values) {
      try {
        final result = await ref.read(fetchProfileFAQWithSearchProvider((
          key: category.key,
          searchQuery: _searchQuery,
        )).future);
        
        // Add category info to each result
        for (final faq in result) {
          allResults.add({
            'question': faq.question,
            'answer': faq.answer,
            'category': category.displayName,
            'categoryKey': category.key,
          });
        }
      } catch (e) {
        // Continue with other categories even if one fails
        print('Error searching category ${category.key}: $e');
      }
    }
    
    return allResults;
  }

  Widget _buildSupportCard(
      {required dynamic icon,
      required String title,
      required String content,
      required bool isMobile,
      }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0XFFCACACA),
            ),

            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: icon is IconData 
                  ? Icon(icon, size: 24, color: Colors.white)
                  : SvgPicture.asset(
                      icon,
                      color: Colors.white,
                      height: 24,
                      width: 24,
                    ),
              ),
            ),
          ),
          horizontalSpaceSmall,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: appTextTheme.bodyMedium?.copyWith(
                    fontSize: isMobile ? 16 : 18, color: Colors.black),
              ),
              isMobile ? verticalSpaceSmall : verticalSpaceSmall,
              content.contains("+91 82938 39384") 
                ? RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: "Ashish Dave | ",
                          style: appTextTheme.titleSmall?.copyWith(
                            color: const Color(0xFF6A6A6A),
                            fontSize: isMobile ? 14 : 16,
                          ),
                        ),
                        TextSpan(
                          text: "+91 82938 39384",
                          style: appTextTheme.titleSmall?.copyWith(
                            color: const Color(0xFF6A6A6A),
                            fontSize: isMobile ? 14 : 16,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                  )
                : Text(
                    content,
                    style: appTextTheme.titleSmall?.copyWith(
                        color: const Color(0xFF6A6A6A),
                        fontSize: isMobile ? 14 : 16),
                  ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHelpCategory({
    required String icon,
    required String title,
    required VoidCallback onTap,
    required bool isMobile,
    required bool isTablet,

  }) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          SvgPicture.asset(
            icon,
            color: const Color(0xffCACACA),
            height:isMobile ? 26: isTablet? 28: 30,
            width:isMobile ? 26: isTablet? 28:  30,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: appTextTheme.displayMedium
                  ?.copyWith(color: const Color(0xff6A6A6A), fontSize: isMobile ? 18: isTablet? 20: 22),
            ),
          ),
           Icon(
            Icons.arrow_forward_ios,
            color: const Color(0xff6A6A6A),
            size:isMobile ? 18: 20,
          ),
        ],
      ),
    );
  }
}
