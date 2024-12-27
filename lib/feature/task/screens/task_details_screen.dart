import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:flutter/material.dart';
import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter_svg/svg.dart';

@RoutePage()
class TaskDetailsPage extends StatefulWidget {
  const TaskDetailsPage({super.key});

  @override
  State<TaskDetailsPage> createState() => _TaskDetailsPageState();
}

class _TaskDetailsPageState extends State<TaskDetailsPage> {
  final List<FilterCategory> categories = const [
    FilterCategory(
        label: 'Best Seller', isSelected: true, icon: Icons.bookmark),
    FilterCategory(label: 'Small Tasks', isSelected: false, icon: Icons.check),
    FilterCategory(label: 'Big Tasks', isSelected: false, icon: Icons.done_all),
    FilterCategory(
        label: 'Best Offers', isSelected: false, icon: Icons.percent),
  ];

  void _onFilterSelected(int index) {
    setState(() {
      for (var i = 0; i < categories.length; i++) {
        categories[i] = categories[i].copyWith(isSelected: i == index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.arrow_back_ios,
                          size: 15,
                          color: AppColors.greyColor2,
                        ),
                        horizontalSpaceSmall,
                        Text('Electrician in Mumbai',
                            style: appTextTheme.titleSmall),
                      ],
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        SvgPicture.asset(
                          SvgPaths.checklist,
                          height: 20,
                          width: 20,
                          color: AppColors.greyColor2,
                        ),
                        horizontalSpaceRegular,
                        Icon(
                          Icons.person_outline,
                          color: AppColors.greyColor2,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Category Filter Bar
              Container(
                height: 50,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.shade200,
                      offset: const Offset(0, 2),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (context, index) {
                    return _buildFilterChip(
                      categories[index],
                      () => _onFilterSelected(index),
                      categories[index].icon,
                    );
                  },
                  separatorBuilder: (context, index) => horizontalSpaceSmall,
                  itemCount: categories.length,
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('BMT assurance', style: appTextTheme.titleMedium),
                    verticalSpaceRegular,
                    _buildAssuranceCard(),
                    verticalSpaceMedium,
                    _buildServiceCard(
                      context,
                      title: 'Inspection Visit',
                      price: '₹150',
                      duration: '30 minutes',
                      features: const [
                        'Inspection and consultation for electrical work.',
                        'Basic diagnostic of the work to be performed.',
                        'Estimation of time and spares required for the work.',
                      ],
                    ),

                    // Annual Maintenance Package
                    verticalSpaceMedium,
                    _buildServiceCard(
                      context,
                      title: 'Annual Maintenance Package',
                      subtitle: 'Electrical / Gardening / Carpentry',
                      price: '₹150',
                      duration: '30 minutes',
                      hasDiscount: true,
                      features: const [
                        'Inspection and consultation for electrical work.',
                        'Basic diagnostic of the work to be performed.',
                        'Estimation of time and spares required for the work.',
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(
      FilterCategory category, VoidCallback onTap, IconData icon) {
    return FilterChip(
      label: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: category.isSelected ? Colors.white : AppColors.greyColor2,
          ),
          horizontalSpaceSmall,
          Text(
            category.label,
            style: appTextTheme.headlineSmall?.copyWith(
              color: category.isSelected ? Colors.white : AppColors.greyColor2,
            ),
          ),
        ],
      ),
      selected: category.isSelected,
      onSelected: (_) => onTap(),
      backgroundColor: Colors.white,
      selectedColor: AppColors.greyColor2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: AppColors.greyColor2,
          width: 1,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      showCheckmark: false,
    );
  }

  Widget _buildAssuranceCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.primary),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // First Column
          Expanded(
            child: Column(
              children: [
                _buildAssuranceRow(
                  icon: SvgPaths.eventAvailableIcon,
                  text1: '30 days service warranty*',
                ),
                verticalSpaceSmall,
                _buildAssuranceRow(
                  icon: SvgPaths.secureBookingProcessIcon,
                  text1: 'Secure booking process',
                ),
                verticalSpaceSmall,
                _buildAssuranceRow(
                  icon: SvgPaths.taskInsuranceIcon,
                  text1: 'Task insurance*',
                ),
              ],
            ),
          ),
          // Add some space between columns
          horizontalSpaceRegular,
          // Second Column
          Expanded(
            child: Column(
              children: [
                _buildAssuranceRow(
                  icon: SvgPaths.currencyRupeeIcon,
                  text1: 'Transparent pricing',
                ),
                verticalSpaceSmall,
                _buildAssuranceRow(
                  icon: SvgPaths.familyStarIcon,
                  text1: '100% task satisfaction',
                ),
                verticalSpaceSmall,
                _buildAssuranceRow(
                  icon: SvgPaths.verifiedBySecurity,
                  text1: 'Verified by Securitas',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssuranceRow({
    required String icon,
    required String text1,
  }) {
    return Row(
      children: [
        SvgPicture.asset(
          icon,
          height: 18,
          width: 18,
        ),
        horizontalSpaceSmall,
        Expanded(
          child: Text(
            text1,
            style: const TextStyle(fontSize: 13),
          ),
        ),
      ],
    );
  }

  Widget _buildServiceCard(
    BuildContext context, {
    required String title,
    String? subtitle,
    required String price,
    required String duration,
    required List<String> features,
    bool hasDiscount = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasDiscount)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'Flat 25% off',
              style: TextStyle(
                color: Colors.orange.shade900,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        if (hasDiscount) verticalSpaceSmall,
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade200),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    clipBehavior: Clip.antiAlias,
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: Colors.purple.shade700,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Image.network(
                        'https://img.freepik.com/premium-vector/service-vector-flat-icon-design-illustration-symbol-white-background-eps-10-file_848977-1434.jpg?semt=ais_hybrid'),
                  ),
                  horizontalSpaceSmall,
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade600,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            title,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.purple.shade700,
                                ),
                          ),
                        ),
                        Text(
                          '₹150 / 30 minutes',
                          style: appTextTheme.headlineSmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (subtitle != null) ...[
                verticalSpaceSmall,
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
              verticalSpaceSmall,
              Text(
                '₹$price / $duration',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              verticalSpaceMedium,
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.purple.shade700),
                      ),
                      child: const Text('View details'),
                    ),
                  ),
                  horizontalSpaceSmall,
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple.shade700,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Add task'),
                    ),
                  ),
                ],
              ),
              verticalSpaceMedium,
              ...features.map((feature) => Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• '),
                        Expanded(
                          child: Text(
                            feature,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        ),
      ],
    );
  }
}

class FilterCategory {
  final String label;
  final bool isSelected;
  final IconData icon;

  const FilterCategory({
    required this.label,
    required this.isSelected,
    required this.icon,
  });

  FilterCategory copyWith({
    String? label,
    bool? isSelected,
    IconData? icon,
  }) {
    return FilterCategory(
      label: label ?? this.label,
      isSelected: isSelected ?? this.isSelected,
      icon: icon ?? this.icon,
    );
  }
}
