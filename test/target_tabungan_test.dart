import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:target_tabungan/main.dart';
import 'package:target_tabungan/models/setoran.dart';
import 'package:target_tabungan/models/target_tabungan.dart';
import 'package:target_tabungan/utils/formatters.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });
  group('Model & Formatter Unit Tests', () {
    test('Setoran toJson dan fromJson menjaga nilai dengan benar', () {
      final tanggal = DateTime(2026, 11, 28);
      final setoran = Setoran(id: 's1', jumlah: 250000, tanggal: tanggal);

      final json = setoran.toJson();
      final restored = Setoran.fromJson(json);

      expect(restored.id, 's1');
      expect(restored.jumlah, 250000);
      expect(restored.tanggal, tanggal);
    });

    test(
      'TargetTabungan menghitung total, persentase, progress, dan status tercapai',
      () {
        final target = TargetTabungan(
          id: 't1',
          namaTarget: 'Beli Laptop',
          nominalTarget: 1000000,
          daftarSetoran: [
            Setoran(id: 's1', jumlah: 600000, tanggal: DateTime(2026, 11, 20)),
            Setoran(id: 's2', jumlah: 600000, tanggal: DateTime(2026, 11, 25)),
          ],
        );

        final restored = TargetTabungan.fromJson(target.toJson());
        expect(restored.totalTerkumpul, 1200000);
        expect(restored.sisaTarget, 0);
        expect(restored.persentase, 120.0);
        expect(restored.progressValue, 1.0);
        expect(restored.sudahTercapai, isTrue);
      },
    );

    test('AppFormatters memformat dan memvalidasi input dengan benar', () {
      expect(AppFormatters.formatRupiah(1500000), 'Rp 1.500.000');
      expect(AppFormatters.formatPersentase(50.0), '50%');
      expect(AppFormatters.formatPersentase(33.33), '33.3%');
      expect(
        AppFormatters.formatTanggal(DateTime(2026, 11, 28)),
        '28 Nov 2026',
      );

      expect(AppFormatters.validasiWajib('', 'Nama target'), isNotNull);
      expect(AppFormatters.validasiWajib('Laptop', 'Nama target'), isNull);

      expect(AppFormatters.validasiNominal('', 'Nominal'), isNotNull);
      expect(AppFormatters.validasiNominal('abc', 'Nominal'), isNotNull);
      expect(AppFormatters.validasiNominal('0', 'Nominal'), isNotNull);
      expect(AppFormatters.validasiNominal('-500', 'Nominal'), isNotNull);
      expect(AppFormatters.validasiNominal('500000', 'Nominal'), isNull);
    });
  });

  group('Widget & End-to-End Flow Tests (5 Halaman)', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets(
      'Alur lengkap: empty state, tambah target, detail & setoran Tercapai, Statistik, Riwayat Setoran, persistensi, dan hapus',
      (tester) async {
        await tester.pumpWidget(const TargetTabunganApp());
        await tester.pumpAndSettle();

        expect(find.text('Target Tabungan'), findsOneWidget);
        expect(find.text('Belum ada data'), findsOneWidget);

        // Buka halaman form tambah target
        await tester.tap(find.text('Target Baru'));
        await tester.pumpAndSettle();

        // Uji validator jika field kosong
        await tester.tap(find.text('Simpan Target'));
        await tester.pumpAndSettle();
        expect(find.text('Nama target wajib diisi'), findsOneWidget);
        expect(find.text('Nominal target wajib diisi'), findsOneWidget);

        // Isi target valid
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Nama Target'),
          'Dana Darurat',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Nominal Target (Rp)'),
          '1000000',
        );
        await tester.tap(find.text('Simpan Target'));
        await tester.pumpAndSettle();

        expect(find.text('Dana Darurat'), findsOneWidget);
        expect(find.byType(LinearProgressIndicator), findsNWidgets(2));
        expect(find.text('0%'), findsNWidgets(2));

        // Buka halaman detail target
        await tester.tap(find.text('Dana Darurat'));
        await tester.pumpAndSettle();

        expect(find.text('Detail Target'), findsOneWidget);
        expect(find.text('Belum ada data setoran'), findsOneWidget);

        // Tambah setoran dari halaman detail hingga tercapai
        await tester.tap(find.text('Tambah Setoran'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Jumlah Setoran (Rp)'),
          '1000000',
        );
        await tester.tap(find.text('Simpan'));
        await tester.pumpAndSettle();

        expect(find.text('Tercapai'), findsOneWidget);
        expect(find.text('100%'), findsOneWidget);

        // Kembali ke halaman daftar
        await tester.pageBack();
        await tester.pumpAndSettle();

        // Buka tab Statistik lewat navigasi bawah
        await tester.tap(find.text('Statistik'));
        await tester.pumpAndSettle();
        expect(find.text('Statistik Tabungan'), findsOneWidget);
        expect(find.text('Progres Keseluruhan'), findsOneWidget);
        expect(find.text('Progres per Target'), findsOneWidget);

        // Pastikan Progres Keseluruhan tersembunyi di filter Aktif & Tercapai
        await tester.tap(find.text('Aktif').first);
        await tester.pumpAndSettle();
        expect(find.text('Progres Keseluruhan'), findsNothing);

        await tester.tap(find.text('Tercapai').first);
        await tester.pumpAndSettle();
        expect(find.text('Progres Keseluruhan'), findsNothing);
        expect(find.text('Dana Darurat'), findsOneWidget);

        // Buka tab Riwayat lewat navigasi bawah
        await tester.tap(find.text('Riwayat'));
        await tester.pumpAndSettle();
        expect(find.text('Riwayat Setoran'), findsOneWidget);
        expect(find.text('1 transaksi'), findsOneWidget);
        expect(find.text('Rp 1.000.000'), findsWidgets);

        // Kembali ke tab Target lewat navigasi bawah
        await tester.tap(find.text('Target'));
        await tester.pumpAndSettle();
        expect(find.text('Target Tabungan'), findsOneWidget);

        // Simulasikan tutup aplikasi lalu buka kembali
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(const TargetTabunganApp());
        await tester.pumpAndSettle();

        expect(find.text('Dana Darurat'), findsOneWidget);
        expect(find.text('Tercapai'), findsOneWidget);

        // Buka detail lagi lalu hapus dengan konfirmasi
        await tester.tap(find.text('Dana Darurat'));
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Hapus Target'));
        await tester.pumpAndSettle();
        expect(find.text('Hapus Target'), findsOneWidget);

        await tester.tap(find.text('Hapus'));
        await tester.pumpAndSettle();

        expect(find.text('Belum ada data'), findsOneWidget);
      },
    );
  });
}
