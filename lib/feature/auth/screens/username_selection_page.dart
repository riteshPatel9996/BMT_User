import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/widgets/symmetric_padding.dart';
import '../../../core/utility/design_utility.dart';

@RoutePage()
class UsernameSelectionPage extends StatefulWidget {
  const UsernameSelectionPage({Key? key}) : super(key: key);

  @override
  State<UsernameSelectionPage> createState() => _UsernameSelectionPageState();
}

class _UsernameSelectionPageState extends State<UsernameSelectionPage> {
  final TextEditingController _usernameController = TextEditingController();
  final List<String> suggestedUsernames = [
    'AbhishekC',
    'Abhi91',
    'Abhishek_C',
    'Taskmaster_abhi'
  ];

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SymmetricPadding.horizontal(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              verticalSpaceMedium,
              Text(
                'Hey Abhishek!\nLet\'s also have a cool\nusername for you',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              verticalSpaceMedium,
              _buildTextField(),
              verticalSpaceRegular,
              Text(
                'Suggested usernames:',
                style: appTextTheme.headlineSmall,
              ),
              verticalSpaceSmall,
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: suggestedUsernames
                    .map((username) => _buildUsernameChip(username))
                    .toList(),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () {
                  context.router.push(const LocationSelectionRoute());
                },
                child: Text('Next', style: appTextTheme.bodyMedium),
              ),
              verticalSpaceRegular,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField() {
    return TextFormField(
      controller: _usernameController,
      decoration: const InputDecoration(
        hintText: 'Username',
        prefixIcon: _InputPrefix(),
        prefixIconConstraints: BoxConstraints(minWidth: 0, minHeight: 0),
      ),
    );
  }

  Widget _buildUsernameChip(String username) {
    return InkWell(
      onTap: () {
        _usernameController.text = username;
      },
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.greyColor, width: 1.2),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          username,
          style: appTextTheme.headlineSmall?.copyWith(fontSize: 12),
        ),
      ),
    );
  }
}

class _InputPrefix extends StatelessWidget {
  const _InputPrefix();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: SvgPicture.asset(
        SvgPaths.alternateEmail,
      ),
    );
  }
}
