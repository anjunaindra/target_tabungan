import 'setoran.dart';

/// Model data untuk satu target tabungan beserta daftar setorannya.
class TargetTabungan {
  final String id;
  final String namaTarget;
  final int nominalTarget;
  final List<Setoran> daftarSetoran;

  const TargetTabungan({
    required this.id,
    required this.namaTarget,
    required this.nominalTarget,
    this.daftarSetoran = const [],
  });

  /// Total nominal yang sudah terkumpul dari seluruh setoran.
  int get totalTerkumpul {
    return daftarSetoran.fold<int>(0, (total, item) => total + item.jumlah);
  }

  /// Sisa nominal yang masih dibutuhkan untuk mencapai target (minimal 0).
  int get sisaTarget {
    final sisa = nominalTarget - totalTerkumpul;
    return sisa > 0 ? sisa : 0;
  }

  /// Rasio progres (0.0 sampai 1.0) untuk [LinearProgressIndicator].
  double get progressValue {
    if (nominalTarget <= 0) return 0.0;
    return (totalTerkumpul / nominalTarget).clamp(0.0, 1.0);
  }

  /// Persentase progres terkumpul dibanding target (0.0 ke atas).
  double get persentase {
    if (nominalTarget <= 0) return 0.0;
    return (totalTerkumpul / nominalTarget) * 100;
  }

  /// Bernilai true apabila total setoran sudah mencapai atau melebihi target.
  bool get sudahTercapai =>
      nominalTarget > 0 && totalTerkumpul >= nominalTarget;

  /// Membuat salinan [TargetTabungan] dengan properti yang diperbarui.
  TargetTabungan copyWith({
    String? id,
    String? namaTarget,
    int? nominalTarget,
    List<Setoran>? daftarSetoran,
  }) {
    return TargetTabungan(
      id: id ?? this.id,
      namaTarget: namaTarget ?? this.namaTarget,
      nominalTarget: nominalTarget ?? this.nominalTarget,
      daftarSetoran: daftarSetoran ?? this.daftarSetoran,
    );
  }

  /// Mengonversi objek [TargetTabungan] beserta daftar setorannya ke Map JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'namaTarget': namaTarget,
      'nominalTarget': nominalTarget,
      'daftarSetoran': daftarSetoran.map((s) => s.toJson()).toList(),
    };
  }

  /// Membuat objek [TargetTabungan] dari Map JSON.
  factory TargetTabungan.fromJson(Map<String, dynamic> json) {
    final rawTarget = json['nominalTarget'];
    final parsedTarget = rawTarget is num
        ? rawTarget.toInt()
        : int.tryParse(rawTarget?.toString() ?? '') ?? 0;

    final rawList = json['daftarSetoran'];
    final parsedSetoran = rawList is List
        ? rawList
            .whereType<Map>()
            .map((e) => Setoran.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : <Setoran>[];

    return TargetTabungan(
      id: json['id']?.toString() ?? '',
      namaTarget: json['namaTarget']?.toString() ?? '',
      nominalTarget: parsedTarget,
      daftarSetoran: parsedSetoran,
    );
  }
}
