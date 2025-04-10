import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:flutter/material.dart';

class DialogElectrical extends StatelessWidget {
  const DialogElectrical({super.key});

  @override
  Widget build(BuildContext context) {
    return CommonWebModalSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Electrical Service",style: appTextTheme.titleMedium,),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: const Color(0xffF2F2F2),
            ),
            child: Column(
              children: [
                Text("Prebook and save 30%",style: appTextTheme.titleMedium),
              ],
            ),
          ),
          ElevatedButton(onPressed: (){}, child: Text("Add task",style: appTextTheme.displayMedium,))
        ],
      ),
    );
  }
}
