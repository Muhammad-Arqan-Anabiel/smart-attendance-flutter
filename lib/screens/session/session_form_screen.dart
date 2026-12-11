import 'package:flutter/material.dart';

import '../../models/attendance_session_model.dart';
import '../../utils/app_theme.dart';
import '../../utils/date_helper.dart';
import '../../utils/dummy_data.dart';
import '../../utils/validators.dart';
import '../../widgets/app_state_widgets.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

/// Halaman Form Tambah dan Edit Sesi Presensi khusus Admin (PRD 3.3 & 5.2).
class SessionFormScreen extends StatefulWidget {
  const SessionFormScreen({super.key, this.session});

  final AttendanceSessionModel? session;

  bool get isEdit => session != null;

  @override
  State<SessionFormScreen> createState() => _SessionFormScreenState();
}

class _SessionFormScreenState extends State<SessionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _locationController;

  late String _status;
  late DateTime _startAt;
  late DateTime _endAt;
  late DateTime _checkInOpensAt;
  late DateTime _checkInOnTimeUntil;
  late DateTime _checkInClosesAt;
  late DateTime _checkOutOpensAt;
  late DateTime _checkOutDueAt;
  late DateTime _checkOutClosesAt;

  String? _scheduleError;

  @override
  void initState() {
    super.initState();
    final existing = widget.session;
    final base = DateTime.now().add(const Duration(hours: 2));
    final roundedBase = DateTime(base.year, base.month, base.day, base.hour);

    _titleController = TextEditingController(text: existing?.title ?? '');
    _descriptionController = TextEditingController(
      text: existing?.description ?? '',
    );
    _locationController = TextEditingController(text: existing?.location ?? '');
    _status = existing?.status ?? AttendanceSessionModel.statusDraft;

    _startAt = existing?.startAt ?? roundedBase;
    _endAt = existing?.endAt ?? roundedBase.add(const Duration(hours: 3));
    _checkInOpensAt =
        existing?.checkInOpensAt ??
        roundedBase.subtract(const Duration(minutes: 30));
    _checkInOnTimeUntil = existing?.checkInOnTimeUntil ?? roundedBase;
    _checkInClosesAt =
        existing?.checkInClosesAt ?? roundedBase.add(const Duration(hours: 1));
    _checkOutOpensAt =
        existing?.checkOutOpensAt ??
        roundedBase.add(const Duration(hours: 2, minutes: 30));
    _checkOutDueAt =
        existing?.checkOutDueAt ?? roundedBase.add(const Duration(hours: 3));
    _checkOutClosesAt =
        existing?.checkOutClosesAt ??
        roundedBase.add(const Duration(hours: 3, minutes: 30));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime({
    required DateTime current,
    required ValueChanged<DateTime> onSelected,
  }) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2024),
      lastDate: DateTime(2032),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (pickedTime == null || !mounted) return;

    onSelected(
      DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      ),
    );
  }

  void _saveSession() {
    final formValid = _formKey.currentState?.validate() ?? false;
    final scheduleError = Validators.validateSessionSchedule(
      startAt: _startAt,
      endAt: _endAt,
      checkInOpensAt: _checkInOpensAt,
      checkInOnTimeUntil: _checkInOnTimeUntil,
      checkInClosesAt: _checkInClosesAt,
      checkOutOpensAt: _checkOutOpensAt,
      checkOutDueAt: _checkOutDueAt,
      checkOutClosesAt: _checkOutClosesAt,
    );

    setState(() => _scheduleError = scheduleError);
    if (!formValid || scheduleError != null) return;

    final now = DateTime.now();
    final adminUid = DummyDataStore.instance.currentUser?.uid ?? 'admin_001';

    if (widget.isEdit) {
      final updated = widget.session!.copyWith(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        location: _locationController.text.trim(),
        startAt: _startAt,
        endAt: _endAt,
        checkInOpensAt: _checkInOpensAt,
        checkInOnTimeUntil: _checkInOnTimeUntil,
        checkInClosesAt: _checkInClosesAt,
        checkOutOpensAt: _checkOutOpensAt,
        checkOutDueAt: _checkOutDueAt,
        checkOutClosesAt: _checkOutClosesAt,
        status: _status,
        updatedAt: now,
      );
      DummyDataStore.instance.updateSession(updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perubahan sesi berhasil disimpan.')),
      );
      Navigator.of(context).pop(updated);
    } else {
      final created = AttendanceSessionModel(
        id: 'session_${now.millisecondsSinceEpoch}',
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        location: _locationController.text.trim(),
        startAt: _startAt,
        endAt: _endAt,
        checkInOpensAt: _checkInOpensAt,
        checkInOnTimeUntil: _checkInOnTimeUntil,
        checkInClosesAt: _checkInClosesAt,
        checkOutOpensAt: _checkOutOpensAt,
        checkOutDueAt: _checkOutDueAt,
        checkOutClosesAt: _checkOutClosesAt,
        status: _status,
        createdBy: adminUid,
        createdAt: now,
        updatedAt: now,
      );
      DummyDataStore.instance.addSession(created);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sesi baru berhasil dibuat.')),
      );
      Navigator.of(context).pop(created);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ReusableAppBar(
        title: widget.isEdit ? 'Edit Sesi Presensi' : 'Tambah Sesi Presensi',
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Informasi Kegiatan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    CustomTextField(
                      controller: _titleController,
                      label: 'Nama Sesi',
                      hintText: 'Contoh: Workshop Flutter Dasar',
                      prefixIcon: Icons.event_note_outlined,
                      validator: (v) =>
                          Validators.validateRequired(v, 'Nama sesi'),
                    ),
                    const SizedBox(height: 14),
                    CustomTextField(
                      controller: _descriptionController,
                      label: 'Deskripsi',
                      hintText: 'Jelaskan tujuan atau agenda kegiatan',
                      prefixIcon: Icons.description_outlined,
                      maxLines: 3,
                      validator: (v) =>
                          Validators.validateRequired(v, 'Deskripsi'),
                    ),
                    const SizedBox(height: 14),
                    CustomTextField(
                      controller: _locationController,
                      label: 'Lokasi',
                      hintText: 'Contoh: Lab Komputer A',
                      prefixIcon: Icons.location_on_outlined,
                      validator: (v) =>
                          Validators.validateRequired(v, 'Lokasi'),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Status Sesi',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: _status,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(
                          Icons.flag_outlined,
                          size: 20,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: AttendanceSessionModel.statusDraft,
                          child: Text(
                            'Draft (Belum terlihat peserta)',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        DropdownMenuItem(
                          value: AttendanceSessionModel.statusPublished,
                          child: Text(
                            'Published (Terlihat peserta)',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        DropdownMenuItem(
                          value: AttendanceSessionModel.statusCompleted,
                          child: Text(
                            'Completed (Selesai)',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        DropdownMenuItem(
                          value: AttendanceSessionModel.statusCancelled,
                          child: Text(
                            'Cancelled (Dibatalkan)',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _status = value);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Jadwal Kegiatan & Presensi',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _DateTimePickerTile(
                      label: 'Waktu Mulai Kegiatan',
                      value: _startAt,
                      onTap: () => _pickDateTime(
                        current: _startAt,
                        onSelected: (d) => setState(() => _startAt = d),
                      ),
                    ),
                    _DateTimePickerTile(
                      label: 'Waktu Selesai Kegiatan',
                      value: _endAt,
                      onTap: () => _pickDateTime(
                        current: _endAt,
                        onSelected: (d) => setState(() => _endAt = d),
                      ),
                    ),
                    const Divider(height: 24),
                    _DateTimePickerTile(
                      label: 'Check-in Dibuka',
                      value: _checkInOpensAt,
                      onTap: () => _pickDateTime(
                        current: _checkInOpensAt,
                        onSelected: (d) => setState(() => _checkInOpensAt = d),
                      ),
                    ),
                    _DateTimePickerTile(
                      label: 'Batas Tepat Waktu Check-in',
                      value: _checkInOnTimeUntil,
                      onTap: () => _pickDateTime(
                        current: _checkInOnTimeUntil,
                        onSelected: (d) =>
                            setState(() => _checkInOnTimeUntil = d),
                      ),
                    ),
                    _DateTimePickerTile(
                      label: 'Check-in Ditutup',
                      value: _checkInClosesAt,
                      onTap: () => _pickDateTime(
                        current: _checkInClosesAt,
                        onSelected: (d) => setState(() => _checkInClosesAt = d),
                      ),
                    ),
                    const Divider(height: 24),
                    _DateTimePickerTile(
                      label: 'Check-out Dibuka',
                      value: _checkOutOpensAt,
                      onTap: () => _pickDateTime(
                        current: _checkOutOpensAt,
                        onSelected: (d) => setState(() => _checkOutOpensAt = d),
                      ),
                    ),
                    _DateTimePickerTile(
                      label: 'Batas Check-out (Target)',
                      value: _checkOutDueAt,
                      onTap: () => _pickDateTime(
                        current: _checkOutDueAt,
                        onSelected: (d) => setState(() => _checkOutDueAt = d),
                      ),
                    ),
                    _DateTimePickerTile(
                      label: 'Check-out Ditutup',
                      value: _checkOutClosesAt,
                      onTap: () => _pickDateTime(
                        current: _checkOutClosesAt,
                        onSelected: (d) =>
                            setState(() => _checkOutClosesAt = d),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_scheduleError != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.dangerBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: AppTheme.dangerText,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _scheduleError!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.dangerText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 20),
            CustomButton(
              label: widget.isEdit ? 'Simpan Perubahan' : 'Simpan Sesi',
              icon: Icons.save_outlined,
              onPressed: _saveSession,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _DateTimePickerTile extends StatelessWidget {
  const _DateTimePickerTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final DateTime value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: AppTheme.scaffoldBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppTheme.borderColor),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      DateHelper.formatDateTime(value),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.edit_calendar_outlined,
                size: 18,
                color: AppTheme.primaryBlue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
