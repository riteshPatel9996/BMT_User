import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_framework/responsive_framework.dart';

extension ResponsiveFont on num {
  double rf(BuildContext context) {
    final responsive = ResponsiveBreakpoints.of(context);

    if (responsive.breakpoint.name == MOBILE) {
      return sp;
    }
    return toDouble();
  }
}
