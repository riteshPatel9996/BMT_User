import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/profile/provider/fetch_address_provider.dart';
import 'package:bookmytask/feature/profile/widgets/add_new_address_sheet.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final selectedAddressIndexProvider =
    StateProvider.autoDispose<int?>((ref) => null);

class SavedAddressModelSheet extends StatefulWidget {
  const SavedAddressModelSheet({
    super.key,
    this.selectedAddressId,
    this.title,
  });

  final int? selectedAddressId;
  final String? title;

  @override
  State<SavedAddressModelSheet> createState() => _SavedAddressModelSheetState();
}

class _SavedAddressModelSheetState extends State<SavedAddressModelSheet> {
  final DraggableScrollableController _controller =
      DraggableScrollableController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return SavedAddressContent(scrollController: _scrollController);
    }
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.7,
        maxChildSize: 0.94,
        snap: true,
        snapSizes: const [0.7, 0.94],
        controller: _controller,
        builder: (context, scrollController) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -28,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    width: 48,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
              SavedAddressContent(
                scrollController: scrollController,
              ),
            ],
          );
        },
      ),
    );
  }
}

class SavedAddressContent extends ConsumerStatefulWidget {
  const SavedAddressContent({
    required this.scrollController,
    super.key,
    this.selectedAddressId,
    this.title,
  });
  final ScrollController scrollController;
  final int? selectedAddressId;
  final String? title;

  @override
  ConsumerState<SavedAddressContent> createState() =>
      _SavedAddressContentState();
}

