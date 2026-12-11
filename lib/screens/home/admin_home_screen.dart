import 'package:flutter/material.dart';

import '../../models/attendance_session_model.dart';
import '../../utils/app_theme.dart';
import '../../utils/dummy_data.dart';
import '../../widgets/app_state_widgets.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/session_card.dart';
import '../profile/profile_screen.dart';
import '../session/session_detail_screen.dart';
import '../session/session_form_screen.dart';
import '../session/session_list_screen.dart';

/// Dashboard utama untuk Admin beserta navigasi 3 tab (PRD 4.1 & 5.2).
class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _currentIndex = 0;
  ViewState _dashboardState = ViewState.success;

  Future<void> _openCreateSession() async {
    final created = await Navigator.of(context).push<AttendanceSessionModel>(
      MaterialPageRoute<AttendanceSessionModel>(
        builder: (_) => const SessionFormScreen(),
      ),
    );
    if (created != null && mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildDashboardTab(),
      const SessionListScreen(isAdmin: true, embeddedInTab: true),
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
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_note_outlined),
            selectedIcon: Icon(Icons.event_note_rounded),
            label: 'Kelola Sesi',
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
    final sessions = DummyDataStore.instance.getAllSessions();

    final publishedCount = sessions.where((s) => s.isPublished).length;
    int totalRecords = 0;
    int missingCheckoutCount = 0;
    for (final session in sessions) {
      final records = DummyDataStore.instance.getRecordsForSession(session.id);
      totalRecords += records.length;
      missingCheckoutCount += records
          .where((r) => r.isMissingCheckout(session, now))
          .length;
    }

    return Scaffold(
      appBar: ReusableAppBar(
        title: 'Smart Attendance',
        subtitle: 'Dashboard Admin',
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
              message: 'Memuat dashboard admin...',
            ),
          ViewState.error => ErrorState(
              message: 'Gagal memuat data dashboard admin.',
              onRetry: () =>
                  setState(() => _dashboardState = ViewState.success),
            ),
          ViewState.empty => EmptyState(
              icon: Icons.event_note_outlined,
              title: 'Belum Ada Sesi Dibuat',
              description:
                  'Buat sesi presensi pertama agar peserta dapat mulai melakukan presensi.',
              actionLabel: 'Buat Sesi Baru',
              onAction: _openCreateSession,
            ),
          ViewState.success => ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryDark,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Selamat datang, ${user?.displayName ?? 'Admin'}',
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.surfaceWhite,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Kelola sesi presensi, pantau keterlambatan, dan cek peserta yang belum check-out.',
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
                      child: _AdminStatCard(
                        label: 'Total Sesi',
                        value: '${sessions.length}',
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _AdminStatCard(
                        label: 'Dipublikasikan',
                        value: '$publishedCount',
                        color: AppTheme.successText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _AdminStatCard(
                        label: 'Total Presensi',
                        value: '$totalRecords',
                        color: AppTheme.infoText,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _AdminStatCard(
                        label: 'Belum Checkout',
                        value: '$missingCheckoutCount',
                        color: AppTheme.dangerText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                CustomButton(
                  label: 'Buat Sesi Presensi Baru',
                  icon: Icons.add_circle_outline_rounded,
                  onPressed: _openCreateSession,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Daftar Sesi Terbaru',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _currentIndex = 1),
                      child: const Text('Kelola Semua'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...sessions.take(3).map((session) {
                  final count = DummyDataStore.instance
                      .getRecordsForSession(session.id)
                      .length;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SessionCard(
                      session: session,
                      isAdmin: true,
                      participantCount: count,
                      onTap: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => SessionDetailScreen(
                              sessionId: session.id,
                              isAdmin: true,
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

class _AdminStatCard extends StatelessWidget {
  const _AdminStatCard({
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
