import 'package:flutter/material.dart';

import '../../models/attendance_record_model.dart';
import '../../utils/app_theme.dart';
import '../../utils/dummy_data.dart';
import '../../widgets/app_state_widgets.dart';
import '../../widgets/session_card.dart';
import '../history/history_screen.dart';
import '../profile/profile_screen.dart';
import '../session/session_detail_screen.dart';
import '../session/session_list_screen.dart';

/// Dashboard utama untuk Participant beserta navigasi 4 tab (PRD 4.2 & 5.2).
class ParticipantHomeScreen extends StatefulWidget {
  const ParticipantHomeScreen({super.key});

  @override
  State<ParticipantHomeScreen> createState() => _ParticipantHomeScreenState();
}

class _ParticipantHomeScreenState extends State<ParticipantHomeScreen> {
  int _currentIndex = 0;
  ViewState _dashboardState = ViewState.success;

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildDashboardTab(),
      const SessionListScreen(isAdmin: false, embeddedInTab: true),
      const HistoryScreen(embeddedInTab: true),
      ProfileScreen(
        embeddedInTab: true,
        onProfileUpdated: () => setState(() {}),
      ),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_note_outlined),
            selectedIcon: Icon(Icons.event_note_rounded),
            label: 'Sesi',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardTab() {
    final user = DummyDataStore.instance.currentUser;
    final now = DateTime.now();
    final activeSessions = DummyDataStore.instance.getPublishedSessions();
    final records = user == null
        ? <AttendanceRecordModel>[]
        : DummyDataStore.instance.getRecordsForUser(user.uid);

    final onTimeCount = records
        .where((r) => r.checkInStatus == AttendanceRecordModel.statusOnTime)
        .length;
    final lateCount = records
        .where((r) => r.checkInStatus == AttendanceRecordModel.statusLate)
        .length;
    final missingCheckoutCount = records.where((r) {
      final session = DummyDataStore.instance.getSessionById(r.sessionId);
      return r.isMissingCheckout(session, now);
    }).length;

    return Scaffold(
      appBar: ReusableAppBar(
        title: 'Smart Attendance',
        subtitle: 'Dashboard Participant',
        automaticallyImplyLeading: false,
        actions: [
          DemoStateMenu(
            currentState: _dashboardState,
            onChanged: (state) => setState(() => _dashboardState = state),
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: switch (_dashboardState) {
          ViewState.loading => const LoadingIndicator(
              message: 'Memuat dashboard peserta...',
            ),
          ViewState.error => ErrorState(
              message: 'Gagal memuat data dashboard peserta.',
              onRetry: () =>
                  setState(() => _dashboardState = ViewState.success),
            ),
          ViewState.empty => EmptyState(
              icon: Icons.event_available_outlined,
              title: 'Belum Ada Sesi Tersedia',
              description:
                  'Saat ini belum ada sesi presensi yang dipublikasikan oleh admin.',
              actionLabel: 'Lihat Semua Sesi',
              onAction: () => setState(() => _currentIndex = 1),
            ),
          ViewState.success => ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Halo, ${user?.displayName ?? 'Peserta'}',
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.surfaceWhite,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Pantau jadwal sesi aktif dan lakukan check-in atau check-out tepat waktu.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFFDBEAFE),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryMetricCard(
                        label: 'Total Hadir',
                        value: '${records.length}',
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _SummaryMetricCard(
                        label: 'Tepat Waktu',
                        value: '$onTimeCount',
                        color: AppTheme.successText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryMetricCard(
                        label: 'Terlambat',
                        value: '$lateCount',
                        color: AppTheme.warningText,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _SummaryMetricCard(
                        label: 'Belum Checkout',
                        value: '$missingCheckoutCount',
                        color: AppTheme.dangerText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Sesi Aktif & Terdekat',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _currentIndex = 1),
                      child: const Text('Lihat Semua'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (activeSessions.isEmpty)
                  const EmptyState(
                    title: 'Belum Ada Sesi Aktif',
                    description:
                        'Belum ada sesi yang dipublikasikan untuk saat ini.',
                  )
                else
                  ...activeSessions.map((session) {
                    final record = user == null
                        ? null
                        : DummyDataStore.instance.getRecordForUserAndSession(
                            user.uid,
                            session.id,
                          );
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SessionCard(
                        session: session,
                        participantRecord: record,
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => SessionDetailScreen(
                                sessionId: session.id,
                                isAdmin: false,
                              ),
                            ),
                          );
                          if (mounted) setState(() {});
                        },
                      ),
                    );
                  }),
              ],
            ),
        },
      ),
    );
  }
}

class _SummaryMetricCard extends StatelessWidget {
  const _SummaryMetricCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
