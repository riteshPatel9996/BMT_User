import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/common_textfield_widget.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:bookmytask/feature/user/provider/fetch_user_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

class UserDetailsModelSheet extends StatefulWidget {
  const UserDetailsModelSheet({super.key});

  @override
  State<UserDetailsModelSheet> createState() => _UserDetailModelSheetState();
}

class _UserDetailModelSheetState extends State<UserDetailsModelSheet> {
  bool _isKeyboardVisible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
          setState(() {
            _isKeyboardVisible = keyboardHeight > 0;
          });
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    if ((keyboardHeight > 0) != _isKeyboardVisible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _isKeyboardVisible = keyboardHeight > 0;
          });
        }
      });
    }

    final initialSize = _isKeyboardVisible ? 0.6 : 0.35;

    if (kIsWeb) {
      return UserDetailsContextForWeb(
        isKeyboardVisible: _isKeyboardVisible,
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      body: DraggableScrollableSheet(
        initialChildSize: initialSize,
        minChildSize: 0.35,
        maxChildSize: 0.6,
        snapSizes: const [
          0.35,
          0.6,
        ],
        snap: true,
        builder: (context, scrollController) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -28,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    width: 48,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
              UserDetailsContextForMobile(
                scrollController: scrollController,
                isKeyboardVisible: _isKeyboardVisible,
              ),
            ],
          );
        },
      ),
    );
  }
}

class UserDetailsContextForMobile extends ConsumerStatefulWidget {
  const UserDetailsContextForMobile(
      {required this.scrollController,
      this.isKeyboardVisible = false,
      super.key});
  final ScrollController scrollController;
  final bool isKeyboardVisible;

  @override
  ConsumerState<UserDetailsContextForMobile> createState() =>
      _UserDetailsContextState();
}

class _UserDetailsContextState
    extends ConsumerState<UserDetailsContextForMobile> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final FocusNode nameFocusNode = FocusNode();
  final FocusNode phoneFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bookingData = ref.read(bookingProvider);
      final userDetails = ref.read(fetchCurrentUserProvider).value;
      if (bookingData.name?.isNotEmpty == true) {
        nameController.text = bookingData.name ?? '';
      } else if (userDetails != null) {
        nameController.text = userDetails.name ?? '';
      }
      // Clean phone number to remove +91 prefix since it's shown in prefixIcon
      if (bookingData.phoneNumber?.isNotEmpty == true) {
        String phoneNumber = bookingData.phoneNumber ?? '';
        if (phoneNumber.startsWith('+91')) {
          phoneNumber = phoneNumber.substring(3).trim();
        }
        phoneController.text = phoneNumber;
      } else if (userDetails != null) {
        String phoneNumber = userDetails.phoneNumber ?? '';
        if (phoneNumber.startsWith('+91')) {
          phoneNumber = phoneNumber.substring(3).trim();
        }
        phoneController.text = phoneNumber;
      }
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    nameFocusNode.dispose();
    phoneFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: kIsWeb
          ? EdgeInsets.zero
          : EdgeInsets.fromLTRB(16.0, 16.0, 16.0, bottomInset + 16.0),
      margin: kIsWeb ? EdgeInsets.zero : null,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
      ),
      child: SingleChildScrollView(
        controller: widget.scrollController,
        child: UserData(
            nameController: nameController,
            nameFocusNode: nameFocusNode,
            phoneController: phoneController,
            phoneFocusNode: phoneFocusNode,
            ref: ref),
      ),
    );
  }
}

class UserDetailsContextForWeb extends ConsumerStatefulWidget {
  const UserDetailsContextForWeb({this.isKeyboardVisible = false, super.key});
  final bool isKeyboardVisible;

  @override
  ConsumerState<UserDetailsContextForWeb> createState() =>
      _UserDetailsContextForWebState();
}

