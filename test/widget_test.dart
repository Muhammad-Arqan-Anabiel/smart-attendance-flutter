import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:attendance_app/main.dart';
import 'package:attendance_app/utils/dummy_data.dart';

void main() {
  setUp(() {
    DummyDataStore.instance.reset();
  });

  void useMobileViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  testWidgets('Splash screen otomatis menuju halaman Login', (
    WidgetTester tester,
  ) async {
    useMobileViewport(tester);
    await tester.pumpWidget(const MyApp());
    expect(find.text('Smart Attendance'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Demo Participant'), findsOneWidget);
    expect(find.text('Demo Admin'), findsOneWidget);
  });

  testWidgets(
    'Alur lengkap Participant: login, cek sesi, check-in dummy, riwayat, edit profil, dan logout',
    (WidgetTester tester) async {
      useMobileViewport(tester);
      await tester.pumpWidget(const MyApp(skipSplash: true));

      await tester.ensureVisible(find.text('Demo Participant'));
      await tester.tap(find.text('Demo Participant'));
      await tester.pumpAndSettle();

      expect(find.text('Dashboard Participant'), findsOneWidget);
      expect(find.text('Beranda'), findsOneWidget);
      expect(find.text('Sesi'), findsOneWidget);
      expect(find.text('Riwayat'), findsOneWidget);
      expect(find.text('Profil'), findsOneWidget);

      // Buka tab Sesi dan pastikan sesi draft tersembunyi.
      await tester.tap(find.text('Sesi'));
      await tester.pumpAndSettle();
      expect(find.text('Workshop Flutter UI & Widget'), findsOneWidget);
      expect(find.text('Evaluasi Akhir Bootcamp'), findsNothing);

      // Buka Detail Sesi lalu jalankan Check-in dummy + Preview Foto.
      await tester.tap(find.text('Workshop Flutter UI & Widget'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Check-in'),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(find.text('Check-in'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Check-in'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Ambil Foto (Simulasi Kamera)'));
      await tester.tap(find.text('Ambil Foto (Simulasi Kamera)'));
      await tester.pumpAndSettle();
      expect(find.text('Preview Foto Check-in'), findsWidgets);

      await tester.ensureVisible(find.text('Konfirmasi & Kirim'));
      await tester.tap(find.text('Konfirmasi & Kirim'));
      await tester.pumpAndSettle();
      expect(find.text('Sudah Check-in'), findsOneWidget);
      expect(find.text('Check-in Tepat Waktu'), findsOneWidget);

      // Kembali ke tab Riwayat dan buka detail presensi.
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Riwayat'));
      await tester.pumpAndSettle();
      expect(find.text('Workshop Flutter UI & Widget'), findsOneWidget);

      await tester.tap(find.text('Workshop Flutter UI & Widget'));
      await tester.pumpAndSettle();
      expect(find.text('Detail Riwayat Presensi'), findsOneWidget);

      // Kembali ke tab Profil, perbarui nama, dan uji Logout.
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, 'Ahmad Baru');
      await tester.ensureVisible(find.text('Simpan Perubahan'));
      await tester.tap(find.text('Simpan Perubahan'));
      await tester.pumpAndSettle();
      expect(find.text('Ahmad Baru'), findsWidgets);

      // Tunggu SnackBar menghilang sebelum menekan tombol Logout di bagian bawah.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Logout'));
      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Logout'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Masuk'), findsOneWidget);
    },
  );

  testWidgets(
    'Alur Admin: kelola sesi termasuk draft, form tambah sesi, dan monitoring belum checkout',
    (WidgetTester tester) async {
      useMobileViewport(tester);
      await tester.pumpWidget(const MyApp(skipSplash: true));

      await tester.ensureVisible(find.text('Demo Admin'));
      await tester.tap(find.text('Demo Admin'));
      await tester.pumpAndSettle();

      expect(find.text('Dashboard Admin'), findsOneWidget);
      await tester.tap(find.text('Kelola Sesi'));
      await tester.pumpAndSettle();

      expect(find.text('Evaluasi Akhir Bootcamp'), findsOneWidget);

      // Buka Form Tambah Sesi lalu kembali.
      await tester.tap(find.text('Tambah Sesi'));
      await tester.pumpAndSettle();
      expect(find.text('Tambah Sesi Presensi'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Buka sesi selesai untuk memonitor peserta & filter Belum Checkout.
      await tester.scrollUntilVisible(
        find.text('Pelatihan Dasar Dart'),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(find.text('Pelatihan Dasar Dart'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pelatihan Dasar Dart'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Monitoring Peserta (4)'),
        250,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(find.text('Monitoring Peserta (4)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Monitoring Peserta (4)'));
      await tester.pumpAndSettle();

      expect(find.text('Rizky Hidayat'), findsOneWidget);
      final missingChip = find.widgetWithText(ChoiceChip, 'Belum Checkout');
      await tester.ensureVisible(missingChip);
      await tester.pumpAndSettle();
      await tester.tap(missingChip);
      await tester.pumpAndSettle();

      expect(find.text('Rizky Hidayat'), findsOneWidget);
      expect(find.text('Siti Rahma'), findsNothing);
    },
  );
}
