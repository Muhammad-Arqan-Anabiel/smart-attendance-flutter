import 'package:flutter/material.dart';

import '../models/attendance_record_model.dart';
import '../models/attendance_session_model.dart';
import '../utils/app_theme.dart';

/// Badge status reusable agar status sesi, jendela waktu, dan status presensi
/// mudah dibedakan secara visual melalui warna dan ikon.
class AttendanceStatusBadge extends StatelessWidget {
  const AttendanceStatusBadge({
    super.key,
    required this.label,
    required this.textColor,
    required this.backgroundColor,
    this.icon,
    this.compact = false,
  });

  final String label;
  final Color textColor;
  final Color backgroundColor;
  final IconData? icon;
  final bool compact;

  /// Badge untuk status utama sesi (`draft`, `published`, `cancelled`, `completed`).
  factory AttendanceStatusBadge.sessionStatus(String status) {
    switch (status) {
      case AttendanceSessionModel.statusPublished:
        return const AttendanceStatusBadge(
          label: 'Dipublikasikan',
          textColor: AppTheme.infoText,
          backgroundColor: AppTheme.infoBg,
          icon: Icons.public_rounded,
        );
      case AttendanceSessionModel.statusCompleted:
        return const AttendanceStatusBadge(
          label: 'Selesai',
          textColor: AppTheme.successText,
          backgroundColor: AppTheme.successBg,
          icon: Icons.task_alt_rounded,
        );
      case AttendanceSessionModel.statusCancelled:
        return const AttendanceStatusBadge(
          label: 'Dibatalkan',
          textColor: AppTheme.dangerText,
          backgroundColor: AppTheme.dangerBg,
          icon: Icons.cancel_outlined,
        );
      case AttendanceSessionModel.statusDraft:
      default:
        return const AttendanceStatusBadge(
          label: 'Draft',
          textColor: AppTheme.neutralText,
          backgroundColor: AppTheme.neutralBg,
          icon: Icons.edit_note_rounded,
        );
    }
  }

  /// Badge untuk fase waktu sesi saat ini (`Akan Datang`, `Check-in Dibuka`, dll.).
  factory AttendanceStatusBadge.timeWindow(
    AttendanceSessionModel session,
    DateTime now,
  ) {
    final label = session.timeWindowLabel(now);
    switch (label) {
      case 'Check-in Dibuka':
        return AttendanceStatusBadge(
          label: label,
          textColor: AppTheme.successText,
          backgroundColor: AppTheme.successBg,
          icon: Icons.login_rounded,
        );
      case 'Check-out Dibuka':
        return AttendanceStatusBadge(
          label: label,
          textColor: AppTheme.infoText,
          backgroundColor: AppTheme.infoBg,
          icon: Icons.logout_rounded,
        );
      case 'Berlangsung':
        return AttendanceStatusBadge(
          label: label,
          textColor: AppTheme.infoText,
          backgroundColor: AppTheme.infoBg,
          icon: Icons.timelapse_rounded,
        );
      case 'Akan Datang':
        return AttendanceStatusBadge(
          label: label,
          textColor: AppTheme.warningText,
          backgroundColor: AppTheme.warningBg,
          icon: Icons.schedule_rounded,
        );
      case 'Dibatalkan':
        return AttendanceStatusBadge(
          label: label,
          textColor: AppTheme.dangerText,
          backgroundColor: AppTheme.dangerBg,
          icon: Icons.cancel_outlined,
        );
      default:
        return AttendanceStatusBadge(
          label: label,
          textColor: AppTheme.neutralText,
          backgroundColor: AppTheme.neutralBg,
          icon: Icons.lock_clock_outlined,
        );
    }
  }

  /// Badge untuk status check-in (`on_time` atau `late`).
  factory AttendanceStatusBadge.checkIn(String status) {
    if (status == AttendanceRecordModel.statusLate) {
      return const AttendanceStatusBadge(
        label: 'Check-in Terlambat',
        textColor: AppTheme.warningText,
        backgroundColor: AppTheme.warningBg,
        icon: Icons.warning_amber_rounded,
        compact: true,
      );
    }
    return const AttendanceStatusBadge(
      label: 'Check-in Tepat Waktu',
      textColor: AppTheme.successText,
      backgroundColor: AppTheme.successBg,
      icon: Icons.check_circle_outline_rounded,
      compact: true,
    );
  }

  /// Badge untuk status check-out (`on_time`, `late`, `not_yet`, atau `missing`).
  factory AttendanceStatusBadge.checkOut(
    String status, {
    bool isMissingCheckout = false,
  }) {
    if (isMissingCheckout) {
      return const AttendanceStatusBadge(
        label: 'Belum Checkout',
        textColor: AppTheme.dangerText,
        backgroundColor: AppTheme.dangerBg,
        icon: Icons.error_outline_rounded,
        compact: true,
      );
    }
    switch (status) {
      case AttendanceRecordModel.statusOnTime:
        return const AttendanceStatusBadge(
          label: 'Checkout Tepat Waktu',
          textColor: AppTheme.successText,
          backgroundColor: AppTheme.successBg,
          icon: Icons.check_circle_outline_rounded,
          compact: true,
        );
      case AttendanceRecordModel.statusLate:
        return const AttendanceStatusBadge(
          label: 'Checkout Terlambat',
          textColor: AppTheme.warningText,
          backgroundColor: AppTheme.warningBg,
          icon: Icons.schedule_send_rounded,
          compact: true,
        );
      case AttendanceRecordModel.statusNotYet:
      default:
        return const AttendanceStatusBadge(
          label: 'Menunggu Checkout',
          textColor: AppTheme.infoText,
          backgroundColor: AppTheme.infoBg,
          icon: Icons.hourglass_bottom_rounded,
          compact: true,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: compact ? 13 : 14, color: textColor),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              style: TextStyle(
                fontSize: compact ? 11 : 12,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
