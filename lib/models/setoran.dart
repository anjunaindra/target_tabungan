/// Model data untuk satu transaksi setoran tabungan.
class Setoran {
  final String id;
  final int jumlah;
  final DateTime tanggal;

  const Setoran({
    required this.id,
    required this.jumlah,
    required this.tanggal,
  });

  /// Membuat salinan [Setoran] dengan beberapa properti yang diubah.
  Setoran copyWith({String? id, int? jumlah, DateTime? tanggal}) {
    return Setoran(
      id: id ?? this.id,
      jumlah: jumlah ?? this.jumlah,
      tanggal: tanggal ?? this.tanggal,
    );
  }

  /// Mengonversi objek [Setoran] menjadi Map JSON.
  Map<String, dynamic> toJson() {
    return {'id': id, 'jumlah': jumlah, 'tanggal': tanggal.toIso8601String()};
  }

  /// Membuat objek [Setoran] dari Map JSON.
  factory Setoran.fromJson(Map<String, dynamic> json) {
    final rawJumlah = json['jumlah'];
    final parsedJumlah = rawJumlah is num
        ? rawJumlah.toInt()
        : int.tryParse(rawJumlah?.toString() ?? '') ?? 0;

    return Setoran(
      id: json['id']?.toString() ?? '',
      jumlah: parsedJumlah,
      tanggal: DateTime.tryParse(json['tanggal']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
