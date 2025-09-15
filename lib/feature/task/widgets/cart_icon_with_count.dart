import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/feature/task/providers/cart_provider.dart';
import 'package:bookmytask/feature/task/service/task_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class CartIconWithCount extends ConsumerWidget {
  const CartIconWithCount({super.key, this.comeFromCart = false});
  final bool comeFromCart;


  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InkWell(
      onTap: () {
        if(comeFromCart) return;
        ref.read(taskServiceProvider).navigateToCart(context);
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          SvgPicture.asset(
            SvgPaths.checklist,
            color: AppColors.secondary,
          ),
          Positioned(
            top: -10,
            right: -8,
            child: Consumer(
              builder: (context, ref, child) {
                final cartCount = ref.watch(cartProvider).length;
                return cartCount > 0
                    ? Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.orangeColor,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$cartCount',
                          style: appTextTheme.bodySmall?.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      )
                    : const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}
