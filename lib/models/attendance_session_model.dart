/// Model sesi atau event presensi sesuai collection `attendance_sessions/{sessionId}`.
class AttendanceSessionModel {
  const AttendanceSessionModel({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.startAt,
    required this.endAt,
    required this.checkInOpensAt,
    required this.checkInOnTimeUntil,
    required this.checkInClosesAt,
    required this.checkOutOpensAt,
    required this.checkOutDueAt,
    required this.checkOutClosesAt,
    required this.status,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Daftar status sesi sesuai PRD 6.2.
  static const String statusDraft = 'draft';
  static const String statusPublished = 'published';
  static const String statusCancelled = 'cancelled';
  static const String statusCompleted = 'completed';

  final String id;
  final String title;
  final String description;
  final String location;
  final DateTime startAt;
  final DateTime endAt;
  final DateTime checkInOpensAt;
  final DateTime checkInOnTimeUntil;
  final DateTime checkInClosesAt;
  final DateTime checkOutOpensAt;
  final DateTime checkOutDueAt;
  final DateTime checkOutClosesAt;
  final String status;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Mengecek apakah sesi aktif dan dapat diikuti peserta.
  bool get isPublished => status == statusPublished;

  /// Mengecek apakah waktu sekarang masih sebelum jam buka check-in.
  bool isBeforeCheckIn(DateTime now) => now.isBefore(checkInOpensAt);

  /// Mengecek apakah peserta boleh melakukan check-in pada waktu [now].
  bool isCheckInOpen(DateTime now) {
    if (!isPublished) return false;
    return !now.isBefore(checkInOpensAt) && !now.isAfter(checkInClosesAt);
  }

  /// Mengecek apakah batas akhir check-in sudah lewat.
  bool isAfterCheckInClosed(DateTime now) => now.isAfter(checkInClosesAt);

  /// Memprediksi status check-in ('on_time' atau 'late') berdasarkan waktu [now].
  String predictCheckInStatus(DateTime now) {
    return now.isAfter(checkInOnTimeUntil) ? 'late' : 'on_time';
  }

  /// Mengecek apakah waktu sekarang masih sebelum jam buka check-out.
  bool isBeforeCheckOut(DateTime now) => now.isBefore(checkOutOpensAt);

  /// Mengecek apakah peserta boleh melakukan check-out pada waktu [now].
  bool isCheckOutOpen(DateTime now) {
    if (!isPublished) return false;
    return !now.isBefore(checkOutOpensAt) && !now.isAfter(checkOutClosesAt);
  }

  /// Mengecek apakah check-out sudah lewat target batas check-out namun masih dalam rentang tutup.
  bool isCheckOutLate(DateTime now) {
    return now.isAfter(checkOutDueAt) && !now.isAfter(checkOutClosesAt);
  }

  /// Mengecek apakah batas akhir check-out sudah lewat.
  bool isCheckOutExpired(DateTime now) => now.isAfter(checkOutClosesAt);

  /// Menghitung label kondisi waktu sesi secara dinamis tanpa mengubah field status di database.
  String timeWindowLabel(DateTime now) {
    switch (status) {
      case statusDraft:
        return 'Draft';
      case statusCancelled:
        return 'Dibatalkan';
      case statusCompleted:
        return 'Selesai';
    }

    if (now.isBefore(checkInOpensAt)) {
      return 'Akan Datang';
    }
    if (!now.isAfter(checkInClosesAt)) {
      return 'Check-in Dibuka';
    }
    if (now.isBefore(checkOutOpensAt)) {
      return 'Berlangsung';
    }
    if (!now.isAfter(checkOutClosesAt)) {
      return 'Check-out Dibuka';
    }
    return 'Presensi Ditutup';
  }

  /// Membuat salinan sesi dengan perubahan tertentu.
  AttendanceSessionModel copyWith({
    String? id,
    String? title,
    String? description,
    String? location,
    DateTime? startAt,
    DateTime? endAt,
    DateTime? checkInOpensAt,
    DateTime? checkInOnTimeUntil,
    DateTime? checkInClosesAt,
    DateTime? checkOutOpensAt,
    DateTime? checkOutDueAt,
    DateTime? checkOutClosesAt,
    String? status,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AttendanceSessionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      location: location ?? this.location,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      checkInOpensAt: checkInOpensAt ?? this.checkInOpensAt,
      checkInOnTimeUntil: checkInOnTimeUntil ?? this.checkInOnTimeUntil,
      checkInClosesAt: checkInClosesAt ?? this.checkInClosesAt,
      checkOutOpensAt: checkOutOpensAt ?? this.checkOutOpensAt,
      checkOutDueAt: checkOutDueAt ?? this.checkOutDueAt,
      checkOutClosesAt: checkOutClosesAt ?? this.checkOutClosesAt,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
