import 'package:flutter/material.dart';

import '../models/attendance_record_model.dart';
import '../models/attendance_session_model.dart';
import '../utils/app_theme.dart';
import '../utils/date_helper.dart';
import 'attendance_status_badge.dart';

/// Kartu ringkasan satu sesi presensi yang digunakan di dashboard maupun daftar sesi.
class SessionCard extends StatelessWidget {
  const SessionCard({
    super.key,
    required this.session,
    required this.onTap,
    this.isAdmin = false,
    this.participantRecord,
    this.participantCount = 0,
  });

  final AttendanceSessionModel session;
  final VoidCallback onTap;
  final bool isAdmin;
  final AttendanceRecordModel? participantRecord;
  final int participantCount;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final record = participantRecord;
    final isMissingCheckout = record?.isMissingCheckout(session, now) ?? false;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      session.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (isAdmin)
                    AttendanceStatusBadge.sessionStatus(session.status)
                  else
                    AttendanceStatusBadge.timeWindow(session, now),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                session.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
              _InfoLine(
                icon: Icons.calendar_today_outlined,
                text:
                    '${DateHelper.formatDate(session.startAt)} • ${DateHelper.formatTimeRange(session.startAt, session.endAt)}',
              ),
              const SizedBox(height: 6),
              _InfoLine(
                icon: Icons.location_on_outlined,
                text: session.location,
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 10),
              if (isAdmin)
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      AttendanceStatusBadge.timeWindow(session, now),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.people_outline_rounded,
                            size: 16,
                            color: AppTheme.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$participantCount peserta',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (record == null)
                      const AttendanceStatusBadge(
                        label: 'Belum Check-in',
                        textColor: AppTheme.neutralText,
                        backgroundColor: AppTheme.neutralBg,
                        icon: Icons.radio_button_unchecked_rounded,
                        compact: true,
                      )
                    else ...[
                      AttendanceStatusBadge.checkIn(record.checkInStatus),
                      AttendanceStatusBadge.checkOut(
                        record.checkOutStatus,
                        isMissingCheckout: isMissingCheckout,
                      ),
                    ],
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppTheme.textSecondary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