class _UserDetailsContextForWebState
    extends ConsumerState<UserDetailsContextForWeb> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final FocusNode nameFocusNode = FocusNode();
  final FocusNode phoneFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bookingData = ref.read(bookingProvider);
      final userDetails = ref.read(fetchCurrentUserProvider).value;
      if (bookingData.name?.isNotEmpty == true) {
        nameController.text = bookingData.name ?? '';
      } else if (userDetails != null) {
        nameController.text = userDetails.name ?? '';
      }
      // Clean phone number to remove +91 prefix since it's shown in prefixIcon
      if (bookingData.phoneNumber?.isNotEmpty == true) {
        String phoneNumber = bookingData.phoneNumber ?? '';
        if (phoneNumber.startsWith('+91')) {
          phoneNumber = phoneNumber.substring(3).trim();
        }
        phoneController.text = phoneNumber;
      } else if (userDetails != null) {
        String phoneNumber = userDetails.phoneNumber ?? '';
        if (phoneNumber.startsWith('+91')) {
          phoneNumber = phoneNumber.substring(3).trim();
        }
        phoneController.text = phoneNumber;
      }
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    nameFocusNode.dispose();
    phoneFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.zero,
      margin: EdgeInsets.zero,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
      ),
      child: UserData(
          nameController: nameController,
          nameFocusNode: nameFocusNode,
          phoneController: phoneController,
          phoneFocusNode: phoneFocusNode,
          ref: ref),
    );
  }
}

class UserData extends StatelessWidget {
  const UserData({
    super.key,
    required this.nameController,
    required this.nameFocusNode,
    required this.phoneController,
    required this.phoneFocusNode,
    required this.ref,
  });

  final TextEditingController nameController;
  final FocusNode nameFocusNode;
  final TextEditingController phoneController;
  final FocusNode phoneFocusNode;
  final WidgetRef ref;

  Future<void> _pickContact(BuildContext context) async {
    try {
      // Request permission
      if (!await FlutterContacts.requestPermission(readonly: true)) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Contact permission denied')),
          );
        }
        return;
      }

      // Open contact picker and get selected contact with full details
      final contact = await FlutterContacts.openExternalPick();
      
      if (contact != null) {
        // Update name field
        if (contact.name.first.isNotEmpty || contact.name.last.isNotEmpty) {
          final fullName = [
            contact.name.first,
            contact.name.last
          ].where((name) => name.isNotEmpty).join(' ');
          nameController.text = fullName;
        }
        
        // Update phone field
        if (contact.phones.isNotEmpty) {
          String phoneNumber = contact.phones.first.number;
          // Remove any non-digit characters except + for international format
          phoneNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
          
          // Remove +91 prefix if it exists since the app already shows it statically
          if (phoneNumber.startsWith('+91')) {
            phoneNumber = phoneNumber.substring(3); // Remove first 3 characters (+91)
          }
          
          phoneController.text = phoneNumber;
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking contact: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Your details',
                style: appTextTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: kIsWeb ? FontWeight.w400 : FontWeight.w500)),
            kIsWeb ? const SizedBox.shrink() : InkWell(
              onTap: () {
                Navigator.pop(context);
              },
              child: const Icon(
                Icons.cancel,
                color: AppColors.secondary,
                size: 30,
              ),
            ),
          ],
        ),
        verticalSpaceRegular,
        Text(
            'Booking details will be shared via WhatsApp at the number you provide. The taskman may also contact you for directions if needed.',
            style: appTextTheme.displaySmall?.copyWith(
                color: AppColors.secondary, fontSize: kIsWeb ? 14 : 12)),
        verticalSpaceMedium,
        CustomTextFieldWidget(
          controller: nameController,
          hintText: "Name",
          prefixIcon: Icons.person_outline,
          focusNode: nameFocusNode,
        ),
        verticalSpaceSmall,
        CustomTextFieldWidget(
          suffixIcon: kIsWeb
              ? null
              : InkWell(
                  onTap: () => _pickContact(context), 
                  child: const Icon(Icons.contact_page_outlined)
                ),
          controller: phoneController,
          hintText: "Phone number",
          prefixIcon: Icons.phone_outlined,
          isPhone: true,
          focusNode: phoneFocusNode,
        ),
        verticalSpaceMedium,
        ElevatedButton(
          onPressed: () {
            final name = nameController.text.trim();
            // Format phone number - add +91 prefix if not present
            String phone = phoneController.text.trim();
            // Remove any existing +91 prefix to avoid duplicates
            if (phone.startsWith('+91')) {
              phone = phone.substring(3).trim();
            }
            // Remove any non-digit characters
            phone = phone.replaceAll(RegExp(r'[^\d]'), '');
            // Add +91 prefix
            if (phone.isNotEmpty) {
              phone = '+91$phone';
            }
            ref
                .read(bookingProvider.notifier)
                .updateNameAndPhoneNumber(name, phone);
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text('Submit',
              style: appTextTheme.bodyMedium?.copyWith(color: Colors.white)),
        ),
      ],
    );
  }
}
