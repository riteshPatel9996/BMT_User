import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/gradient_text_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:bookmytask/feature/cart/repository/cart_repository.dart';
import 'package:bookmytask/feature/cart/model/add_cart_item_model.dart';
import 'package:bookmytask/feature/cart/providers/fetch_cart_provider.dart';

import '../../../core/router/app_router.gr.dart';

class ClubCardTask extends ConsumerStatefulWidget {
  const ClubCardTask({super.key});

  @override
  ConsumerState<ClubCardTask> createState() => _ClubCardTaskState();
}

class _ClubCardTaskState extends ConsumerState<ClubCardTask> {
  late final ValueNotifier<bool> _isAddingMembershipNotifier;

  @override
  void initState() {
    super.initState();
    _isAddingMembershipNotifier = ValueNotifier<bool>(false);
  }

  @override
  void dispose() {
    _isAddingMembershipNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final cart = ref.watch(fetchCartProvider);

    final isMembershipAdded = cart.when(
      data: (cartData) => cartData.cart?.addMembership == true,
      loading: () => false,
      error: (_, __) => false,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xff61007D),
            Color(0xffB000E3),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(isMobile),
          verticalSpaceRegular,
          Divider(
            height: 0,
            thickness: isMobile ? 2 : 1,
            color: Colors.white,
          ),
          verticalSpaceRegular,
          _buildActionRow(isMobile, isMembershipAdded),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isMobile) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: SvgPicture.asset(SvgPaths.bookMyTaskClubGroupIcon),
          ),
        ),
       isMobile ? horizontalSpaceRegular : SizedBox.shrink(),
        isMobile ? _buildMobileSavingsText() : _buildDesktopSavingsText(),
      ],
    );
  }

  Widget _buildMobileSavingsText() {
    return Flexible(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              "Saved ₹ 120 with",
              style: appTextTheme.bodyMedium?.copyWith(color: Colors.white),
              softWrap: true,
              overflow: TextOverflow.visible,
            ),
          ),
          verticalSpaceTiny,
          InkWell(
            onTap: () {
              context.router.push(const BmtClubRoute());
            },
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: _buildGradientMembershipText(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopSavingsText() {
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: Text(
              "Saved ₹ 120 with",
              style: appTextTheme.bodyMedium?.copyWith(color: Colors.white),
            ),
          ),
          horizontalSpaceTiny,
          Flexible(child: _buildGradientMembershipText()),
        ],
      ),
    );
  }

  Widget _buildGradientMembershipText() {
    return GradientText(
      text: "Club Membership",
      style: appTextTheme.bodyMedium!.copyWith(
        decoration: TextDecoration.underline,
        decorationColor: const Color(0xFFF8AF3C),
      ),
      gradientColors: const [
        Color(0xFFFFEA75),
        Color(0xFFFEE66C),
        Color(0xFFFDD84E),
        Color(0xFFF8AF3C),
        Color(0xFFBD7611),
      ],
    );
  }

  Widget _buildActionRow(bool isMobile, bool isMembershipAdded) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              isMembershipAdded
                  ? "Added for ₹49 for 3 months"
                  : "Add for ₹49 for 3 months",
              style: appTextTheme.bodyMedium?.copyWith(
                color: Colors.white,
                fontSize: isMobile ? 14 : 18,
              ),
            ),
          ),
        ),
        ValueListenableBuilder<bool>(
          valueListenable: _isAddingMembershipNotifier,
          builder: (context, isAdding, _) {
            return Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: InkWell(
                  onTap:
                      isAdding ? null : () => _toggleMembership(isMembershipAdded),
                  child: Container(
                    constraints: BoxConstraints(
                      minWidth: isMobile ? 50 : 70,
                      maxWidth: 70,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.purpleAccent.withOpacity(.4),
                      border: Border.all(color: Colors.white),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: isMobile ? 12 : 16,
                      ),
                      child: isAdding
                          ? const Center(
                              child: SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : Center(
                              child: Text(
                                isMembershipAdded ? "Remove" : "Add",
                                style: appTextTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Future<void> _toggleMembership(bool currentlyAdded) async {
    _isAddingMembershipNotifier.value = true;

    try {
      final cart = ref.read(fetchCartProvider).value;

      if (cart?.cart == null) {
        print('Cart is empty');
        return;
      }

      final result = await ref.read(cartRepositoryProvider).updateCartInfo(
            cartInfo: CartInfo(
              name: cart!.cart!.name,
              phone: cart.cart!.phone,
              addressId: cart.cart!.addressId,
              note: cart.cart!.note,
              scheduleSlot: cart.cart!.scheduleSlot,
              couponCode: cart.cart!.couponCode,
              addMembership: !currentlyAdded, // Toggle membership
            ),
          );

      result.fold(
        (failure) {
          print(
              'Failed to ${currentlyAdded ? 'remove' : 'add'} membership: ${failure.message}');
        },
        (success) {
          ref.invalidate(fetchCartProvider);
          print(
              'Membership ${currentlyAdded ? 'removed' : 'added'} successfully!');
        },
      );
    } catch (e) {
      print('Error ${currentlyAdded ? 'removing' : 'adding'} membership: $e');
    } finally {
      _isAddingMembershipNotifier.value = false;
    }
  }
}
