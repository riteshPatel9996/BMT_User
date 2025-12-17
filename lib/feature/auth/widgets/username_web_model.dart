import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class UsernameWebModal extends ConsumerStatefulWidget {
  final String? userName;
  final Function(String username)? onProceed;

  const UsernameWebModal({
    super.key,
    this.userName,
    this.onProceed,
  });

  @override
  ConsumerState<UsernameWebModal> createState() => _UsernameWebModalState();
}

class _UsernameWebModalState extends ConsumerState<UsernameWebModal> {
  final TextEditingController _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.userName != null) {
      _nameController.text = widget.userName!;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _handleProceed() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      widget.onProceed?.call(_nameController.text.trim());

      // Simulate API call delay
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          Navigator.of(context).pop(_nameController.text.trim());
        }
      });
    }
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your name';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return CommonWebModalSheet(
      child: SizedBox(
        width: 450,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header with emoji
              Row(
                children: [
                  Text(
                    'Hello',
                    style: appTextTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Image.asset(
                    AppPaths.waveIcon,
                    height: 20,
                    width: 20,
                  ),
                  Text(
                    'Looks like you\'re new here',
                    style: appTextTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
              verticalSpaceMedium,

              // Name input
              TextFormField(
                decoration: InputDecoration(
                  hintText: 'Your name',
                  hintStyle: appTextTheme.labelLarge
                      ?.copyWith(fontSize: kIsWeb ? 18 : 18.sp, color: AppColors.thirdColor),
                  prefixIcon: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.person_outline, color: AppColors.thirdColor),
                      ],
                    ),
                  ),
                  prefixIconConstraints:
                      const BoxConstraints(minWidth: 0, minHeight: 0),
                ),
              ),
              verticalSpaceMedium,

              // Proceed button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: () async {},
                child: Text('Proceed', style: appTextTheme.bodyMedium),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
