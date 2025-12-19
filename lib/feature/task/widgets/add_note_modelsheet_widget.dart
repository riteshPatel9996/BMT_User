import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddNoteModelSheet extends StatefulWidget {
  const AddNoteModelSheet({
    this.isUpdate = false, 
    this.onNoteSaved,
    super.key,
  });
  final bool isUpdate;
  final Function(String?)? onNoteSaved;

  @override
  State<AddNoteModelSheet> createState() => _AddNoteModelSheetState();
}

class _AddNoteModelSheetState extends State<AddNoteModelSheet> {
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

    final initialSize = _isKeyboardVisible ? 0.65 : 0.35;

    if (kIsWeb) {
      return AddNote(scrollController: ScrollController());
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      body: DraggableScrollableSheet(
        initialChildSize: initialSize,
        minChildSize: 0.35,
        maxChildSize: 0.94,
        snapSizes: const [0.35, 0.7, 0.94],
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
                      color: AppColors.thirdColor,
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
              AddNote(
                isUpdate: widget.isUpdate,
                scrollController: scrollController,
                isKeyboardVisible: _isKeyboardVisible,
                onNoteSaved: widget.onNoteSaved,
              ),
            ],
          );
        },
      ),
    );
  }
}

class AddNote extends ConsumerStatefulWidget {
  const AddNote({
    required this.scrollController,
    this.isUpdate = false,
    this.isKeyboardVisible = false,
    this.onNoteSaved,
    super.key,
  });

  final bool isUpdate;
  final ScrollController scrollController;
  final bool isKeyboardVisible;
  final Function(String?)? onNoteSaved;

  @override
  ConsumerState<AddNote> createState() => _AddNoteState();
}

class _AddNoteState extends ConsumerState<AddNote> {
  final TextEditingController _noteController = TextEditingController();
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notes = ref.read(bookingProvider).notes;
      if (notes != null && notes.isNotEmpty) {
        _noteController.text = notes;
      }
    });
  }

  @override
  void dispose() {
    _noteController.dispose();
    _isLoadingNotifier.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: kIsWeb
                    ? const EdgeInsets.all(0)
                    : const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                            widget.isUpdate
                                ? "Update a note for the taskman"
                                : "Add a note for the taskman",
                            style: appTextTheme.titleMedium
                                ?.copyWith(color: AppColors.primary)),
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
                    verticalSpaceMedium,
                    TextField(
                      controller: _noteController,
                      focusNode: _focusNode,
                      maxLines: 5,
                      decoration: InputDecoration(
                        hintText: 'Leave your message here',
                        hintStyle: const TextStyle(
                            color: kIsWeb
                                ? AppColors.thirdColor
                                : AppColors.greyColor2),
                        filled: true,
                        fillColor: Colors.grey[50],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: AppColors.primary),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (kIsWeb) verticalSpaceMedium,
          Padding(
            padding:
                kIsWeb ? const EdgeInsets.all(0) : const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ValueListenableBuilder<bool>(
                  valueListenable: _isLoadingNotifier,
                  builder: (context, isLoading, _) {
                    return ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : () async {
                              _isLoadingNotifier.value = true;
                              final note = _noteController.text.trim();
                              ref
                                  .read(bookingProvider.notifier)
                                  .updateNotes(note);
                              // Call the callback if provided and wait for it to complete
                              if (widget.onNoteSaved != null) {
                                await widget.onNoteSaved!(note);
                              }
                              Navigator.pop(context);
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: kIsWeb
                            ? const EdgeInsets.symmetric(vertical: 16)
                            : const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.0,
                              ),
                            )
                          : Text(
                              widget.isUpdate ? "Update" : "Submit",
                              style: appTextTheme.bodyMedium?.copyWith(
                                  color: Colors.white,
                                  fontSize: kIsWeb ? 24 : 18,
                                  fontWeight: kIsWeb
                                      ? FontWeight.w400
                                      : FontWeight.w500),
                            ),
                    );
                  }),
            ),
          ),
        ],
      ),
    );
  }
}
