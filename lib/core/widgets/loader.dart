import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../theme/app_colors.dart';
import '../theme/text_theme.dart';

class CommonLoader extends StatelessWidget {
  const CommonLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.transparent,
      child: Center(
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
      child: Center(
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
      child: Center(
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
          ),
        ),
      ),
    );
  }
}

class CommonErrorWidget extends StatelessWidget {
  final VoidCallback? onRetry;
  final String? retryButtonText;

  const CommonErrorWidget({
    super.key,
    this.onRetry,
    this.retryButtonText,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CommonSadGifLoader(),
            const SizedBox(height: 24),
            Text(
              "Internal server error, Check your connection, please try again later",
              style: appTextTheme.titleSmall?.copyWith(
                color: AppColors.secondary,
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  retryButtonText ?? 'Retry',
                  style: appTextTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SplashLoader extends StatelessWidget {
  const SplashLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.transparent,
      child: Center(
        child: Lottie.asset(
          'assets/animations/splash.json',
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
