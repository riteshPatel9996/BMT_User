import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:bookmytask/core/services/appsflyer_service.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';

class AppsFlyerTestScreen extends StatefulWidget {
  const AppsFlyerTestScreen({Key? key}) : super(key: key);

  @override
  State<AppsFlyerTestScreen> createState() => _AppsFlyerTestScreenState();
}

class _AppsFlyerTestScreenState extends State<AppsFlyerTestScreen> {
  final TextEditingController _referralCodeController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  String? _receivedReferralCode;
  String _lastGeneratedLink = '';

  @override
  void initState() {
    super.initState();
    _referralCodeController.text = 'TEST123';
    _phoneController.text = '+1234567890';
    
    // Set up referral callback
    AppsFlyerService.setReferralCallback((String referralCode) {
      setState(() {
        _receivedReferralCode = referralCode;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Received referral code: $referralCode')),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AppsFlyer Test'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Status Card
              Card(
                color: Colors.green.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '🎯 AppsFlyer Integration Status',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      const Text('✅ SDK Initialized'),
                      const Text('✅ Deep Link Listener Active'),
                      const Text('✅ Event Tracking Ready'),
                      if (_receivedReferralCode != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '🎉 Last Received: $_receivedReferralCode',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Create Referral Link Section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '🔗 Create Referral Link',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _referralCodeController,
                        decoration: const InputDecoration(
                          labelText: 'Referral Code',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          final link = AppUtils.createReferralLink(_referralCodeController.text);
                          setState(() {
                            _lastGeneratedLink = link;
                          });
                          Clipboard.setData(ClipboardData(text: link));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Link copied to clipboard!')),
                          );
                        },
                        child: const Text('Generate & Copy Link'),
                      ),
                      if (_lastGeneratedLink.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Generated Link:', style: TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              SelectableText(_lastGeneratedLink),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // SMS Test Section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '📱 SMS Test',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _phoneController,
                        decoration: const InputDecoration(
                          labelText: 'Phone Number',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () async {
                          try {
                            await AppUtils.sendSmsLink(_phoneController.text, _referralCodeController.text);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('SMS app opened!')),
                            );
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: $e')),
                            );
                          }
                        },
                        child: const Text('Send SMS'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Test Deep Link Section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '🧪 Test Actions',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () async {
                          await AppsFlyerService.testIntegration();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Check debug console for test results')),
                          );
                        },
                        child: const Text('Run Integration Test'),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: () {
                          AppsFlyerService.clearReferralCode();
                          setState(() {
                            _receivedReferralCode = null;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Referral code cleared')),
                          );
                        },
                        child: const Text('Clear Referral Code'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Instructions
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '📋 Testing Instructions',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      const Text('1. Generate a referral link'),
                      const Text('2. Copy and share the link'),
                      const Text('3. Open the link on another device'),
                      const Text('4. Install or open the app'),
                      const Text('5. Check if referral code is received'),
                      const SizedBox(height: 8),
                      Text(
                        'Note: For development, direct deep links (bookmytask://) will work. For production, configure OneLink in AppsFlyer dashboard.',
                        style: TextStyle(fontSize: kIsWeb ? 12 : 12.sp, fontStyle: FontStyle.italic),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _referralCodeController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
} 