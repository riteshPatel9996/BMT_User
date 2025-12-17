import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/providers/search_provider.dart';
import 'package:bookmytask/feature/home/service/search_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:lottie/lottie.dart';

import '../../../core/constants/paths.dart';
import '../../../core/provider/guest_login_provider.dart';
import '../../../core/router/app_router.gr.dart';
import '../../auth/widgets/login_web_modal.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SearchBarHome extends ConsumerStatefulWidget {
  final VoidCallback? onCloseSearch;
  final SearchBarHomeController? controller;
  
  const SearchBarHome({super.key, this.onCloseSearch, this.controller});

  @override
  ConsumerState<SearchBarHome> createState() => _SearchBarHomeState();
}

class SearchBarHomeController {
  dynamic _state;
  
  void attach(dynamic state) {
    _state = state;
  }
  
  void detach() {
    _state = null;
  }
  
  void closeSearchBar() {
    _state?.closeSearchBar();
  }
}

class _SearchBarHomeState extends ConsumerState<SearchBarHome> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _showSearchResults = false;

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(_onFocusChange);
    widget.controller?.attach(this);
  }

  @override
  void dispose() {
    widget.controller?.detach();
    _searchController.dispose();
    _searchFocusNode.dispose();
    // Don't use ref in dispose - it can cause "Cannot use ref after widget was disposed" error
    // The provider will be reset when the widget is rebuilt
    super.dispose();
  }

  void _onFocusChange() {
    if (!_searchFocusNode.hasFocus && _searchController.text.isEmpty) {
      setState(() => _showSearchResults = false);
    }
  }

  void _onSearchChanged(String value) {
    setState(() =>
        _showSearchResults = value.isNotEmpty && _searchFocusNode.hasFocus);
  }

  void _onSearchTap() {
    setState(() => _showSearchResults = true);
    _searchFocusNode.requestFocus();
  }

  void _onSearchComplete() {
    setState(() => _showSearchResults = false);
    _searchFocusNode.unfocus();
    _searchController.clear();
  }

  void closeSearchBar() {
    setState(() => _showSearchResults = false);
    _searchFocusNode.unfocus();
    _searchController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final isMobileDevice = ref.watch(checkDeviceProvider);

    return Column(
      children: [
        // isTablet?
        _buildMobileSearchField(isMobile, isMobileDevice)
        //     : _buildWebSearchField(isMobile, isTablet, isMobileDevice),
        // if (_showSearchResults && _searchController.text.isNotEmpty && kIsWeb)
        //   _buildSearchResults(),
      ],
    );
  }

  Widget _buildMobileSearchField(bool isMobile, bool isMobileDevice) {
    final fontSize = isMobile ? 16.0 : 20.0;

    return SizedBox(
      height: _searchController.text.isNotEmpty ? 300 : 60,
      child: Stack(
        children: [
          if (_showSearchResults && _searchController.text.isNotEmpty)
            Positioned(
                top: -9.5,
                left: 0,
                right: 0,
                bottom: 0,
                child: _buildSearchResults()),
          TextField(
            controller: _searchController,
            focusNode: _searchFocusNode,
            onTap: _onSearchTap,
            onChanged: _onSearchChanged,
            style: appTextTheme.displayMedium?.copyWith(
              color: Colors.black,
              fontSize: fontSize,
            ),
            decoration: InputDecoration(
              hintText: 'Try searching for "electrical"',
              prefixIcon: _buildPrefixIcon(isMobileDevice),
              hintStyle: appTextTheme.displayMedium?.copyWith(
                color: const Color(0xff6A6A6A),
                fontSize: fontSize,
              ),
              border: _buildBorder(),
              enabledBorder: _buildBorder(),
              focusedBorder: _buildBorder(),
              disabledBorder: _buildBorder(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrefixIcon(bool isMobileDevice) {
    // Purple search icon circle like in the design
    return Padding(
        padding: const EdgeInsets.all(8.0),
        child: SvgPicture.asset(SvgPaths.searchIcon));
  }

  OutlineInputBorder _buildBorder() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(32),
      borderSide: const BorderSide(color: AppColors.orangeColor, width: 2),
    );
  }

  Widget _buildSearchResults() {
    return Consumer(
      builder: (context, ref, child) {
        final searchResultsAsync =
            ref.watch(searchProvider(_searchController.text));
        return Container(
          margin: const EdgeInsets.only(top: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: AppColors.orangeColor,
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: searchResultsAsync.when(
            loading: () => const SearchLoadingWidget(),
            error: (error, _) => SearchErrorWidget(error: error.toString()),
            data: (searchResults) => SearchResultsList(
              searchResults: searchResults,
              searchQuery: _searchController.text,
              onSearchComplete: _onSearchComplete,
            ),
          ),
        );
      },
    );
  }
}

class SearchLoadingWidget extends StatelessWidget {
  const SearchLoadingWidget();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: Lottie.asset(
          'assets/animations/processingloader.json',
          width: 160,
          height: 160,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

class SearchErrorWidget extends StatelessWidget {
  final String error;

  const SearchErrorWidget({required this.error});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Text(
        'Error: $error',
        style: appTextTheme.bodyMedium?.copyWith(color: Colors.red),
      ),
    );
  }
}

class _RequestServiceWidget extends ConsumerWidget {
  final String searchQuery;
  final VoidCallback onSearchComplete;

  const _RequestServiceWidget({
    required this.searchQuery,
    required this.onSearchComplete,
  });

  @override
  Widget build(BuildContext context,WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.only(left: 9, right: 9, top: 20, bottom: 27),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          verticalSpaceLarge,
          // Main message in bold purple text
          Text(
            'Your task may be unique, and that\'s a challenge we accept!',
            style: appTextTheme.bodyMedium?.copyWith(
              color: AppColors.primary,
            ),
            textAlign: TextAlign.start,
          ),
          verticalSpaceRegular,
          Text(
            'Just send us a request, and we\'ll match you with the right Taskman to get it done.',
            style: appTextTheme.bodySmall?.copyWith(
              color: AppColors.secondary, // Grey color
            ),
            textAlign: TextAlign.start,
          ),
          verticalSpaceRegular,
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                onSearchComplete();
                if (kIsWeb) {
                  final isLoggedIn = ref.read(isLoggedInProvider);
                  if (isLoggedIn) {
                        context.router.push(const RequestServiceRoute());
                  } else {
                    showDialog(
                      context: context,
                      builder: (context) => const LoginWebModal(),
                    );
                  }
                } else {
                if (AuthGuard.requireAuth(context, ref)) {
                  context.router.push(const RequestServiceRoute());
                }
              }},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6B2C91), // Purple background
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(32),
                ),
                elevation: 0,
              ),
              child: Text('Request a service', style: appTextTheme.bodyMedium),
            ),
          ),
        ],
      ),
    );
  }
}

