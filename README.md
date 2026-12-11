# Smart Attendance

Aplikasi presensi digital berbasis **Flutter** dan **Dart** dengan alur check-in, check-out, pengelolaan sesi oleh admin, serta pemantauan riwayat kehadiran.

- **Live Web Demo:** https://muhammad-arqan-anabiel.github.io/smart-attendance-flutter/
- **Created by:** Muhammad Arqan Anabiel El Shirazy
- **Tech Stack:** Flutter, Dart, Firebase (Auth, Cloud Firestore, Realtime Database)
- **Pengembangan:** Hasil vibe coding menggunakan **Gemini 4 Neon** (Effort: **Extra High**)

![Smart Attendance Flyer](smart_attendance_flyer.png)

## Fitur Utama

- **Dual Role (Admin & Participant):** Dashboard dan navigasi terpisah sesuai hak akses.
- **Manajemen Sesi Presensi:** Admin dapat membuat, mengubah, memublikasikan, menyelesaikan, atau membatalkan sesi lengkap dengan jadwal check-in dan check-out.
- **Check-in & Check-out Terjadwal:** Validasi status tepat waktu (`on_time`), terlambat (`late`), hingga peserta yang belum checkout, dilengkapi alur ambil foto dan preview.
- **Riwayat & Monitoring:** Participant melihat riwayat presensi pribadi, sementara Admin memantau kehadiran seluruh peserta per sesi lengkap dengan filter status.
- **Profil Pengguna:** Edit nama lengkap dan nomor telepon, dengan email serta role terkunci dari perubahan manual.

## Cara Menjalankan Project

1. Clone repository ini lalu install dependencies:
   ```bash
   flutter pub get
   ```
2. Demi keamanan, file konfigurasi Firebase lokal (`lib/firebase_options.dart` dan `android/app/google-services.json`) tidak diikutsertakan ke repository publik. Salin `lib/firebase_options.example.dart` menjadi `lib/firebase_options.dart` untuk mencoba mode UI dummy, atau jalankan:
   ```bash
   flutterfire configure
   ```
3. Jalankan aplikasi:
   ```bash
   flutter run
   ```

## Akun Demo (Mode UI Dummy)

- **Participant:** `ahmad@smartattendance.id` / `123456`
- **Admin:** `admin@smartattendance.id` / `123456`
