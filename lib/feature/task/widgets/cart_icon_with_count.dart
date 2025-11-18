import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/feature/cart/providers/fetch_cart_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import '../../../core/provider/guest_login_provider.dart';
import '../../auth/widgets/login_web_modal.dart';
import '../../cart/cart_screen.dart';

class CartIconWithCount extends ConsumerWidget {
  const CartIconWithCount({super.key, this.comeFromCart = false});
  final bool comeFromCart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartAsync = ref.watch(fetchCartProvider);

    return cartAsync.when(
      data: (cartData) {
        final cartCount = _calculateCartCount(cartData.cart);

        return InkWell(
          onTap: () {
            if (comeFromCart) return;
            if (kIsWeb) {
              final isLoggedIn = ref.read(isLoggedInProvider);
              if (isLoggedIn) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CartScreenPage(),
                  ),
                );
              } else {
                showDialog(
                  context: context,
                  builder: (context) => const LoginWebModal(),
                );
              }
            } else {
              if (AuthGuard.requireAuth(context, ref)) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CartScreenPage(),
                  ),
                );
              }
            }
          },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              SvgPicture.asset(
                height: kIsWeb ? 32 : 24,
                width: kIsWeb ? 32 : 24,
                SvgPaths.checklistPurple,
                color: cartCount > 0 ? AppColors.primary : AppColors.secondary,
              ),
              Positioned(
                top: kIsWeb ? -11 : -5,
                right: kIsWeb ? -14 : -8,
                child: cartCount > 0
                    ? Container(
                        padding: const EdgeInsets.all(kIsWeb ? 8 : 4),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white),
                          color: AppColors.orangeColor,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$cartCount',
                          style: appTextTheme.headlineSmall?.copyWith(
                            fontSize: kIsWeb ? 14 : 12,
                            color: AppColors.primary,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        );
      },
      loading: () => InkWell(
        onTap: () {
          if (comeFromCart) return;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CartScreenPage(),
            ),
          );
        },
        child: SvgPicture.asset(
          height: kIsWeb ? 32 : 24,
          width: kIsWeb ? 32 : 24,
          SvgPaths.checklistPurple,
          color: AppColors.secondary,
        ),
      ),
      error: (error, stack) => InkWell(
        onTap: () {
          if (comeFromCart) return;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CartScreenPage(),
            ),
          );
        },
        child: SvgPicture.asset(
          height: kIsWeb ? 32 : 24,
          width: kIsWeb ? 32 : 24,
          SvgPaths.checklistPurple,
          color: AppColors.secondary,
        ),
      ),
    );
  }

  /// Calculate total count of items in cart
  int _calculateCartCount(cart) {
    if (cart == null) return 0;
    int count = 0;
    count += (cart.serviceItems?.length ?? 0) as int;
    if (cart.packageData != null) {
      count += 1;
    }
    return count;
  }
}
