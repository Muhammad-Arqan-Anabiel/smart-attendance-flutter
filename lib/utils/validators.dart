/// Kumpulan fungsi validasi input form agar pesan kesalahan jelas bagi pengguna.
class Validators {
  /// Memastikan input teks wajib diisi.
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName wajib diisi';
    }
    return null;
  }

  /// Memvalidasi format email dasar.
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email wajib diisi';
    }
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Format email tidak valid';
    }
    return null;
  }

  /// Memvalidasi password minimal 6 karakter sesuai standar Firebase Auth.
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password wajib diisi';
    }
    if (value.length < 6) {
      return 'Password minimal 6 karakter';
    }
    return null;
  }

  /// Memvalidasi konfirmasi password agar sama dengan password utama.
  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi password wajib diisi';
    }
    if (value != password) {
      return 'Konfirmasi password tidak cocok';
    }
    return null;
  }

  /// Memvalidasi nomor telepon opsional (boleh kosong; jika diisi harus 9–15 digit angka).
  static String? validatePhoneOptional(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return null;
    }
    final normalized = trimmed.replaceAll(RegExp(r'[\s\-\+]'), '');
    if (!RegExp(r'^[0-9]{9,15}$').hasMatch(normalized)) {
      return 'Nomor telepon harus berisi 9–15 digit angka';
    }
    return null;
  }

  /// Memvalidasi urutan jadwal sesi agar logis dan tidak tumpang tindih terbalik.
  /// Mengembalikan `null` jika jadwal valid, atau pesan error jika tidak valid.
  static String? validateSessionSchedule({
    required DateTime startAt,
    required DateTime endAt,
    required DateTime checkInOpensAt,
    required DateTime checkInOnTimeUntil,
    required DateTime checkInClosesAt,
    required DateTime checkOutOpensAt,
    required DateTime checkOutDueAt,
    required DateTime checkOutClosesAt,
  }) {
    if (!endAt.isAfter(startAt)) {
      return 'Waktu selesai kegiatan harus setelah waktu mulai.';
    }
    if (checkInOnTimeUntil.isBefore(checkInOpensAt)) {
      return 'Batas tepat waktu check-in tidak boleh sebelum check-in dibuka.';
    }
    if (checkInClosesAt.isBefore(checkInOnTimeUntil)) {
      return 'Waktu check-in ditutup harus setelah atau sama dengan batas tepat waktu.';
    }
    if (checkOutDueAt.isBefore(checkOutOpensAt)) {
      return 'Batas check-out tidak boleh sebelum check-out dibuka.';
    }
    if (checkOutClosesAt.isBefore(checkOutDueAt)) {
      return 'Waktu check-out ditutup harus setelah atau sama dengan batas check-out.';
    }
    if (!checkOutClosesAt.isAfter(checkInOpensAt)) {
      return 'Waktu check-out ditutup harus lebih akhir daripada check-in dibuka.';
    }
    return null;
  }
}
