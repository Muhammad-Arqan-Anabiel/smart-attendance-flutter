/// Model data pengguna sesuai struktur collection `users/{uid}` di PRD.
class UserModel {
  const UserModel({
    required this.uid,
    required this.displayName,
    required this.email,
    this.phone,
    required this.role,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Role standar untuk peserta dan admin.
  static const String roleParticipant = 'participant';
  static const String roleAdmin = 'admin';

  final String uid;
  final String displayName;
  final String email;
  final String? phone;
  final String role;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Mengembalikan `true` jika pengguna memiliki hak akses admin.
  bool get isAdmin => role == roleAdmin;

  /// Mengembalikan nama label role yang mudah dibaca di tampilan.
  String get roleLabel => isAdmin ? 'Admin' : 'Participant';

  /// Membuat salinan objek dengan beberapa field yang diperbarui.
  UserModel copyWith({
    String? uid,
    String? displayName,
    String? email,
    String? phone,
    bool clearPhone = false,
    String? role,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      phone: clearPhone ? null : (phone ?? this.phone),
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
