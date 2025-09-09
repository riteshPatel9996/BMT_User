import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class CommonLoader extends StatelessWidget {
  const CommonLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.transparent,
      child:      Center(
        child: Lottie.asset(
          'assets/animations/processing_loader.json',
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
