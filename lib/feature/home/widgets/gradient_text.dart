import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class GradientText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;

  const GradientText(
    this.text, {
    Key? key,
    this.style,
    this.textAlign,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (Rect bounds) {
        return LinearGradient(
          colors: const [
            Color(0xFF61007D), // #61007D
            Color(0xFFB000E3), // #B000E3
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(bounds);
      },
      child: Text(
        text,
        style: style ?? TextStyle(
          fontFamily: "Ubuntu",
          fontWeight: FontWeight.w500,
          fontSize: kIsWeb ? 24 : 24.sp,
          height: 1.2,
        ),
        textAlign: textAlign,
      ),
    );
  }
} 