class _SavedAddressContentState extends ConsumerState<SavedAddressContent> {
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeSelection();
    });
  }

  void _initializeSelection() async {
    if (_initialized) return;
    _initialized = true;

    try {
      final addresses = await ref.read(addressProvider.future);
      if (addresses.isEmpty) return;
      if (widget.selectedAddressId != null) {
        final index =
            addresses.indexWhere((a) => a.id == widget.selectedAddressId);
        ref.read(selectedAddressIndexProvider.notifier).state =
            index >= 0 ? index : 0;
        return;
      } else {
        final bookingAddress = ref.read(bookingProvider).address;
        if (bookingAddress != null) {
          final index = addresses.indexWhere((a) => a.id == bookingAddress.id);
          if (index != -1) {
            ref.read(selectedAddressIndexProvider.notifier).state = index;
            return;
          }
        }
        if (mounted) {
          ref.read(selectedAddressIndexProvider.notifier).state =
              widget.selectedAddressId ?? 0;
        }
      }
    } catch (e) {
      debugPrint('Error initializing address selection: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final addresses = ref.watch(addressProvider);
    final selectedIndex = ref.watch(selectedAddressIndexProvider);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
      ),
      child: Column(
        children: [
          // Main content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ListView(
                controller: widget.scrollController,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(widget.title ?? 'Saved addresses',
                          style: appTextTheme.titleMedium),
                      kIsWeb ? const SizedBox.shrink() : InkWell(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: const Icon(
                          Icons.cancel,
                          color: AppColors.secondary,
                          size: 30,
                        ),
                      ),
                    ],
                  ),
                  verticalSpaceRegular,
                  InkWell(
                    onTap: () => AddNewAddressSheet.show(context),
                    child: Row(
                      children: [
                        const Icon(Icons.add_circle_outline_rounded,
                            color: AppColors.primary),
                        horizontalSpaceSmall,
                        Text('Add another address',
                            style: appTextTheme.titleSmall),
                      ],
                    ),
                  ),
                  verticalSpaceRegular,
                  addresses.when(
                    data: (list) {
                      return list.isEmpty
                          ? Center(
                              child: Text('No addresses saved yet',
                                  style: appTextTheme.titleSmall))
                          : Column(
                              children: list.asMap().entries.map((entry) {
                                final index = entry.key;
                                final address = entry.value;

                                return Column(
                                  children: [
                                    if (index >= 0)
                                      const Divider(
                                        color: Color(0xffCACACA),
                                      ),
                                    addressCard(
                                      title: address.addressName ?? 'Address',
                                      address: AppUtils.formatAddress(address),
                                      isSelected: selectedIndex == index,
                                      onEdit: () => AddNewAddressSheet.show(
                                          context,
                                          addressToEdit: address),
                                      onTap: () => ref
                                          .read(selectedAddressIndexProvider
                                              .notifier)
                                          .state = index,
                                    ),
                                  ],
                                );
                              }).toList(),
                            );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (err, _) => Center(
                      child: Text('Error loading addresses: $err',
                          style: appTextTheme.bodySmall
                              ?.copyWith(color: Colors.red)),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Proceed button
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  addresses.whenData((addressList) {
                    final index = ref.read(selectedAddressIndexProvider);
                    if (index != null && index < addressList.length) {
                      ref
                          .read(bookingProvider.notifier)
                          .updateAddress(addressList[index]);
                      Navigator.pop(context, addressList[index]);
                    }
                  });
                },
                child: Text('Proceed',
                    style:
                        appTextTheme.bodyMedium?.copyWith(color: Colors.white)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget addressCard({
    required String title,
    required String address,
    bool isSelected = false,
    VoidCallback? onEdit,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked_outlined
                  : Icons.radio_button_off_outlined,
              color: AppColors.primary,
            ),
            horizontalSpaceSmall,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: appTextTheme.bodyMedium
                          ?.copyWith(color: AppColors.primary)),
                  verticalSpaceSmall,
                  Text(address,
                      style: appTextTheme.headlineSmall
                          ?.copyWith(color: const Color(0xff6A6A6A))),
                ],
              ),
            ),
            InkWell(
              onTap: onEdit,
              child: const Icon(
                Icons.edit_outlined,
                color: AppColors.secondary,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SavedAddressContentWeb extends ConsumerStatefulWidget {
  const SavedAddressContentWeb({
    required this.scrollController,
    super.key,
    this.selectedAddressId,
    this.title,
  });
  final ScrollController scrollController;
  final int? selectedAddressId;
  final String? title;

  @override
  ConsumerState<SavedAddressContentWeb> createState() =>
      _SavedAddressContentWebState();
}

class _SavedAddressContentWebState
    extends ConsumerState<SavedAddressContentWeb> {
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeSelection();
    });
  }

  void _initializeSelection() async {
    if (_initialized) return;
    _initialized = true;

    try {
      final addresses = await ref.read(addressProvider.future);
      if (addresses.isEmpty) return;
      if (widget.selectedAddressId != null) {
        final index =
            addresses.indexWhere((a) => a.id == widget.selectedAddressId);
        ref.read(selectedAddressIndexProvider.notifier).state =
            index >= 0 ? index : 0;
        return;
      } else {
        final bookingAddress = ref.read(bookingProvider).address;
        if (bookingAddress != null) {
          final index = addresses.indexWhere((a) => a.id == bookingAddress.id);
          if (index != -1) {
            ref.read(selectedAddressIndexProvider.notifier).state = index;
            return;
          }
        }
        if (mounted) {
          ref.read(selectedAddressIndexProvider.notifier).state =
              widget.selectedAddressId ?? 0;
        }
      }
    } catch (e) {
      debugPrint('Error initializing address selection: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final addresses = ref.watch(addressProvider);
    final selectedIndex = ref.watch(selectedAddressIndexProvider);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
      ),
      child: Column(
        children: [
          // Main content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ListView(
                controller: widget.scrollController,
                children: [
                  Text(widget.title ?? 'Saved addresses',
                      style: appTextTheme.titleMedium),
                  verticalSpaceRegular,
                  InkWell(
                    onTap: () => AddNewAddressSheet.show(context),
                    child: Row(
                      children: [
                        const Icon(Icons.add_circle_outline_rounded,
                            color: AppColors.primary),
                        horizontalSpaceSmall,
                        Text('Add another address',
                            style: appTextTheme.titleSmall),
                      ],
                    ),
                  ),
                  verticalSpaceRegular,
                  addresses.when(
                    data: (list) {
                      return list.isEmpty
                          ? Center(
                              child: Text('No addresses saved yet',
                                  style: appTextTheme.titleSmall))
                          : Column(
                              children: list.asMap().entries.map((entry) {
                                final index = entry.key;
                                final address = entry.value;

                                return Column(
                                  children: [
                                    if (index >= 0)
                                      const Divider(
                                        color: Color(0xffCACACA),
                                      ),
                                    addressCard(
                                      title: address.addressName ?? 'Address',
                                      address: AppUtils.formatAddress(address),
                                      isSelected: selectedIndex == index,
                                      onEdit: () => AddNewAddressSheet.show(
                                          context,
                                          addressToEdit: address),
                                      onTap: () => ref
                                          .read(selectedAddressIndexProvider
                                              .notifier)
                                          .state = index,
                                    ),
                                  ],
                                );
                              }).toList(),
                            );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (err, _) => Center(
                      child: Text('Error loading addresses: $err',
                          style: appTextTheme.bodySmall
                              ?.copyWith(color: Colors.red)),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Proceed button
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  addresses.whenData((addressList) {
                    final index = ref.read(selectedAddressIndexProvider);
                    if (index != null && index < addressList.length) {
                      ref
                          .read(bookingProvider.notifier)
                          .updateAddress(addressList[index]);
                      Navigator.pop(context, addressList[index]);
                    }
                  });
                },
                child: Text('Proceed',
                    style:
                        appTextTheme.bodyMedium?.copyWith(color: Colors.white)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget addressCard({
    required String title,
    required String address,
    bool isSelected = false,
    VoidCallback? onEdit,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked_outlined
                  : Icons.radio_button_off_outlined,
              color: AppColors.primary,
            ),
            horizontalSpaceSmall,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: appTextTheme.bodyMedium
                          ?.copyWith(color: AppColors.primary)),
                  verticalSpaceSmall,
                  Text(address,
                      style: appTextTheme.headlineSmall
                          ?.copyWith(color: const Color(0xff6A6A6A))),
                ],
              ),
            ),
            InkWell(
              onTap: onEdit,
              child: const Icon(
                Icons.edit_outlined,
                color: AppColors.secondary,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
