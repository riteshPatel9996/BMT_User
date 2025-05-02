import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/feature/interior/screens/interior_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class InteriorDesignServices extends ConsumerWidget {
  final double width;

  const InteriorDesignServices({
    super.key,
    required this.width,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMobileDevice = ref.watch(checkDeviceProvider);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final isMobileLayout = constraints.maxWidth < 800;
        final horizontalPadding =
            isMobileLayout ? 16.0 : MediaQuery.of(context).size.width * 0.12;
        final verticalPadding = isMobileLayout ? 16.h : 80.h;
        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0XFFF2F2F2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                isMobileLayout
                    ? _buildMobileLayout(context, isMobileDevice)
                    : _buildDesktopLayout(context, isMobileDevice)
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMobileLayout(BuildContext context, bool isMobileDevice) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.only(topLeft:Radius.circular(10),topRight:Radius.circular(10)),
          child: Image.asset(
            AppPaths.livingHome,
            fit: BoxFit.cover,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AppColors.orangeColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'A task you just can\'t miss!',
                  style: appTextTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text('Interior Design Services',
                  style: appTextTheme.titleLarge
                      ?.copyWith(fontSize: isMobileDevice ? 24 : null)),
              const SizedBox(height: 8),
              Text(
                'Starting at just ₹1000 / sq. ft',
                style: appTextTheme.displayMedium
                    ?.copyWith(fontSize: isMobileDevice ? 16 : null),
              ),
              const SizedBox(height: 16),
              Text(
                  'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, metus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed risus eget',
                  style: appTextTheme.headlineSmall
                      ?.copyWith(fontSize: isMobileDevice ? 14 : null)),
              const SizedBox(height: 24),
              ListView.separated(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: 4,
                itemBuilder: (context, index) {
                  return _buildDesignerItem(
                      'Verified designers from our inhouse...', isMobileDevice);
                },
                separatorBuilder: (BuildContext context, int index) {
                  return const Divider(
                    height: 0,
                    color: AppColors.greyColor2,
                    thickness: 1,
                  );
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobileDevice ? 13 : 16,
                    vertical: isMobileDevice ? 13 : 20,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Explore our offerings',
                  style: appTextTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w400),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopLayout(BuildContext context, bool isMobileDevice) {
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.orangeColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'A task you just can\'t miss!',
                    style: appTextTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text('Interior Design Services',
                    style: appTextTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  'Starting at just ₹1000 / sq. ft',
                  style: appTextTheme.displayMedium,
                ),
                const SizedBox(height: 16),
                Text(
                    'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, metus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed risus eget',
                    style: appTextTheme.headlineSmall?.copyWith()),
                const SizedBox(height: 24),
                ListView.separated(
                  shrinkWrap: true,
                  itemCount: 4,
                  itemBuilder: (context, index) {
                    return _buildDesignerItem(
                        'Verified designers from our inhouse...',
                        isMobileDevice);
                  },
                  separatorBuilder: (BuildContext context, int index) {
                    return Divider(
                      color: AppColors.greyColor2,
                      thickness: 1,
                    );
                  },
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context)=> const InteriorPage()));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple[800],
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Explore our offerings',
                    style: appTextTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w400),
                  ),
                ),
              ],
            ),
          ),
        ),
        Container(
          height: MediaQuery.of(context).size.height * 0.7,
          width: MediaQuery.of(context).size.width * 0.5,
          child: Image.asset(
            AppPaths.livingHome,
            fit: BoxFit.cover,
          ),
        ),
      ],
    );
  }

  Widget _buildDesignerItem(String text, bool isMobileDevice) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0XFFD9D9D9),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text,
                style: appTextTheme.bodySmall?.copyWith(
                    color: AppColors.greyColor2,
                    fontSize: isMobileDevice ? 14 : null)),
          ),
        ],
      ),
    );
  }
}
