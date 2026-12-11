import '../models/attendance_record_model.dart';
import '../models/attendance_session_model.dart';
import '../models/user_model.dart';

/// Penyimpanan data dummy di memori khusus Fase 2 (sebelum integrasi Firebase).
/// Seluruh state autentikasi, daftar sesi, dan riwayat presensi sementara dikelola di sini.
class DummyDataStore {
  DummyDataStore._() {
    _seedInitialData();
  }

  /// Instance tunggal agar seluruh layar membaca data dummy yang sinkron.
  static final DummyDataStore instance = DummyDataStore._();

  UserModel? currentUser;
  final Map<String, String> _passwords = {};
  final List<UserModel> _users = [];
  final List<AttendanceSessionModel> _sessions = [];
  final List<AttendanceRecordModel> _records = [];

  /// Mengisi ulang seluruh data dummy ke kondisi awal (juga berguna untuk unit/widget test).
  void reset() {
    currentUser = null;
    _passwords.clear();
    _users.clear();
    _sessions.clear();
    _records.clear();
    _seedInitialData();
  }

  void _seedInitialData() {
    final now = DateTime.now();

    final ahmad = UserModel(
      uid: 'user_001',
      displayName: 'Ahmad Pratama',
      email: 'ahmad@smartattendance.id',
      phone: '081234567890',
      role: UserModel.roleParticipant,
      createdAt: now.subtract(const Duration(days: 14)),
      updatedAt: now.subtract(const Duration(days: 2)),
    );

    final admin = UserModel(
      uid: 'admin_001',
      displayName: 'Budi Santoso',
      email: 'admin@smartattendance.id',
      phone: '081122334455',
      role: UserModel.roleAdmin,
      createdAt: now.subtract(const Duration(days: 30)),
      updatedAt: now.subtract(const Duration(days: 1)),
    );

    final siti = UserModel(
      uid: 'user_002',
      displayName: 'Siti Rahma',
      email: 'siti@smartattendance.id',
      phone: '085612341234',
      role: UserModel.roleParticipant,
      createdAt: now.subtract(const Duration(days: 12)),
      updatedAt: now.subtract(const Duration(days: 3)),
    );

    final rizky = UserModel(
      uid: 'user_003',
      displayName: 'Rizky Hidayat',
      email: 'rizky@smartattendance.id',
      phone: '087899887766',
      role: UserModel.roleParticipant,
      createdAt: now.subtract(const Duration(days: 10)),
      updatedAt: now.subtract(const Duration(days: 1)),
    );

    final dewi = UserModel(
      uid: 'user_004',
      displayName: 'Dewi Lestari',
      email: 'dewi@smartattendance.id',
      phone: null,
      role: UserModel.roleParticipant,
      createdAt: now.subtract(const Duration(days: 8)),
      updatedAt: now.subtract(const Duration(days: 1)),
    );

    _users.addAll([ahmad, admin, siti, rizky, dewi]);
    for (final user in _users) {
      _passwords[user.email] = '123456';
    }

    // 1. Sesi published dengan jendela check-in sedang terbuka (status awal on_time).
    final sessionCheckInOpen = AttendanceSessionModel(
      id: 'session_001',
      title: 'Workshop Flutter UI & Widget',
      description:
          'Latihan membangun komponen antarmuka Flutter yang rapi, responsif, dan reusable menggunakan Material 3.',
      location: 'Lab Komputer A - Lantai 2',
      startAt: now.add(const Duration(minutes: 30)),
      endAt: now.add(const Duration(hours: 3)),
      checkInOpensAt: now.subtract(const Duration(minutes: 30)),
      checkInOnTimeUntil: now.add(const Duration(minutes: 30)),
      checkInClosesAt: now.add(const Duration(hours: 1, minutes: 30)),
      checkOutOpensAt: now.add(const Duration(hours: 2, minutes: 30)),
      checkOutDueAt: now.add(const Duration(hours: 3)),
      checkOutClosesAt: now.add(const Duration(hours: 3, minutes: 30)),
      status: AttendanceSessionModel.statusPublished,
      createdBy: admin.uid,
      createdAt: now.subtract(const Duration(days: 2)),
      updatedAt: now.subtract(const Duration(hours: 5)),
    );

    // 2. Sesi published dengan jendela check-out sedang dibuka (Ahmad sudah check-in).
    final sessionCheckOutOpen = AttendanceSessionModel(
      id: 'session_002',
      title: 'Praktikum State & Navigasi',
      description:
          'Sesi praktik perpindahan halaman, validasi form, dan pengelolaan state lokal pada aplikasi mobile.',
      location: 'Ruang Studio Informatika',
      startAt: now.subtract(const Duration(hours: 2)),
      endAt: now.add(const Duration(minutes: 15)),
      checkInOpensAt: now.subtract(const Duration(hours: 2, minutes: 30)),
      checkInOnTimeUntil: now.subtract(const Duration(hours: 1, minutes: 45)),
      checkInClosesAt: now.subtract(const Duration(hours: 1)),
      checkOutOpensAt: now.subtract(const Duration(minutes: 20)),
      checkOutDueAt: now.add(const Duration(minutes: 20)),
      checkOutClosesAt: now.add(const Duration(minutes: 50)),
      status: AttendanceSessionModel.statusPublished,
      createdBy: admin.uid,
      createdAt: now.subtract(const Duration(days: 3)),
      updatedAt: now.subtract(const Duration(hours: 3)),
    );

    // 3. Sesi published yang akan datang (check-in belum dibuka).
    final sessionUpcoming = AttendanceSessionModel(
      id: 'session_003',
      title: 'Seminar Arsitektur Firebase',
      description:
          'Pengenalan integrasi Firebase Authentication, Cloud Firestore, dan Security Rules untuk aplikasi Android.',
      location: 'Auditorium Utama Gedung B',
      startAt: now.add(const Duration(days: 1, hours: 2)),
      endAt: now.add(const Duration(days: 1, hours: 5)),
      checkInOpensAt: now.add(const Duration(days: 1, hours: 1)),
      checkInOnTimeUntil: now.add(const Duration(days: 1, hours: 2)),
      checkInClosesAt: now.add(const Duration(days: 1, hours: 3)),
      checkOutOpensAt: now.add(const Duration(days: 1, hours: 4, minutes: 30)),
      checkOutDueAt: now.add(const Duration(days: 1, hours: 5)),
      checkOutClosesAt: now.add(const Duration(days: 1, hours: 5, minutes: 30)),
      status: AttendanceSessionModel.statusPublished,
      createdBy: admin.uid,
      createdAt: now.subtract(const Duration(days: 1)),
      updatedAt: now.subtract(const Duration(hours: 10)),
    );

    // 4. Sesi selesai kemarin (berisi variasi on_time, late, dan missing checkout).
    final sessionCompleted = AttendanceSessionModel(
      id: 'session_004',
      title: 'Pelatihan Dasar Dart',
      description:
          'Pembahasan sintaks dasar Dart, null safety, asynchronous programming, dan pemodelan class.',
      location: 'Lab Komputer B - Lantai 1',
      startAt: now.subtract(const Duration(days: 1, hours: 4)),
      endAt: now.subtract(const Duration(days: 1, hours: 1)),
      checkInOpensAt: now.subtract(const Duration(days: 1, hours: 5)),
      checkInOnTimeUntil: now.subtract(const Duration(days: 1, hours: 4)),
      checkInClosesAt: now.subtract(const Duration(days: 1, hours: 3)),
      checkOutOpensAt: now.subtract(
        const Duration(days: 1, hours: 1, minutes: 30),
      ),
      checkOutDueAt: now.subtract(const Duration(days: 1, hours: 1)),
      checkOutClosesAt: now.subtract(const Duration(days: 1, minutes: 30)),
      status: AttendanceSessionModel.statusCompleted,
      createdBy: admin.uid,
      createdAt: now.subtract(const Duration(days: 5)),
      updatedAt: now.subtract(const Duration(days: 1)),
    );

    // 5. Sesi draft (hanya tampil untuk Admin, disembunyikan dari Participant).
    final sessionDraft = AttendanceSessionModel(
      id: 'session_005',
      title: 'Evaluasi Akhir Bootcamp',
      description:
          'Draf jadwal presentasi project akhir Smart Attendance dan penilaian kode.',
      location: 'Ruang Rapat Dosen',
      startAt: now.add(const Duration(days: 4, hours: 1)),
      endAt: now.add(const Duration(days: 4, hours: 4)),
      checkInOpensAt: now.add(const Duration(days: 4)),
      checkInOnTimeUntil: now.add(const Duration(days: 4, hours: 1)),
      checkInClosesAt: now.add(const Duration(days: 4, hours: 2)),
      checkOutOpensAt: now.add(const Duration(days: 4, hours: 3, minutes: 30)),
      checkOutDueAt: now.add(const Duration(days: 4, hours: 4)),
      checkOutClosesAt: now.add(const Duration(days: 4, hours: 4, minutes: 30)),
      status: AttendanceSessionModel.statusDraft,
      createdBy: admin.uid,
      createdAt: now.subtract(const Duration(hours: 6)),
      updatedAt: now.subtract(const Duration(hours: 2)),
    );

    // 6. Sesi dibatalkan.
    final sessionCancelled = AttendanceSessionModel(
      id: 'session_006',
      title: 'Kelas Tambahan UI Kit',
      description: 'Kelas dibatalkan karena penyesuaian jadwal praktikum.',
      location: 'Ruang 304',
      startAt: now.add(const Duration(days: 2, hours: 2)),
      endAt: now.add(const Duration(days: 2, hours: 4)),
      checkInOpensAt: now.add(const Duration(days: 2, hours: 1)),
      checkInOnTimeUntil: now.add(const Duration(days: 2, hours: 2)),
      checkInClosesAt: now.add(const Duration(days: 2, hours: 3)),
      checkOutOpensAt: now.add(const Duration(days: 2, hours: 3, minutes: 30)),
      checkOutDueAt: now.add(const Duration(days: 2, hours: 4)),
      checkOutClosesAt: now.add(const Duration(days: 2, hours: 4, minutes: 30)),
      status: AttendanceSessionModel.statusCancelled,
      createdBy: admin.uid,
      createdAt: now.subtract(const Duration(days: 4)),
      updatedAt: now.subtract(const Duration(days: 1)),
    );

    _sessions.addAll([
      sessionCheckInOpen,
      sessionCheckOutOpen,
      sessionUpcoming,
      sessionCompleted,
      sessionDraft,
      sessionCancelled,
    ]);

    // Data presensi dummy untuk peserta dan monitoring admin.
    _records.addAll([
      // Ahmad sudah check-in pada sesi 002 (sedang menunggu check-out)
      AttendanceRecordModel(
        id: 'session_002_user_001',
        sessionId: sessionCheckOutOpen.id,
        sessionTitle: sessionCheckOutOpen.title,
        participantUid: ahmad.uid,
        participantName: ahmad.displayName,
        checkInAt: sessionCheckOutOpen.checkInOpensAt.add(
          const Duration(minutes: 25),
        ),
        checkInStatus: AttendanceRecordModel.statusOnTime,
        checkInPhotoPath: 'attendance_photos/session_002/user_001/checkin',
        checkOutAt: null,
        checkOutStatus: AttendanceRecordModel.statusNotYet,
        checkOutPhotoPath: null,
        createdAt: sessionCheckOutOpen.checkInOpensAt.add(
          const Duration(minutes: 25),
        ),
        updatedAt: sessionCheckOutOpen.checkInOpensAt.add(
          const Duration(minutes: 25),
        ),
      ),
      // Siti pada sesi 002 sudah check-in tepat waktu dan belum checkout
      AttendanceRecordModel(
        id: 'session_002_user_002',
        sessionId: sessionCheckOutOpen.id,
        sessionTitle: sessionCheckOutOpen.title,
        participantUid: siti.uid,
        participantName: siti.displayName,
        checkInAt: sessionCheckOutOpen.checkInOnTimeUntil.add(
          const Duration(minutes: 10),
        ),
        checkInStatus: AttendanceRecordModel.statusLate,
        checkInPhotoPath: 'attendance_photos/session_002/user_002/checkin',
        checkOutAt: null,
        checkOutStatus: AttendanceRecordModel.statusNotYet,
        checkOutPhotoPath: null,
        createdAt: sessionCheckOutOpen.checkInOnTimeUntil.add(
          const Duration(minutes: 10),
        ),
        updatedAt: sessionCheckOutOpen.checkInOnTimeUntil.add(
          const Duration(minutes: 10),
        ),
      ),
      // Ahmad pada sesi 004: check-in terlambat, check-out tepat waktu
      AttendanceRecordModel(
        id: 'session_004_user_001',
        sessionId: sessionCompleted.id,
        sessionTitle: sessionCompleted.title,
        participantUid: ahmad.uid,
        participantName: ahmad.displayName,
        checkInAt: sessionCompleted.checkInOnTimeUntil.add(
          const Duration(minutes: 18),
        ),
        checkInStatus: AttendanceRecordModel.statusLate,
        checkInPhotoPath: 'attendance_photos/session_004/user_001/checkin',
        checkOutAt: sessionCompleted.checkOutOpensAt.add(
          const Duration(minutes: 15),
        ),
        checkOutStatus: AttendanceRecordModel.statusOnTime,
        checkOutPhotoPath: 'attendance_photos/session_004/user_001/checkout',
        createdAt: sessionCompleted.checkInOnTimeUntil.add(
          const Duration(minutes: 18),
        ),
        updatedAt: sessionCompleted.checkOutOpensAt.add(
          const Duration(minutes: 15),
        ),
      ),
      // Siti pada sesi 004: tepat waktu check-in & check-out
      AttendanceRecordModel(
        id: 'session_004_user_002',
        sessionId: sessionCompleted.id,
        sessionTitle: sessionCompleted.title,
        participantUid: siti.uid,
        participantName: siti.displayName,
        checkInAt: sessionCompleted.checkInOpensAt.add(
          const Duration(minutes: 20),
        ),
        checkInStatus: AttendanceRecordModel.statusOnTime,
        checkInPhotoPath: 'attendance_photos/session_004/user_002/checkin',
        checkOutAt: sessionCompleted.checkOutOpensAt.add(
          const Duration(minutes: 10),
        ),
        checkOutStatus: AttendanceRecordModel.statusOnTime,
        checkOutPhotoPath: 'attendance_photos/session_004/user_002/checkout',
        createdAt: sessionCompleted.checkInOpensAt.add(
          const Duration(minutes: 20),
        ),
        updatedAt: sessionCompleted.checkOutOpensAt.add(
          const Duration(minutes: 10),
        ),
      ),
      // Rizky pada sesi 004: check-in terlambat dan BELUM checkout hingga batas habis
      AttendanceRecordModel(
        id: 'session_004_user_003',
        sessionId: sessionCompleted.id,
        sessionTitle: sessionCompleted.title,
        participantUid: rizky.uid,
        participantName: rizky.displayName,
        checkInAt: sessionCompleted.checkInOnTimeUntil.add(
          const Duration(minutes: 32),
        ),
        checkInStatus: AttendanceRecordModel.statusLate,
        checkInPhotoPath: 'attendance_photos/session_004/user_003/checkin',
        checkOutAt: null,
        checkOutStatus: AttendanceRecordModel.statusNotYet,
        checkOutPhotoPath: null,
        createdAt: sessionCompleted.checkInOnTimeUntil.add(
          const Duration(minutes: 32),
        ),
        updatedAt: sessionCompleted.checkInOnTimeUntil.add(
          const Duration(minutes: 32),
        ),
      ),
      // Dewi pada sesi 004: check-in tepat waktu, check-out terlambat
      AttendanceRecordModel(
        id: 'session_004_user_004',
        sessionId: sessionCompleted.id,
        sessionTitle: sessionCompleted.title,
        participantUid: dewi.uid,
        participantName: dewi.displayName,
        checkInAt: sessionCompleted.checkInOpensAt.add(
          const Duration(minutes: 35),
        ),
        checkInStatus: AttendanceRecordModel.statusOnTime,
        checkInPhotoPath: 'attendance_photos/session_004/user_004/checkin',
        checkOutAt: sessionCompleted.checkOutDueAt.add(
          const Duration(minutes: 12),
        ),
        checkOutStatus: AttendanceRecordModel.statusLate,
        checkOutPhotoPath: 'attendance_photos/session_004/user_004/checkout',
        createdAt: sessionCompleted.checkInOpensAt.add(
          const Duration(minutes: 35),
        ),
        updatedAt: sessionCompleted.checkOutDueAt.add(
          const Duration(minutes: 12),
        ),
      ),
    ]);
  }

