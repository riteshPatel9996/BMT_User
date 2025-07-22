import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/feature/home/providers/search_provider.dart';
import 'package:bookmytask/feature/home/service/search_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';

class SearchBarHome extends ConsumerStatefulWidget {
  const SearchBarHome({super.key});

  @override
  ConsumerState<SearchBarHome> createState() => _SearchBarHomeState();
}

class _SearchBarHomeState extends ConsumerState<SearchBarHome> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _showSearchResults = false;

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    ref.read(selectedSearchResultProvider.notifier).state = null;
    super.dispose();
  }

  void _onFocusChange() {
    if (!_searchFocusNode.hasFocus && _searchController.text.isEmpty) {
      setState(() => _showSearchResults = false);
    }
  }

  void _onSearchChanged(String value) {
    setState(() => _showSearchResults = value.isNotEmpty && _searchFocusNode.hasFocus);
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

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final isMobileDevice = ref.watch(checkDeviceProvider);

    return Column(
      children: [
        isTablet
            ? _buildMobileSearchField(isMobile, isMobileDevice)
            : _buildWebSearchField(isMobile, isTablet, isMobileDevice),
        if (_showSearchResults && _searchController.text.isNotEmpty)
          _buildSearchResults(),
      ],
    );
  }

  Widget _buildWebSearchField(bool isMobile, bool isTablet, bool isMobileDevice) {
    final fontSize = isMobile ? 16.0 : isTablet ? 20.0 : 24.0;

    return TextField(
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
        suffixIcon: _buildSuffixIcon(isMobileDevice),
        hintStyle: appTextTheme.displayMedium?.copyWith(
          color: const Color(0xff6A6A6A),
          fontSize: fontSize,
        ),
        border: _buildBorder(),
        enabledBorder: _buildBorder(),
        focusedBorder: _buildBorder(),
        disabledBorder: _buildBorder(),
      ),
    );
  }

  Widget _buildMobileSearchField(bool isMobile, bool isMobileDevice) {
    final fontSize = isMobile ? 16.0 : 20.0;

    return TextField(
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
        suffixIcon: _buildSuffixIcon(isMobileDevice),
        hintStyle: appTextTheme.displayMedium?.copyWith(
          color: const Color(0xff6A6A6A),
          fontSize: fontSize,
        ),
        border: _buildBorder(),
        enabledBorder: _buildBorder(),
        focusedBorder: _buildBorder(),
        disabledBorder: _buildBorder(),
      ),
    );
  }

  Widget _buildPrefixIcon(bool isMobileDevice) {
    if (isMobileDevice) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: SvgPicture.asset(
          SvgPaths.searchIcon,
          width: 40,
          height: 40,
        ),
      );
    }

    return const Padding(
      padding: EdgeInsets.only(top: 12, bottom: 12, left: 26, right: 10),
      child: Icon(
        Icons.search,
        size: 40,
        color: AppColors.greyColor2,
      ),
    );
  }

  Widget? _buildSuffixIcon(bool isMobileDevice) {
    if (isMobileDevice) return null;

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: SvgPicture.asset(
        SvgPaths.searchIcon,
        width: 48,
        height: 48,
      ),
    );
  }

  OutlineInputBorder _buildBorder() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(50),
      borderSide: const BorderSide(color: AppColors.orangeColor, width: 1.5),
    );
  }

  Widget _buildSearchResults() {
    return Consumer(
      builder: (context, ref, child) {
        final searchResultsAsync = ref.watch(searchProvider(_searchController.text));

        return Container(
          margin: const EdgeInsets.only(top: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: searchResultsAsync.when(
            loading: () => const _SearchLoadingWidget(),
            error: (error, _) => _SearchErrorWidget(error: error.toString()),
            data: (searchResults) => _SearchResultsList(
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

class _SearchLoadingWidget extends StatelessWidget {
  const _SearchLoadingWidget();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: const Center(child: CircularProgressIndicator()),
    );
  }
}

class _SearchErrorWidget extends StatelessWidget {
  final String error;

  const _SearchErrorWidget({required this.error});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Text(
        'Error: $error',
        style: appTextTheme.bodyMedium?.copyWith(color: Colors.red),
      ),
    );
  }
}

class _SearchResultsList extends ConsumerWidget {
  final List<Map<String, dynamic>> searchResults;
  final String searchQuery;
  final VoidCallback onSearchComplete;

  const _SearchResultsList({
    required this.searchResults,
    required this.searchQuery,
    required this.onSearchComplete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (searchResults.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        child: Text(
          'No results found for "$searchQuery"',
          style: appTextTheme.bodyMedium?.copyWith(color: AppColors.greyColor2),
        ),
      );
    }

    return Container(
      constraints: const BoxConstraints(maxHeight: 300),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: searchResults.length,
        itemBuilder: (context, index) {
          final result = searchResults[index];
          return _SearchResultItem(
            result: result,
            isLast: index == searchResults.length - 1,
            onSearchComplete: onSearchComplete,
            searchQuery: searchQuery,
          );
        },
      ),
    );
  }
}

class _SearchResultItem extends ConsumerWidget {
  final Map<String, dynamic> result;
  final bool isLast;
  final VoidCallback onSearchComplete;
  final String searchQuery;

  const _SearchResultItem({
    required this.result,
    required this.isLast,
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

    if (id == null) {
      return const SizedBox.shrink();
    }

    return _SearchResultTile(
      name: name,
      isLast: isLast,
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

class _SearchResultTile extends StatefulWidget {
  final String name;
  final bool isLast;
  final VoidCallback onTap;
  final String searchQuery;

  const _SearchResultTile({
    required this.name,
    required this.isLast,
    required this.onTap,
    required this.searchQuery,
  });

  @override
  State<_SearchResultTile> createState() => _SearchResultTileState();
}

class _SearchResultTileState extends State<_SearchResultTile> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: isHovered ? AppColors.orangeColor.withOpacity(0.3) : Colors.transparent,
          border: Border(
            bottom: widget.isLast ? BorderSide.none : BorderSide(
              color: Colors.grey.withOpacity(0.2),
              width: 0.5,
            ),
          ),
        ),
        child: InkWell(
          onTap: widget.onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: _buildHighlightedText(),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  color: AppColors.secondary,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHighlightedText() {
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
          if (beforeMatch.isNotEmpty) _buildTextSpan(beforeMatch, AppColors.secondary),
          _buildTextSpan(match, Colors.black),
          if (afterMatch.isNotEmpty) _buildTextSpan(afterMatch, AppColors.secondary),
        ],
      ),
    );
  }

  Widget _buildNormalText() {
    return Text(
      widget.name,
      style: appTextTheme.bodyMedium?.copyWith(
        fontWeight: FontWeight.w500,
        color: AppColors.secondary,
      ),
    );
  }

  TextSpan _buildTextSpan(String text, Color color) {
    return TextSpan(
      text: text,
      style: appTextTheme.bodyMedium?.copyWith(
        fontWeight: FontWeight.w500,
        color: color,
      ),
    );
  }
}