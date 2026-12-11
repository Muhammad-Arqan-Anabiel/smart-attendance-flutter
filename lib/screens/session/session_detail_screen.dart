import 'package:flutter/material.dart';

import '../../models/attendance_record_model.dart';
import '../../models/attendance_session_model.dart';
import '../../utils/app_theme.dart';
import '../../utils/date_helper.dart';
import '../../utils/dummy_data.dart';
import '../../widgets/app_state_widgets.dart';
import '../../widgets/attendance_status_badge.dart';
import '../../widgets/custom_button.dart';
import '../attendance/attendance_detail_screen.dart';
import '../attendance/attendance_screen.dart';
import 'session_form_screen.dart';
import 'session_monitor_screen.dart';

/// Halaman Detail Sesi untuk Participant maupun Admin (PRD 3.3, 3.4, 3.5, 5.2).
class SessionDetailScreen extends StatefulWidget {
  const SessionDetailScreen({
    super.key,
    required this.sessionId,
    required this.isAdmin,
  });

  final String sessionId;
  final bool isAdmin;

  @override
  State<SessionDetailScreen> createState() => _SessionDetailScreenState();
}

class _SessionDetailScreenState extends State<SessionDetailScreen> {
  Future<void> _openAttendance({
    required AttendanceSessionModel session,
    required bool isCheckOut,
  }) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) =>
            AttendanceScreen(session: session, isCheckOut: isCheckOut),
      ),
    );
    if (changed == true && mounted) {
      setState(() {});
    }
  }

  Future<void> _changeStatus(
    AttendanceSessionModel session,
    String newStatus,
    String label,
  ) async {
    final confirmed = await showConfirmationDialog(
      context: context,
      title: 'Ubah Status Sesi',
      message:
          'Apakah Anda yakin ingin mengubah status "${session.title}" menjadi $label?',
      confirmLabel: 'Ubah Status',
      isDanger: newStatus == AttendanceSessionModel.statusCancelled,
    );
    if (!confirmed || !mounted) return;

    DummyDataStore.instance.updateSessionStatus(session.id, newStatus);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Status sesi diperbarui menjadi $label.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = DummyDataStore.instance.getSessionById(widget.sessionId);
    if (session == null) {
      return Scaffold(
        appBar: const ReusableAppBar(title: 'Detail Sesi'),
        body: EmptyState(
          title: 'Sesi Tidak Ditemukan',
          description: 'Data sesi yang diminta tidak tersedia.',
          actionLabel: 'Kembali',
          onAction: () => Navigator.of(context).pop(),
        ),
      );
    }

    final now = DateTime.now();
    final user = DummyDataStore.instance.currentUser;
    final record = user == null
        ? null
        : DummyDataStore.instance.getRecordForUserAndSession(
            user.uid,
            session.id,
          );

    return Scaffold(
      appBar: ReusableAppBar(
        title: 'Detail Sesi',
        actions: widget.isAdmin
            ? [
                IconButton(
                  tooltip: 'Edit Sesi',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute<AttendanceSessionModel>(
                        builder: (_) => SessionFormScreen(session: session),
                      ),
                    );
                    if (mounted) setState(() {});
                  },
                ),
              ]
            : null,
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
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      AttendanceStatusBadge.sessionStatus(session.status),
                      AttendanceStatusBadge.timeWindow(session, now),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    session.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    session.description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _DetailRow(
                    icon: Icons.location_on_outlined,
                    label: 'Lokasi',
                    value: session.location,
                  ),
                  const SizedBox(height: 8),
                  _DetailRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Waktu Acara',
                    value:
                        '${DateHelper.formatDate(session.startAt)}, ${DateHelper.formatTimeRange(session.startAt, session.endAt)}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Jadwal Check-in & Check-out',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ScheduleLine(
                    label: 'Check-in Dibuka',
                    value: DateHelper.formatDateTime(session.checkInOpensAt),
                  ),
                  _ScheduleLine(
                    label: 'Batas Tepat Waktu',
                    value: DateHelper.formatDateTime(session.checkInOnTimeUntil),
                  ),
                  _ScheduleLine(
                    label: 'Check-in Ditutup',
                    value: DateHelper.formatDateTime(session.checkInClosesAt),
                  ),
                  const Divider(height: 20),
                  _ScheduleLine(
                    label: 'Check-out Dibuka',
                    value: DateHelper.formatDateTime(session.checkOutOpensAt),
                  ),
                  _ScheduleLine(
                    label: 'Batas Target Check-out',
                    value: DateHelper.formatDateTime(session.checkOutDueAt),
                  ),
                  _ScheduleLine(
                    label: 'Check-out Ditutup',
                    value: DateHelper.formatDateTime(session.checkOutClosesAt),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (widget.isAdmin)
            _buildAdminSection(session)
          else
            _buildParticipantSection(session, record, now),
        ],
      ),
    );
  }

  Widget _buildAdminSection(AttendanceSessionModel session) {
    final totalRecords = DummyDataStore.instance
        .getRecordsForSession(session.id)
        .length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Aksi Pengelolaan Sesi (Admin)',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            CustomButton(
              label: 'Monitoring Peserta ($totalRecords)',
              icon: Icons.people_alt_outlined,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SessionMonitorScreen(session: session),
                  ),
                );
              },
            ),
            const SizedBox(height: 10),
            CustomButton(
              label: 'Edit Informasi & Jadwal',
              icon: Icons.edit_outlined,
              variant: CustomButtonVariant.secondary,
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute<AttendanceSessionModel>(
                    builder: (_) => SessionFormScreen(session: session),
                  ),
                );
                if (mounted) setState(() {});
              },
            ),
            const SizedBox(height: 14),
            const Text(
              'Ubah Status Sesi',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (session.status != AttendanceSessionModel.statusPublished)
                  OutlinedButton.icon(
                    onPressed: () => _changeStatus(
                      session,
                      AttendanceSessionModel.statusPublished,
                      'Published',
                    ),
                    icon: const Icon(Icons.public_rounded, size: 16),
                    label: const Text('Publikasikan'),
                  ),
                if (session.status != AttendanceSessionModel.statusCompleted)
                  OutlinedButton.icon(
                    onPressed: () => _changeStatus(
                      session,
                      AttendanceSessionModel.statusCompleted,
                      'Completed',
                    ),
                    icon: const Icon(Icons.task_alt_rounded, size: 16),
                    label: const Text('Selesaikan'),
                  ),
                if (session.status != AttendanceSessionModel.statusCancelled)
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.dangerText,
                      side: const BorderSide(color: AppTheme.dangerText),
                    ),
                    onPressed: () => _changeStatus(
                      session,
                      AttendanceSessionModel.statusCancelled,
                      'Cancelled',
                    ),
                    icon: const Icon(Icons.cancel_outlined, size: 16),
                    label: const Text('Batalkan Sesi'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildParticipantSection(
    AttendanceSessionModel session,
    AttendanceRecordModel? record,
    DateTime now,
  ) {
    final canCheckIn =
        record == null && session.isPublished && session.isCheckInOpen(now);
    final canCheckOut =
        record != null &&
        !record.hasCheckedOut &&
        session.isPublished &&
        session.isCheckOutOpen(now);
    final isMissingCheckout = record?.isMissingCheckout(session, now) ?? false;

    final String? statusNotice = _buildParticipantNotice(
      session: session,
      record: record,
      now: now,
      isMissingCheckout: isMissingCheckout,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Presensi Anda pada Sesi Ini',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            if (record == null)
              const AttendanceStatusBadge(
                label: 'Belum Melakukan Check-in',
                textColor: AppTheme.neutralText,
                backgroundColor: AppTheme.neutralBg,
                icon: Icons.radio_button_unchecked_rounded,
              )
            else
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
            if (statusNotice != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isMissingCheckout
                      ? AppTheme.dangerBg
                      : AppTheme.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  statusNotice,
                  style: TextStyle(
                    fontSize: 13,
                    color: isMissingCheckout
                        ? AppTheme.dangerText
                        : AppTheme.primaryDark,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    label: record != null ? 'Sudah Check-in' : 'Check-in',
                    icon: Icons.login_rounded,
                    onPressed: canCheckIn
                        ? () => _openAttendance(
                              session: session,
                              isCheckOut: false,
                            )
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    label: record?.hasCheckedOut == true
                        ? 'Sudah Check-out'
                        : 'Check-out',
                    icon: Icons.logout_rounded,
                    variant: CustomButtonVariant.secondary,
                    onPressed: canCheckOut
                        ? () => _openAttendance(
                              session: session,
                              isCheckOut: true,
                            )
                        : null,
                  ),
                ),
              ],
            ),
            if (record != null) ...[
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AttendanceDetailScreen(
                        record: record,
                        session: session,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.photo_library_outlined, size: 18),
                label: const Text('Lihat Detail & Foto Presensi'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String? _buildParticipantNotice({
    required AttendanceSessionModel session,
    required AttendanceRecordModel? record,
    required DateTime now,
    required bool isMissingCheckout,
  }) {
    if (session.status == AttendanceSessionModel.statusCancelled) {
      return 'Sesi ini telah dibatalkan oleh admin sehingga presensi tidak tersedia.';
    }
    if (session.status == AttendanceSessionModel.statusDraft) {
      return 'Sesi masih berstatus draft.';
    }
    if (isMissingCheckout) {
      return 'Peringatan: Batas akhir check-out telah berakhir dan Anda tercatat belum check-out.';
    }
    if (record == null) {
      if (session.isBeforeCheckIn(now)) {
        return 'Tombol Check-in masih dinonaktifkan. Check-in dibuka pada ${DateHelper.formatDateTime(session.checkInOpensAt)}.';
      }
      if (session.isAfterCheckInClosed(now)) {
        return 'Waktu check-in sudah ditutup pada ${DateHelper.formatDateTime(session.checkInClosesAt)}.';
      }
      if (session.predictCheckInStatus(now) == AttendanceRecordModel.statusLate) {
        return 'Check-in masih dibuka hingga ${DateHelper.formatTime(session.checkInClosesAt)}, namun akan tercatat sebagai Terlambat.';
      }
      return 'Jendela check-in sedang dibuka. Silakan ambil foto bukti kehadiran Anda.';
    }
    if (!record.hasCheckedOut) {
      if (session.isBeforeCheckOut(now)) {
        return 'Anda sudah check-in. Check-out akan dibuka pada ${DateHelper.formatDateTime(session.checkOutOpensAt)}.';
      }
      if (session.isCheckOutLate(now)) {
        return 'Peringatan: Anda telah melewati target waktu check-out (${DateHelper.formatTime(session.checkOutDueAt)}). Segera check-out sebelum ditutup.';
      }
      if (session.isCheckOutOpen(now)) {
        return 'Check-out sedang dibuka. Silakan lakukan check-out dengan kamera.';
      }
    }
    return 'Presensi check-in dan check-out pada sesi ini sudah lengkap.';
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: AppTheme.primaryBlue),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary),
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                  ),
                ),
                TextSpan(text: value),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ScheduleLine extends StatelessWidget {
  const _ScheduleLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
