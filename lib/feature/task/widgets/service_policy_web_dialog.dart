import 'package:flutter/material.dart';
import 'package:bookmytask/feature/task/widgets/service_policy_widget.dart';

class ServicePolicyWebDialog extends StatelessWidget {
  const ServicePolicyWebDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 24, left: 24, right: 48),
          child: Text(
            'Service Policies',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 8),
        const Divider(height: 1),
        const Padding(
          padding: EdgeInsets.all(24.0),
          child: ServicePolicyWidget(),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it!'),
          ),
        ),
      ],
    );
  }
}