class SearchResultsList extends ConsumerWidget {
  final List<Map<String, dynamic>> searchResults;
  final String searchQuery;
  final VoidCallback onSearchComplete;

  const SearchResultsList({
    required this.searchResults,
    required this.searchQuery,
    required this.onSearchComplete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (searchResults.isEmpty) {
      return _RequestServiceWidget(
        searchQuery: searchQuery,
        onSearchComplete: onSearchComplete,
      );
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 400),
      child: Column(
        children: [
          const SizedBox(height: 62),
          Expanded(
            child: ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: searchResults.length,
              itemBuilder: (context, index) {
                // Reorder: services first, categories last
                final reordered = [
                  ...searchResults.where((e) => e['type'] != "category"),
                  ...searchResults.where((e) => e['type'] == "category"),
                ];

                final result = reordered[index];

                if (result['type'] == "category") {
                  return Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: GradientCategoryButton(
                      categoryName: result['name'],
                      onPressed: () {
                        ref.read(searchServiceProvider).handleSearchResultTap(
                              type: result['type'],
                              id: result['id'],
                              name: result['name'],
                              object: result['object'],
                              context: context,
                              onSearchComplete: onSearchComplete,
                            );
                      },
                    ),
                  );
                } else {
                  return SearchResultItem(
                    result: result,
                    onSearchComplete: onSearchComplete,
                    searchQuery: searchQuery,
                  );
                }
              },
            ),
          )
        ],
      ),
    );
  }
}

class GradientCategoryButton extends StatelessWidget {
  final String categoryName;
  final VoidCallback onPressed;

