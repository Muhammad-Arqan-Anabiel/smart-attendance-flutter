import 'package:flutter/material.dart';

import '../../models/attendance_session_model.dart';
import '../../utils/app_theme.dart';
import '../../utils/dummy_data.dart';
import '../../widgets/app_state_widgets.dart';
import '../../widgets/session_card.dart';
import 'session_detail_screen.dart';
import 'session_form_screen.dart';

/// Halaman Daftar Sesi untuk Participant maupun Admin (PRD 3.3 & 5.2).
class SessionListScreen extends StatefulWidget {
  const SessionListScreen({
    super.key,
    required this.isAdmin,
    this.embeddedInTab = false,
  });

  final bool isAdmin;
  final bool embeddedInTab;

  @override
  State<SessionListScreen> createState() => _SessionListScreenState();
}

class _SessionListScreenState extends State<SessionListScreen> {
  ViewState _viewState = ViewState.success;
  String _selectedFilter = 'all';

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
    final now = DateTime.now();
    final user = DummyDataStore.instance.currentUser;
    final allSessions = widget.isAdmin
        ? DummyDataStore.instance.getAllSessions()
        : DummyDataStore.instance.getPublishedSessions(includeFinished: true);

    final filteredSessions = allSessions.where((session) {
      if (_selectedFilter == 'all') return true;
      if (widget.isAdmin) {
        return session.status == _selectedFilter;
      }
      if (_selectedFilter == 'active') {
        return session.isPublished &&
            (session.isCheckInOpen(now) || session.isCheckOutOpen(now));
      }
      if (_selectedFilter == 'upcoming') {
        return session.isPublished && session.isBeforeCheckIn(now);
      }
      if (_selectedFilter == 'finished') {
        return session.status == AttendanceSessionModel.statusCompleted ||
            session.status == AttendanceSessionModel.statusCancelled;
      }
      return true;
    }).toList();

    final effectiveState =
        _viewState == ViewState.success && filteredSessions.isEmpty
            ? ViewState.empty
            : _viewState;

    return Scaffold(
      appBar: ReusableAppBar(
        title: widget.isAdmin ? 'Kelola Sesi' : 'Daftar Sesi',
        automaticallyImplyLeading: !widget.embeddedInTab,
        actions: [
          DemoStateMenu(
            currentState: _viewState,
            onChanged: (state) => setState(() => _viewState = state),
          ),
        ],
      ),
      floatingActionButton: widget.isAdmin
          ? FloatingActionButton.extended(
              onPressed: _openCreateSession,
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: AppTheme.surfaceWhite,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah Sesi'),
            )
          : null,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppTheme.surfaceWhite,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: widget.isAdmin
                    ? [
                        _buildFilterChip('Semua', 'all'),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                          'Published',
                          AttendanceSessionModel.statusPublished,
                        ),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                          'Draft',
                          AttendanceSessionModel.statusDraft,
                        ),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                          'Completed',
                          AttendanceSessionModel.statusCompleted,
                        ),
                        const SizedBox(width: 8),
                        _buildFilterChip(
                          'Cancelled',
                          AttendanceSessionModel.statusCancelled,
                        ),
                      ]
                    : [
                        _buildFilterChip('Semua', 'all'),
                        const SizedBox(width: 8),
                        _buildFilterChip('Sedang Dibuka', 'active'),
                        const SizedBox(width: 8),
                        _buildFilterChip('Akan Datang', 'upcoming'),
                        const SizedBox(width: 8),
                        _buildFilterChip('Selesai / Batal', 'finished'),
                      ],
              ),
            ),
          ),
          const Divider(),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: switch (effectiveState) {
                ViewState.loading => const LoadingIndicator(
                    message: 'Memuat daftar sesi...',
                  ),
                ViewState.empty => EmptyState(
                    icon: Icons.event_busy_outlined,
                    title: 'Belum Ada Sesi',
                    description: widget.isAdmin
                        ? 'Belum ada sesi pada kategori ini. Buat sesi baru untuk memulai.'
                        : 'Belum ada sesi presensi tersedia pada kategori ini.',
                    actionLabel: widget.isAdmin ? 'Buat Sesi' : null,
                    onAction: widget.isAdmin ? _openCreateSession : null,
                  ),
                ViewState.error => ErrorState(
                    message: 'Gagal memuat daftar sesi. Silakan coba lagi.',
                    onRetry: () =>
                        setState(() => _viewState = ViewState.success),
                  ),
                ViewState.success => ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      16,
                      16,
                      widget.isAdmin ? 88 : 16,
                    ),
                    itemCount: filteredSessions.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final session = filteredSessions[index];
                      final record = (!widget.isAdmin && user != null)
                          ? DummyDataStore.instance.getRecordForUserAndSession(
                              user.uid,
                              session.id,
                            )
                          : null;
                      final count = widget.isAdmin
                          ? DummyDataStore.instance
                                .getRecordsForSession(session.id)
                                .length
                          : 0;

                      return SessionCard(
                        session: session,
                        isAdmin: widget.isAdmin,
                        participantRecord: record,
                        participantCount: count,
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => SessionDetailScreen(
                                sessionId: session.id,
                                isAdmin: widget.isAdmin,
                              ),
                            ),
                          );
                          if (mounted) setState(() {});
                        },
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

  Widget _buildFilterChip(String label, String value) {
    final selected = _selectedFilter == value;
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
      onSelected: (_) => setState(() => _selectedFilter = value),
    );
  }
}
