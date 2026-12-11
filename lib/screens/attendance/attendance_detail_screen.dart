import 'package:flutter/material.dart';

import '../../models/attendance_record_model.dart';
import '../../models/attendance_session_model.dart';
import '../../utils/app_theme.dart';
import '../../utils/date_helper.dart';
import '../../utils/dummy_data.dart';
import '../../widgets/app_state_widgets.dart';
import '../../widgets/attendance_status_badge.dart';

/// Halaman detail riwayat/presensi peserta (PRD 5.2).
/// Digunakan baik oleh Participant (dari History) maupun Admin (dari Monitoring).
class AttendanceDetailScreen extends StatelessWidget {
  const AttendanceDetailScreen({
    super.key,
    required this.record,
    this.session,
    this.isAdminView = false,
  });

  final AttendanceRecordModel record;
  final AttendanceSessionModel? session;
  final bool isAdminView;

  @override
  Widget build(BuildContext context) {
    final resolvedSession =
        session ?? DummyDataStore.instance.getSessionById(record.sessionId);
    final now = DateTime.now();
    final isMissingCheckout = record.isMissingCheckout(resolvedSession, now);

    return Scaffold(
      appBar: ReusableAppBar(
        title: isAdminView ? 'Detail Presensi Peserta' : 'Detail Riwayat Presensi',
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.sessionTitle,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.person_outline_rounded,
                        size: 16,
                        color: AppTheme.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          record.participantName,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (resolvedSession != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: AppTheme.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            resolvedSession.location,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      AttendanceStatusBadge.checkIn(record.checkInStatus),
                      AttendanceStatusBadge.checkOut(
                        record.checkOutStatus,
                        isMissingCheckout: isMissingCheckout,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (isMissingCheckout) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.dangerBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.dangerText.withValues(alpha: 0.25),
                ),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    color: AppTheme.dangerText,
                    size: 20,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Peserta belum melakukan check-out hingga batas akhir waktu check-out berakhir.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.dangerText,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          _AttendancePhaseCard(
            title: 'Data Check-in',
            timeText: record.checkInAt != null
                ? DateHelper.formatDateTime(record.checkInAt!)
                : '-',
            badge: AttendanceStatusBadge.checkIn(record.checkInStatus),
            photoPath: record.checkInPhotoPath,
            emptyPhotoMessage: 'Belum ada foto check-in',
            onTapPhoto: record.checkInPhotoPath != null
                ? () => _showPhotoPreviewDialog(
                      context,
                      title: 'Foto Check-in — ${record.participantName}',
                      photoPath: record.checkInPhotoPath!,
                      capturedAt: record.checkInAt,
                    )
                : null,
          ),
          const SizedBox(height: 12),
          _AttendancePhaseCard(
            title: 'Data Check-out',
            timeText: record.checkOutAt != null
                ? DateHelper.formatDateTime(record.checkOutAt!)
                : (isMissingCheckout ? 'Melewati batas akhir' : 'Belum check-out'),
            badge: AttendanceStatusBadge.checkOut(
              record.checkOutStatus,
              isMissingCheckout: isMissingCheckout,
            ),
            photoPath: record.checkOutPhotoPath,
            emptyPhotoMessage: isMissingCheckout
                ? 'Tidak ada foto check-out (belum checkout)'
                : 'Menunggu peserta melakukan check-out',
            onTapPhoto: record.checkOutPhotoPath != null
                ? () => _showPhotoPreviewDialog(
                      context,
                      title: 'Foto Check-out — ${record.participantName}',
                      photoPath: record.checkOutPhotoPath!,
                      capturedAt: record.checkOutAt,
                    )
                : null,
          ),
        ],
      ),
    );
  }

  void _showPhotoPreviewDialog(
    BuildContext context, {
    required String title,
    required String photoPath,
    required DateTime? capturedAt,
  }) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AppTheme.surfaceWhite,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _DummyPhotoBox(
                  height: 220,
                  photoPath: photoPath,
                  capturedAt: capturedAt,
                ),
                const SizedBox(height: 10),
                Text(
                  'Lokasi path: $photoPath',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AttendancePhaseCard extends StatelessWidget {
  const _AttendancePhaseCard({
    required this.title,
    required this.timeText,
    required this.badge,
    required this.photoPath,
    required this.emptyPhotoMessage,
    this.onTapPhoto,
  });

  final String title;
  final String timeText;
  final Widget badge;
  final String? photoPath;
  final String emptyPhotoMessage;
  final VoidCallback? onTapPhoto;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                badge,
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.access_time_rounded,
                  size: 15,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  timeText,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (photoPath != null)
              InkWell(
                onTap: onTapPhoto,
                borderRadius: BorderRadius.circular(12),
                child: _DummyPhotoBox(
                  height: 150,
                  photoPath: photoPath!,
                  showZoomHint: true,
                ),
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 22,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.neutralBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.image_not_supported_outlined,
                      color: AppTheme.textMuted,
                      size: 28,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      emptyPhotoMessage,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DummyPhotoBox extends StatelessWidget {
  const _DummyPhotoBox({
    required this.height,
    required this.photoPath,
    this.capturedAt,
    this.showZoomHint = false,
  });

  final double height;
  final String photoPath;
  final DateTime? capturedAt;
  final bool showZoomHint;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: height),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.primarySoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primaryBlue.withValues(alpha: 0.25)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.photo_camera_front_rounded,
            size: 40,
            color: AppTheme.primaryBlue,
          ),
          const SizedBox(height: 8),
          const Text(
            'Foto Bukti Presensi (Dummy Preview)',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppTheme.primaryDark,
            ),
            textAlign: TextAlign.center,
          ),
          if (capturedAt != null) ...[
            const SizedBox(height: 4),
            Text(
              'Diambil: ${DateHelper.formatDateTime(capturedAt!)}',
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
          if (showZoomHint) ...[
            const SizedBox(height: 4),
            const Text(
              'Ketuk untuk memperbesar pratinjau',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryBlue,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