  const GradientCategoryButton({
    super.key,
    required this.categoryName,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width: 326, // Fixed width from Figma
          padding: const EdgeInsets.all(8), // Padding from Figma
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFFFFBB00), // #FFBB00
                Color(0xFFFF9800), // #FF9800
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(8), // Radius 8px
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(
                size: 24,
                Icons.build, // Example icon (hammer/wrench)
                color: Colors.white,
              ),
              const SizedBox(width: 7), // Gap from Figma
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Explore all our services for",
                        style:
                            appTextTheme.displaySmall?.copyWith(fontSize: kIsWeb ? 10 : 10.sp)),
                    Text(categoryName,
                        style: appTextTheme.bodySmall
                            ?.copyWith(color: AppColors.buttonTextColor)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SearchResultItem extends ConsumerWidget {
  final Map<String, dynamic> result;
  final VoidCallback onSearchComplete;
  final String searchQuery;

  const SearchResultItem({
    required this.result,
    required this.onSearchComplete,
    required this.searchQuery,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchService = ref.read(searchServiceProvider);

    if (!searchService.isValidSearchResult(result)) {
      return const SizedBox.shrink();
    }

    final type = searchService.getSearchResultType(result);
    final id = searchService.getSearchResultId(result);
    final name = searchService.getSearchResultDisplayName(result);
    final object = searchService.getSearchResultObject(result);
    final categoryName = object?['categories']?[0]?['name'] ?? '';

    if (id == null) {
      return const SizedBox.shrink();
    }

    return SearchResultTile(
      name: name,
      categoryName: categoryName,
      onTap: () {
        searchService.handleSearchResultTap(
          type: type,
          id: id,
          name: name,
          object: object,
          context: context,
          onSearchComplete: onSearchComplete,
        );
      },
      searchQuery: searchQuery,
    );
  }
}

class SearchResultTile extends StatefulWidget {
  final String name;
  final String categoryName;
  final VoidCallback onTap;
  final String searchQuery;

  const SearchResultTile({
    required this.name,
    required this.categoryName,
    required this.onTap,
    required this.searchQuery,
  });

  @override
  State<SearchResultTile> createState() => _SearchResultTileState();
}

class _SearchResultTileState extends State<SearchResultTile> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: InkWell(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isHovered
                ? AppColors.orangeColor.withOpacity(0.05)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              // Orange icon/bullet
              Container(
                margin: const EdgeInsets.only(right: 12),
                child: const Icon(Icons.electric_bolt,
                    color: AppColors.orangeColor, size: 16),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCategoryText(),
                    const SizedBox(height: 2),
                    _buildServiceNameText(),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: AppColors.orangeColor,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryText() {
    return Text(
      widget.categoryName,
      style: appTextTheme.bodySmall?.copyWith(
        color: AppColors.secondary,
        fontSize: kIsWeb ? 10 : 10.sp,
      ),
    );
  }

  Widget _buildServiceNameText() {
    // If no search query, return normal text
    if (widget.searchQuery.isEmpty) {
      return _buildNormalText();
    }

    // Find the match (case insensitive)
    final query = widget.searchQuery.toLowerCase();
    final name = widget.name.toLowerCase();
    final matchIndex = name.indexOf(query);

    // If no match found, return normal text
    if (matchIndex == -1) {
      return _buildNormalText();
    }

    // Split text into parts and highlight the match
    final beforeMatch = widget.name.substring(0, matchIndex);
    final match = widget.name.substring(matchIndex, matchIndex + query.length);
    final afterMatch = widget.name.substring(matchIndex + query.length);

    return RichText(
      text: TextSpan(
        children: [
          if (beforeMatch.isNotEmpty)
            _buildTextSpan(beforeMatch, AppColors.secondary),
          _buildTextSpan(match, AppColors.orangeColor, isBold: true),
          if (afterMatch.isNotEmpty)
            _buildTextSpan(afterMatch, AppColors.secondary),
        ],
      ),
    );
  }

  Widget _buildNormalText() {
    return Text(
      widget.name,
      style: appTextTheme.bodyMedium?.copyWith(
        fontWeight: FontWeight.w400,
        color: AppColors.greyColor2,
      ),
    );
  }

  TextSpan _buildTextSpan(String text, Color color, {bool isBold = false}) {
    return TextSpan(
      text: text,
      style: appTextTheme.bodyMedium?.copyWith(
          fontWeight: isBold ? FontWeight.bold : FontWeight.w400,
          color: color,
          fontSize: kIsWeb ? 16 : 16.sp),
    );
  }
}
