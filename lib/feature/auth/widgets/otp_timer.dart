import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';

class OtpTimer extends StatefulWidget {
  final int initialSeconds;
  final VoidCallback? onResend;
  final VoidCallback? onEditNumber;
  final String? editNumberText;
  final String? resendText;

  const OtpTimer({
    super.key,
    this.initialSeconds = 45,
    this.onResend,
    this.onEditNumber,
    this.editNumberText = 'Edit number',
    this.resendText = 'Resend OTP',
  });

  @override
  State<OtpTimer> createState() => OtpTimerState();
}

class OtpTimerState extends State<OtpTimer> {
  Timer? _timer;
  int _remainingSeconds = 0;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _remainingSeconds = widget.initialSeconds;
    _canResend = false;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        setState(() {
          _canResend = true;
        });
        timer.cancel();
      }
    });
  }

  void resetTimer() {
    _timer?.cancel();
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    final timeString =
        '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          timeString,
          style: appTextTheme.bodySmall?.copyWith(
            color: AppColors.thirdColor,
            fontSize: kIsWeb ? 16 :14,
          ),
        ),
        TextButton(
          onPressed: _canResend ? widget.onResend : widget.onEditNumber,
          child: Text(
            _canResend ? widget.resendText! : widget.editNumberText!,
            style: appTextTheme.bodySmall?.copyWith(
              color: _canResend ? AppColors.primary : AppColors.secondary,
              fontSize: kIsWeb ? 16 :14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
