import 'package:flutter/material.dart';

import '../../models/attendance_record_model.dart';
import '../../models/attendance_session_model.dart';
import '../../utils/app_theme.dart';
import '../../utils/date_helper.dart';
import '../../utils/dummy_data.dart';
import '../../widgets/app_state_widgets.dart';
import '../../widgets/attendance_status_badge.dart';
import '../../widgets/custom_button.dart';

/// Halaman Check-in / Check-out beserta tahap Preview Foto (PRD 3.4, 3.5, 5.2).
/// Pada Fase 2 menggunakan simulasi kamera dan kompresi dummy sebelum integrasi Fase 4C.
class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({
    super.key,
    required this.session,
    required this.isCheckOut,
  });

  final AttendanceSessionModel session;
  final bool isCheckOut;

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  bool _hasCapturedPhoto = false;
  bool _isSubmitting = false;
  String? _capturedLabel;
  DateTime? _capturedAt;

  void _captureDummyPhoto() {
    final now = DateTime.now();
    setState(() {
      _hasCapturedPhoto = true;
      _capturedAt = now;
      _capturedLabel =
          'IMG_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}';
    });
  }

  void _retakePhoto() {
    setState(() {
      _hasCapturedPhoto = false;
      _capturedLabel = null;
      _capturedAt = null;
    });
  }

  Future<void> _submitAttendance() async {
    if (!_hasCapturedPhoto || _isSubmitting) return;
    setState(() => _isSubmitting = true);

    try {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      final label = _capturedLabel ?? 'dummy_photo';
      final AttendanceRecordModel record = widget.isCheckOut
          ? DummyDataStore.instance.submitCheckOut(
              session: widget.session,
              photoLabel: label,
            )
          : DummyDataStore.instance.submitCheckIn(
              session: widget.session,
              photoLabel: label,
            );

      if (!mounted) return;
      final statusText = widget.isCheckOut
          ? (record.checkOutStatus == AttendanceRecordModel.statusLate
                ? 'Check-out berhasil dicatat (Terlambat).'
                : 'Check-out berhasil dicatat (Tepat Waktu).')
          : (record.checkInStatus == AttendanceRecordModel.statusLate
                ? 'Check-in berhasil dicatat (Terlambat).'
                : 'Check-in berhasil dicatat (Tepat Waktu).');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(statusText),
          backgroundColor: AppTheme.primaryDark,
        ),
      );
      Navigator.of(context).pop(true);
    } on StateError catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppTheme.dangerText,
        ),
      );
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final actionLabel = widget.isCheckOut ? 'Check-out' : 'Check-in';
    final isLate = widget.isCheckOut
        ? widget.session.isCheckOutLate(now)
        : widget.session.predictCheckInStatus(now) ==
              AttendanceRecordModel.statusLate;

    return Scaffold(
      appBar: ReusableAppBar(
        title: _hasCapturedPhoto ? 'Preview Foto $actionLabel' : actionLabel,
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
                    widget.session.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Waktu saat ini: ${DateHelper.formatDateTime(now)}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  AttendanceStatusBadge(
                    label: isLate
                        ? 'Prediksi Status: Terlambat'
                        : 'Prediksi Status: Tepat Waktu',
                    textColor: isLate
                        ? AppTheme.warningText
                        : AppTheme.successText,
                    backgroundColor: isLate
                        ? AppTheme.warningBg
                        : AppTheme.successBg,
                    icon: isLate
                        ? Icons.warning_amber_rounded
                        : Icons.check_circle_outline_rounded,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (!_hasCapturedPhoto) ...[
            Container(
              constraints: const BoxConstraints(minHeight: 280),
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.surfaceWhite,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.borderColor),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 74,
                    height: 74,
                    decoration: const BoxDecoration(
                      color: AppTheme.primarySoft,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.camera_alt_outlined,
                      size: 36,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Ambil Foto Bukti $actionLabel',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Pada Fase 2 ini menggunakan simulasi kamera. Di Fase 4C kamera perangkat asli dan kompresi otomatis akan diaktifkan.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            CustomButton(
              label: 'Ambil Foto (Simulasi Kamera)',
              icon: Icons.camera_alt_rounded,
              onPressed: _captureDummyPhoto,
            ),
          ] else ...[
            Container(
              constraints: const BoxConstraints(minHeight: 280),
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.primarySoft,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.35),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    size: 54,
                    color: AppTheme.primaryBlue,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Preview Foto $actionLabel',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'ID Foto: $_capturedLabel',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Diambil: ${DateHelper.formatDateTime(_capturedAt ?? now)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Resolusi simulasi: 720×960 • Estimasi terkompresi ~95 KB',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.primaryDark,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    label: 'Ambil Ulang',
                    icon: Icons.refresh_rounded,
                    variant: CustomButtonVariant.secondary,
                    onPressed: _isSubmitting ? null : _retakePhoto,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    label: 'Konfirmasi & Kirim',
                    icon: Icons.check_rounded,
                    isLoading: _isSubmitting,
                    onPressed: _submitAttendance,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
