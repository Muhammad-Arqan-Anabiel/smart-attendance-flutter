import 'package:flutter/material.dart';

import '../../models/attendance_record_model.dart';
import '../../utils/app_theme.dart';
import '../../utils/date_helper.dart';
import '../../utils/dummy_data.dart';
import '../../widgets/app_state_widgets.dart';
import '../../widgets/attendance_status_badge.dart';
import '../attendance/attendance_detail_screen.dart';

/// Halaman Riwayat Presensi pribadi untuk Participant (PRD 3.6 & 5.2).
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, this.embeddedInTab = false});

  final bool embeddedInTab;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  ViewState _viewState = ViewState.success;

  @override
  Widget build(BuildContext context) {
    final user = DummyDataStore.instance.currentUser;
    final records = user == null
        ? <AttendanceRecordModel>[]
        : DummyDataStore.instance.getRecordsForUser(user.uid);
    final effectiveState =
        _viewState == ViewState.success && records.isEmpty
            ? ViewState.empty
            : _viewState;

    return Scaffold(
      appBar: ReusableAppBar(
        title: 'Riwayat Presensi',
        automaticallyImplyLeading: !widget.embeddedInTab,
        actions: [
          DemoStateMenu(
            currentState: _viewState,
            onChanged: (state) => setState(() => _viewState = state),
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: switch (effectiveState) {
          ViewState.loading => const LoadingIndicator(
              message: 'Memuat riwayat presensi...',
            ),
          ViewState.empty => const EmptyState(
              icon: Icons.history_toggle_off_rounded,
              title: 'Belum Ada Riwayat Presensi',
              description:
                  'Anda belum pernah melakukan check-in pada sesi mana pun.',
            ),
          ViewState.error => ErrorState(
              message: 'Gagal memuat riwayat presensi. Silakan coba kembali.',
              onRetry: () => setState(() => _viewState = ViewState.success),
            ),
          ViewState.success => ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: records.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final record = records[index];
                final session = DummyDataStore.instance.getSessionById(
                  record.sessionId,
                );
                final isMissingCheckout = record.isMissingCheckout(
                  session,
                  DateTime.now(),
                );

                return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => AttendanceDetailScreen(
                            record: record,
                            session: session,
                          ),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  record.sessionTitle,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: AppTheme.textMuted,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Check-in: ${record.checkInAt != null ? DateHelper.formatDateTime(record.checkInAt!) : '-'}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Check-out: ${record.checkOutAt != null ? DateHelper.formatDateTime(record.checkOutAt!) : (isMissingCheckout ? 'Belum checkout (batas lewat)' : 'Belum checkout')}',
                            style: TextStyle(
                              fontSize: 13,
                              color: isMissingCheckout
                                  ? AppTheme.dangerText
                                  : AppTheme.textSecondary,
                              fontWeight: isMissingCheckout
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              AttendanceStatusBadge.checkIn(
                                record.checkInStatus,
                              ),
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
                );
              },
            ),
        },
      ),
    );
  }
}
