/// Kumpulan helper pemformatan dan validasi input untuk aplikasi Target Tabungan.
class AppFormatters {
  AppFormatters._();

  static const List<String> _namaBulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  /// Memformat bilangan bulat ke format Rupiah Indonesia, misal `Rp 1.500.000`.
  static String formatRupiah(int nominal) {
    final isNegatif = nominal < 0;
    final angka = nominal.abs().toString();
    final buffer = StringBuffer();

    for (var i = 0; i < angka.length; i++) {
      final sisa = angka.length - i;
      buffer.write(angka[i]);
      if (sisa > 1 && sisa % 3 == 1) {
        buffer.write('.');
      }
    }

    return '${isNegatif ? '-Rp ' : 'Rp '}${buffer.toString()}';
  }

  /// Memformat persentase dengan tampilan ringkas (tanpa `.0` jika bulat).
  static String formatPersentase(double persentase) {
    if (persentase == persentase.roundToDouble()) {
      return '${persentase.toInt()}%';
    }
    return '${persentase.toStringAsFixed(1)}%';
  }

  /// Memformat tanggal menjadi format `28 Nov 2026`.
  static String formatTanggal(DateTime tanggal) {
    final bulan = _namaBulan[tanggal.month - 1];
    return '${tanggal.day} $bulan ${tanggal.year}';
  }

  /// Mengonversi teks nominal (dengan atau tanpa pemisah titik) ke [int].
  /// Mengembalikan `null` jika input bukan bilangan bulat murni yang valid.
  static int? parseNominal(String? input) {
    if (input == null) return null;
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;

    // Izinkan angka polos atau pemisah ribuan titik seperti 1.000.000
    final normalized = trimmed.replaceAll('.', '');
    if (!RegExp(r'^\d+$').hasMatch(normalized)) {
      return null;
    }
    return int.tryParse(normalized);
  }

  /// Validator untuk field teks yang wajib diisi.
  static String? validasiWajib(String? value, String namaField) {
    if (value == null || value.trim().isEmpty) {
      return '$namaField wajib diisi';
    }
    return null;
  }

  /// Validator untuk field angka nominal yang harus valid dan lebih dari 0.
  static String? validasiNominal(String? value, String namaField) {
    if (value == null || value.trim().isEmpty) {
      return '$namaField wajib diisi';
    }
    final parsed = parseNominal(value);
    if (parsed == null) {
      return '$namaField harus berupa angka yang valid';
    }
    if (parsed <= 0) {
      return '$namaField harus lebih besar dari 0';
    }
    return null;
  }

  /// Menghasilkan ID unik berbasis waktu untuk entitas baru.
  static String buatIdUnik() {
    return DateTime.now().microsecondsSinceEpoch.toString();
  }
}