  /// Login menggunakan data dummy. Mengembalikan `null` jika email/password salah.
  UserModel? login(String email, String password) {
    final normalizedEmail = email.trim().toLowerCase();
    final savedPassword = _passwords[normalizedEmail];
    if (savedPassword == null || savedPassword != password) {
      return null;
    }
    final user = _users.firstWhere((u) => u.email == normalizedEmail);
    currentUser = user;
    return user;
  }

  /// Registrasi akun baru dengan role otomatis `participant`.
  /// Melempar [StateError] jika email sudah terdaftar.
  UserModel register({
    required String displayName,
    required String email,
    required String password,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    final exists = _users.any((u) => u.email == normalizedEmail);
    if (exists) {
      throw StateError('Email sudah terdaftar pada sistem.');
    }

    final now = DateTime.now();
    final newUser = UserModel(
      uid: 'user_${now.millisecondsSinceEpoch}',
      displayName: displayName.trim(),
      email: normalizedEmail,
      phone: null,
      role: UserModel.roleParticipant,
      createdAt: now,
      updatedAt: now,
    );
    _users.add(newUser);
    _passwords[normalizedEmail] = password;
    currentUser = newUser;
    return newUser;
  }

  /// Menghapus sesi aktif pengguna dummy.
  void logout() {
    currentUser = null;
  }

  /// Memperbarui nama lengkap dan nomor telepon pengguna aktif.
  UserModel updateProfile({
    required String displayName,
    String? phone,
  }) {
    final active = currentUser;
    if (active == null) {
      throw StateError('Pengguna belum login.');
    }
    final cleanedPhone = phone?.trim();
    final updated = active.copyWith(
      displayName: displayName.trim(),
      phone: cleanedPhone == null || cleanedPhone.isEmpty ? null : cleanedPhone,
      clearPhone: cleanedPhone == null || cleanedPhone.isEmpty,
      updatedAt: DateTime.now(),
    );
    final index = _users.indexWhere((u) => u.uid == updated.uid);
    if (index != -1) {
      _users[index] = updated;
    }
    currentUser = updated;
    return updated;
  }

  /// Mengambil daftar sesi untuk Admin (semua status, diurutkan terbaru).
  List<AttendanceSessionModel> getAllSessions() {
    final list = List<AttendanceSessionModel>.from(_sessions);
    list.sort((a, b) => b.startAt.compareTo(a.startAt));
    return list;
  }

  /// Mengambil daftar sesi untuk Participant (hanya yang tidak berstatus draft).
  /// Sesi `published` diurutkan paling atas (jadwal terdekat lebih dulu),
  /// diikuti sesi selesai/dibatalkan jika [includeFinished] bernilai `true`.
  List<AttendanceSessionModel> getPublishedSessions({
    bool includeFinished = false,
  }) {
    final list = _sessions.where((session) {
      if (session.status == AttendanceSessionModel.statusDraft) {
        return false;
      }
      if (!includeFinished &&
          session.status != AttendanceSessionModel.statusPublished) {
        return false;
      }
      return true;
    }).toList();
    list.sort((a, b) {
      final aPub = a.isPublished;
      final bPub = b.isPublished;
      if (aPub != bPub) {
        return aPub ? -1 : 1;
      }
      if (aPub && bPub) {
        return a.startAt.compareTo(b.startAt);
      }
      return b.startAt.compareTo(a.startAt);
    });
    return list;
  }

  /// Mencari sesi berdasarkan ID.
  AttendanceSessionModel? getSessionById(String sessionId) {
    for (final session in _sessions) {
      if (session.id == sessionId) return session;
    }
    return null;
  }

  /// Menambahkan sesi baru (khusus Admin).
  AttendanceSessionModel addSession(AttendanceSessionModel session) {
    _sessions.insert(0, session);
    return session;
  }

  /// Memperbarui data sesi yang sudah ada.
  AttendanceSessionModel updateSession(AttendanceSessionModel session) {
    final index = _sessions.indexWhere((s) => s.id == session.id);
    if (index != -1) {
      _sessions[index] = session;
    }
    return session;
  }

  /// Mengubah status sesi (`draft`, `published`, `cancelled`, `completed`).
  AttendanceSessionModel? updateSessionStatus(
    String sessionId,
    String newStatus,
  ) {
    final index = _sessions.indexWhere((s) => s.id == sessionId);
    if (index == -1) return null;
    final updated = _sessions[index].copyWith(
      status: newStatus,
      updatedAt: DateTime.now(),
    );
    _sessions[index] = updated;
    return updated;
  }

  /// Mengambil seluruh riwayat presensi milik pengguna tertentu.
  List<AttendanceRecordModel> getRecordsForUser(String uid) {
    final list = _records.where((r) => r.participantUid == uid).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  /// Mengambil seluruh daftar presensi peserta pada satu sesi tertentu (untuk Admin).
  List<AttendanceRecordModel> getRecordsForSession(String sessionId) {
    final list = _records.where((r) => r.sessionId == sessionId).toList();
    list.sort((a, b) {
      final timeA = a.checkInAt ?? a.createdAt;
      final timeB = b.checkInAt ?? b.createdAt;
      return timeA.compareTo(timeB);
    });
    return list;
  }

  /// Mengambil data presensi milik user pada sesi tertentu, atau `null` jika belum check-in.
  AttendanceRecordModel? getRecordForUserAndSession(
    String uid,
    String sessionId,
  ) {
    for (final record in _records) {
      if (record.participantUid == uid && record.sessionId == sessionId) {
        return record;
      }
    }
    return null;
  }

  /// Menyimpan data check-in dummy dan mencegah check-in ganda pada sesi yang sama.
  AttendanceRecordModel submitCheckIn({
    required AttendanceSessionModel session,
    required String photoLabel,
  }) {
    final user = currentUser;
    if (user == null) {
      throw StateError('Pengguna belum login.');
    }
    final existing = getRecordForUserAndSession(user.uid, session.id);
    if (existing != null) {
      throw StateError('Anda sudah melakukan check-in pada sesi ini.');
    }

    final now = DateTime.now();
    final record = AttendanceRecordModel(
      id: '${session.id}_${user.uid}',
      sessionId: session.id,
      sessionTitle: session.title,
      participantUid: user.uid,
      participantName: user.displayName,
      checkInAt: now,
      checkInStatus: session.predictCheckInStatus(now),
      checkInPhotoPath:
          'attendance_photos/${session.id}/${user.uid}/checkin#$photoLabel',
      checkOutAt: null,
      checkOutStatus: AttendanceRecordModel.statusNotYet,
      checkOutPhotoPath: null,
      createdAt: now,
      updatedAt: now,
    );

    _records.insert(0, record);
    return record;
  }

  /// Menyimpan data check-out dummy dengan validasi sudah check-in dan belum check-out ganda.
  AttendanceRecordModel submitCheckOut({
    required AttendanceSessionModel session,
    required String photoLabel,
  }) {
    final user = currentUser;
    if (user == null) {
      throw StateError('Pengguna belum login.');
    }
    final index = _records.indexWhere(
      (r) => r.participantUid == user.uid && r.sessionId == session.id,
    );
    if (index == -1) {
      throw StateError('Anda harus melakukan check-in sebelum check-out.');
    }
    final currentRecord = _records[index];
    if (currentRecord.hasCheckedOut) {
      throw StateError('Anda sudah melakukan check-out pada sesi ini.');
    }

    final now = DateTime.now();
    final checkOutStatus = session.isCheckOutLate(now)
        ? AttendanceRecordModel.statusLate
        : AttendanceRecordModel.statusOnTime;

    final updated = currentRecord.copyWith(
      checkOutAt: now,
      checkOutStatus: checkOutStatus,
      checkOutPhotoPath:
          'attendance_photos/${session.id}/${user.uid}/checkout#$photoLabel',
      updatedAt: now,
    );
    _records[index] = updated;
    return updated;
  }
}
