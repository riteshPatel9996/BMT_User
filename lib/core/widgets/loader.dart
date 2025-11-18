import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class CommonLoader extends StatelessWidget {
  const CommonLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.transparent,
      child:      Center(
        child: SizedBox(
          width: 160,
          height: 160,
          child: Lottie.asset(
            'assets/animations/processing_loader.json',
            fit: BoxFit.contain,
          ),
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
        child: SizedBox(
          width: 160,
          height: 160,
          child: Lottie.asset(
            'assets/animations/Sad.json',
            fit: BoxFit.contain,
          ),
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
        child: SizedBox(
          width: 160,
          height: 160,
          child: Lottie.asset(
            'assets/animations/SuccessCheck.json',
            fit: BoxFit.contain,
          ),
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
          width: 160,
          height: 160,
          child: Image.asset(
            'assets/gif/common_nav_loader.gif',
             fit: BoxFit.contain,
          ),          ),
        ),
      
    );
  }
}
