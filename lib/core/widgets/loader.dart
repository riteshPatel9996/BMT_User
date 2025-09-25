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


class CommonSadGifLoader extends StatelessWidget {
  const CommonSadGifLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.transparent,
      child:Center(
        child: Lottie.asset(
          'assets/animations/Sad.json',
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

class CommonSuccessTickGifLoader extends StatelessWidget {
  const CommonSuccessTickGifLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.transparent,
      child:Center(
        child: Lottie.asset(
          'assets/animations/SuccessCheck.json',
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

class CommonScreenNavLoader extends StatelessWidget {
  const CommonScreenNavLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Center(
        child: SizedBox(
          width: 200,
          height: 200,
          child: Image.asset(
            'assets/gif/common_nav_loader.gif',
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
