import 'attendance_session_model.dart';

/// Model data presensi peserta per sesi sesuai collection `attendance_records/{sessionId_uid}`.
class AttendanceRecordModel {
  const AttendanceRecordModel({
    required this.id,
    required this.sessionId,
    required this.sessionTitle,
    required this.participantUid,
    required this.participantName,
    this.checkInAt,
    required this.checkInStatus,
    this.checkInPhotoPath,
    this.checkOutAt,
    required this.checkOutStatus,
    this.checkOutPhotoPath,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Nilai status check-in dan check-out yang digunakan di PRD.
  static const String statusOnTime = 'on_time';
  static const String statusLate = 'late';
  static const String statusNotYet = 'not_yet';

  final String id;
  final String sessionId;
  final String sessionTitle;
  final String participantUid;
  final String participantName;
  final DateTime? checkInAt;
  final String checkInStatus;
  final String? checkInPhotoPath;
  final DateTime? checkOutAt;
  final String checkOutStatus;
  final String? checkOutPhotoPath;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Mengecek apakah peserta sudah melakukan check-in.
  bool get hasCheckedIn => checkInAt != null;

  /// Mengecek apakah peserta sudah menyelesaikan check-out.
  bool get hasCheckedOut => checkOutAt != null;

  /// Mengecek apakah peserta belum check-out padahal batas akhir check-out sesi sudah lewat.
  bool isMissingCheckout(AttendanceSessionModel? session, DateTime now) {
    if (!hasCheckedIn || hasCheckedOut || session == null) {
      return false;
    }
    return now.isAfter(session.checkOutClosesAt);
  }

  /// Membuat salinan data presensi dengan perubahan tertentu.
  AttendanceRecordModel copyWith({
    String? id,
    String? sessionId,
    String? sessionTitle,
    String? participantUid,
    String? participantName,
    DateTime? checkInAt,
    String? checkInStatus,
    String? checkInPhotoPath,
    DateTime? checkOutAt,
    String? checkOutStatus,
    String? checkOutPhotoPath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AttendanceRecordModel(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      sessionTitle: sessionTitle ?? this.sessionTitle,
      participantUid: participantUid ?? this.participantUid,
      participantName: participantName ?? this.participantName,
      checkInAt: checkInAt ?? this.checkInAt,
      checkInStatus: checkInStatus ?? this.checkInStatus,
      checkInPhotoPath: checkInPhotoPath ?? this.checkInPhotoPath,
      checkOutAt: checkOutAt ?? this.checkOutAt,
      checkOutStatus: checkOutStatus ?? this.checkOutStatus,
      checkOutPhotoPath: checkOutPhotoPath ?? this.checkOutPhotoPath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
