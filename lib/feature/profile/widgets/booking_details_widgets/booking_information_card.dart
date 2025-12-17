import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/app_utiles.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../../feature/user/model/address_model.dart';
import '../../model/booking_detail_model.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BookingInformationCard extends ConsumerWidget {
  final BookingDetailsModel data;
  final int bookingId;
  final VoidCallback onNoteUpdated;
  final VoidCallback onReschedule;

  const BookingInformationCard({
    required this.data,
    required this.bookingId,
    required this.onNoteUpdated,
    required this.onReschedule,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        _buildInfoCard(
          context,
          Icons.person_outline_outlined,
          "Contact details",
          Text("${data.name} | ${data.phone}"),
        ),
        verticalSpaceSmall,
        const Divider(),
        verticalSpaceSmall,
        _buildInfoCard(
          context,
          Icons.location_on_outlined,
          "Address",
          Text(_formatAddress()),
        ),
        verticalSpaceSmall,
        const Divider(),
        verticalSpaceSmall,
        _buildInfoCard(
          context,
          Icons.calendar_today_outlined,
          "Task scheduled for",
          Text(_formatScheduleDateTime()),
          editOntap: !_isBookingCancelled(data.status) &&
              !_isBookingCompleted(data.status),
          addNote: false,
          onTap: _isBookingCancelled(data.status) &&
                  _isBookingCompleted(data.status)
              ? null
              : onReschedule,
        ),
        verticalSpaceSmall,
        const Divider(),
        verticalSpaceSmall,
        _buildInfoCard(
          context,
          Icons.edit_outlined,
          "Note for the task man",
          _buildNoteContent(),
          editOntap: !_isBookingCancelled(data.status) &&
              !_isBookingCompleted(data.status),
          addNote: true,
          onTap: _isBookingCancelled(data.status) &&
                  _isBookingCompleted(data.status)
              ? null
              : () => _showNoteModal(context, ref),
        ),
      ],
    );
  }

  Widget _buildNoteContent() {
    if (data.note != null && data.note!.isNotEmpty) {
      return Text(data.note!);
    } else {
      return const SizedBox.shrink();
    }
  }

  Widget _buildInfoCard(
    BuildContext context,
    IconData icon,
    String title,
    Widget body, {
    bool? editOntap,
    bool addNote = false,
    VoidCallback? onTap,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: AppColors.thirdColor,
        ),
        horizontalSpaceSmall,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: appTextTheme.bodyMedium
                    ?.copyWith(color: Colors.black, fontSize: kIsWeb ? 14 : 14.sp),
              ),
              verticalSpaceSmall,
              body is String
                  ? Text(
                      (body as String).isEmpty ? "N/A" : body as String,
                      style: appTextTheme.headlineSmall
                          ?.copyWith(color: AppColors.secondary, fontSize: kIsWeb ? 16 : 16.sp),
                    )
                  : body,
              if (editOntap == true) ...[
                verticalSpaceSmall,
                InkWell(
                  onTap: onTap,
                  child: Row(
                    children: [
                      Text(
                        addNote
                            ? (body == "N/A" ? "Add note" : "Edit note")
                            : "Reschedule task",
                        style: appTextTheme.titleSmall?.copyWith(
                          color: AppColors.primary,
                          fontSize: kIsWeb ? 14 : 14.sp,
                        ),
                      ),
                      horizontalSpaceTiny,
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: AppColors.primary,
                        size: 13,
                      ),
                    ],
                  ),
                ),
              ]
            ],
          ),
        )
      ],
    );
  }

  String _formatAddress() {
    if (data.address == null) return "Address not available";
    
    final address = data.address!;
    final addressModel = AddressModel(
      id: address.id,
      area: address.area,
      addressName: address.name,
      pincode: address.pincode,
      userId: address.userId,
      createdAt: address.createdAt != null ? DateTime.parse(address.createdAt!) : null,
      updatedAt: address.updatedAt != null ? DateTime.parse(address.updatedAt!) : null,
      coordinates: address.coordinates,
      buildingName: address.buildingName,
      houseFlatFloorNo: address.houseFlatFloor,
      directionsToLocation: address.directionsToReach,
    );
    
    return "${address.name ?? ''} \n${AppUtils.formatAddress(addressModel)}";
  }

  String _formatScheduleDateTime() {
    if (data.scheduleSlot == null) {
      return AppUtils.formatScheduleDateTime(DateTime.now());
    }
    
    try {
      final scheduleTime = DateTime.parse(data.scheduleSlot!).toUtc().toLocal();
      return AppUtils.formatScheduleDateTime(scheduleTime);
    } catch (e) {
      return AppUtils.formatScheduleDateTime(DateTime.now());
    }
  }

  bool _isBookingCancelled(String? status) {
    return status?.toLowerCase() == 'cancelled';
  }

  bool _isBookingCompleted(String? status) {
    return status?.toLowerCase() == 'completed';
  }

  void _showNoteModal(BuildContext context, WidgetRef ref) {
    final hasNote = data.note != null && data.note!.isNotEmpty;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BookingNoteModelSheet(
        isUpdate: hasNote,
        currentNote: data.note,
        bookingId: bookingId,
        onNoteUpdated: onNoteUpdated,
      ),
    );
  }
}

// Note: You'll need to import and implement BookingNoteModelSheet
// This is a placeholder - implement it based on your existing modal sheet
class BookingNoteModelSheet extends StatelessWidget {
  final bool isUpdate;
  final String? currentNote;
  final int bookingId;
  final VoidCallback onNoteUpdated;

  const BookingNoteModelSheet({
    required this.isUpdate,
    required this.currentNote,
    required this.bookingId,
    required this.onNoteUpdated,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Implement your note modal sheet here
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            isUpdate ? 'Update Note' : 'Add Note',
            style: appTextTheme.titleMedium,
          ),
          // Add your note editing form here
        ],
      ),
    );
  }
} 