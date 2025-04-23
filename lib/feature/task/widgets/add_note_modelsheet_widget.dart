import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddNoteModelSheet extends StatelessWidget {
  const AddNoteModelSheet({this.isUpdate = false, super.key});
  final bool isUpdate;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DraggableScrollableSheet(
        initialChildSize: 0.32,
        minChildSize: 0.32,
        maxChildSize: 0.95,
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
              AddNote(isUpdate: isUpdate),
            ],
          );
        },
      ),
    );
  }
}

class AddNote extends ConsumerStatefulWidget {
  const AddNote({this.isUpdate = false, super.key});
  final bool isUpdate;

  @override
  ConsumerState<AddNote> createState() => _AddNoteState();
}

class _AddNoteState extends ConsumerState<AddNote> {
  final TextEditingController _noteController = TextEditingController();
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    // If we're updating, initialize with existing note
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
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        widget.isUpdate
                            ? "Update a note for the taskman"
                            : "Add a note for the taskman",
                        style: appTextTheme.titleMedium
                            ?.copyWith(color: AppColors.primary)),
                    verticalSpaceMedium,
                    TextField(
                      controller: _noteController,
                      maxLines: 5,
                      decoration: InputDecoration(
                        hintText: 'Leave your message here',
                        hintStyle: TextStyle(color: Colors.grey[400]),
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
                          borderSide: BorderSide(color: AppColors.primary),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ValueListenableBuilder<bool>(
                  valueListenable: _isLoadingNotifier,
                  builder: (context, isLoading, _) {
                    return ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : () {
                        _isLoadingNotifier.value = true;

                        // Save the note to the booking provider
                        final note = _noteController.text.trim();
                        ref.read(bookingProvider.notifier).updateNotes(note);

                        // Print debug info
                        print("${widget.isUpdate ? 'Updated' : 'Added'} note: $note");

                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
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
                        style: appTextTheme.bodyMedium?.copyWith(color: Colors.white),
                      ),
                    );
                  }
              ),
            ),
          ),
        ],
      ),
    );
  }
}