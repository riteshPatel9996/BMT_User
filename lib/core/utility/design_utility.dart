import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Widget horizontalSpaceSuperTiny = SizedBox(width: 2.0.sp);
Widget horizontalSpaceTiny = SizedBox(width: 4.0.sp);
Widget horizontalSpaceSmall = SizedBox(width: 8.0.sp);
Widget horizontalSpaceLessThenRegular = SizedBox(width: 12.0.sp);
Widget horizontalSpaceRegular = SizedBox(width: 16.0.sp);
Widget horizontalSpaceMedium = SizedBox(width: 24.0.sp);
Widget horizontalSpaceSemiLarge = SizedBox(width: 40.0.sp);
Widget horizontalSpaceLarge = SizedBox(width: 50.0.sp);

Widget verticalSpaceTiny = SizedBox(height: 4.0.h);
Widget verticalSpaceSmall = SizedBox(height: 8.0.h);
Widget verticalSpaceLessThanRegular = SizedBox(height: 12.0.h);
Widget verticalSpaceRegular = SizedBox(height: 16.0.h);
Widget verticalSpaceMoreThanRegular = SizedBox(height: 20.0.h);
Widget verticalSpaceMedium = SizedBox(height: 24.0.h);
Widget verticalSpaceMediumLarge = SizedBox(height: 32.0.h);
Widget verticalSpaceSemiLarge = SizedBox(height: 40.0.h);
Widget verticalSpaceLarge = SizedBox(height: 50.0.h);
Widget verticalSpaceLargest = SizedBox(height: 60.0.h);
Widget verticalSpaceLarge80 = SizedBox(height: 80.0.h);
Widget verticalSpaceLarge100 = SizedBox(height: 100.0.h);
Widget verticalSpaceLarge200 = SizedBox(height: 200.0.h);

// Screen Size helpers

double screenWidth(BuildContext context) => MediaQuery.of(context).size.width;
double screenHeight(BuildContext context) => MediaQuery.of(context).size.height;
