import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/target_tabungan.dart';

/// Layanan penyimpanan lokal menggunakan [SharedPreferences] dalam format JSON.
class StorageService {
  static const String _storageKey = 'daftar_target_tabungan';

  final SharedPreferences? _injectedPrefs;

  const StorageService({SharedPreferences? prefs}) : _injectedPrefs = prefs;

  Future<SharedPreferences> _getPrefs() async {
    return _injectedPrefs ?? await SharedPreferences.getInstance();
  }

  /// Memuat seluruh daftar [TargetTabungan] dari penyimpanan lokal.
  Future<List<TargetTabungan>> muatSemuaTarget() async {
    final prefs = await _getPrefs();
    final rawJson = prefs.getString(_storageKey);
    if (rawJson == null || rawJson.trim().isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map(
            (item) => TargetTabungan.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Menyimpan seluruh daftar [TargetTabungan] sebagai JSON ke [SharedPreferences].
  Future<bool> simpanSemuaTarget(List<TargetTabungan> daftarTarget) async {
    final prefs = await _getPrefs();
    final payload = jsonEncode(daftarTarget.map((t) => t.toJson()).toList());
    return prefs.setString(_storageKey, payload);
  }
}
