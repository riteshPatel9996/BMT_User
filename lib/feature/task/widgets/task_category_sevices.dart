import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/task/screens/task_details_screen.dart';
import 'package:bookmytask/feature/task/widgets/add_task_modelsheet_widget.dart';
import 'package:bookmytask/feature/task/widgets/service_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ServicesList extends ConsumerWidget {
  const ServicesList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 10,
      shrinkWrap: true,
      itemBuilder: (context, index) {
        return CategoryServiceCard(
          onViewDetailsTap: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) => const TaskDetailsScreen(),
            );
          },
            onAddTaskTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) =>   CommonBottomSheet(
                    child: ChooseSpaceModelSheetWidget(heading: "Express Cleaning",),
                    //Express Cleaning
                  ),
                );
        },

        hasDiscount: index == 0 ? true : false,
          title: 'Inspection Visit',
          price: '₹150',
          duration: '30 minutes',
          features: const [
            'Inspection and consultation for electrical work.',
            'Basic diagnostic of the work to be performed.',
            'Estimation of time and spares required for the work.',
          ],
        );
      },
      separatorBuilder: (BuildContext context, int index) {
        return verticalSpaceRegular;
      },
    );
  }
}
