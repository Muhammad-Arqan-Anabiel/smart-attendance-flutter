import 'package:flutter/material.dart';

import '../../models/attendance_record_model.dart';
import '../../models/attendance_session_model.dart';
import '../../utils/app_theme.dart';
import '../../utils/date_helper.dart';
import '../../utils/dummy_data.dart';
import '../../widgets/app_state_widgets.dart';
import '../../widgets/attendance_status_badge.dart';
import '../attendance/attendance_detail_screen.dart';

enum _MonitorFilter { all, onTime, late, missingCheckout }

/// Halaman Monitoring Peserta per Sesi khusus Admin (PRD 3.6 & 5.2).
class SessionMonitorScreen extends StatefulWidget {
  const SessionMonitorScreen({super.key, required this.session});

  final AttendanceSessionModel session;

  @override
  State<SessionMonitorScreen> createState() => _SessionMonitorScreenState();
}

class _SessionMonitorScreenState extends State<SessionMonitorScreen> {
  ViewState _viewState = ViewState.success;
  _MonitorFilter _filter = _MonitorFilter.all;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final allRecords = DummyDataStore.instance.getRecordsForSession(
      widget.session.id,
    );

    final totalCount = allRecords.length;
    final onTimeCount = allRecords
        .where((r) => r.checkInStatus == AttendanceRecordModel.statusOnTime)
        .length;
    final lateCount = allRecords
        .where((r) => r.checkInStatus == AttendanceRecordModel.statusLate)
        .length;
    final missingCount = allRecords
        .where((r) => r.isMissingCheckout(widget.session, now))
        .length;

    final filteredRecords = allRecords.where((record) {
      switch (_filter) {
        case _MonitorFilter.all:
          return true;
        case _MonitorFilter.onTime:
          return record.checkInStatus == AttendanceRecordModel.statusOnTime;
        case _MonitorFilter.late:
          return record.checkInStatus == AttendanceRecordModel.statusLate;
        case _MonitorFilter.missingCheckout:
          return record.isMissingCheckout(widget.session, now);
      }
    }).toList();

    final effectiveState =
        _viewState == ViewState.success && filteredRecords.isEmpty
            ? ViewState.empty
            : _viewState;

    return Scaffold(
      appBar: ReusableAppBar(
        title: 'Monitoring Peserta',
        subtitle: widget.session.title,
        actions: [
          DemoStateMenu(
            currentState: _viewState,
            onChanged: (state) => setState(() => _viewState = state),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppTheme.surfaceWhite,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _StatPill(
                      label: 'Hadir',
                      value: '$totalCount',
                      color: AppTheme.infoText,
                      bgColor: AppTheme.infoBg,
                    ),
                    _StatPill(
                      label: 'Tepat Waktu',
                      value: '$onTimeCount',
                      color: AppTheme.successText,
                      bgColor: AppTheme.successBg,
                    ),
                    _StatPill(
                      label: 'Terlambat',
                      value: '$lateCount',
                      color: AppTheme.warningText,
                      bgColor: AppTheme.warningBg,
                    ),
                    _StatPill(
                      label: 'Belum Checkout',
                      value: '$missingCount',
                      color: AppTheme.dangerText,
                      bgColor: AppTheme.dangerBg,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('Semua', _MonitorFilter.all),
                      const SizedBox(width: 8),
                      _buildFilterChip('Tepat Waktu', _MonitorFilter.onTime),
                      const SizedBox(width: 8),
                      _buildFilterChip('Terlambat', _MonitorFilter.late),
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        'Belum Checkout',
                        _MonitorFilter.missingCheckout,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: switch (effectiveState) {
                ViewState.loading => const LoadingIndicator(
                    message: 'Memuat daftar presensi peserta...',
                  ),
                ViewState.empty => const EmptyState(
                    icon: Icons.people_outline_rounded,
                    title: 'Belum Ada Data Peserta',
                    description:
                        'Belum ada peserta yang sesuai dengan filter monitoring ini.',
                  ),
                ViewState.error => ErrorState(
                    message: 'Gagal memuat data monitoring peserta.',
                    onRetry: () =>
                        setState(() => _viewState = ViewState.success),
                  ),
                ViewState.success => ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredRecords.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final record = filteredRecords[index];
                      final isMissing = record.isMissingCheckout(
                        widget.session,
                        now,
                      );

                      return Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => AttendanceDetailScreen(
                                  record: record,
                                  session: widget.session,
                                  isAdminView: true,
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
                                        record.participantName,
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
                                const SizedBox(height: 6),
                                Text(
                                  'Check-in: ${record.checkInAt != null ? DateHelper.formatTime(record.checkInAt!) : '-'}  •  Check-out: ${record.checkOutAt != null ? DateHelper.formatTime(record.checkOutAt!) : '-'}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.textSecondary,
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
                                      isMissingCheckout: isMissing,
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
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, _MonitorFilter value) {
    final selected = _filter == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: AppTheme.primarySoft,
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: selected ? AppTheme.primaryBlue : AppTheme.textSecondary,
      ),
      side: BorderSide(
        color: selected ? AppTheme.primaryBlue : AppTheme.borderColor,
      ),
      onSelected: (_) => setState(() => _filter = value),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    required this.color,
    required this.bgColor,
  });

  final String label;
  final String value;
  final Color color;
  final Color bgColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
