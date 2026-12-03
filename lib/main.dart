import 'package:flutter/material.dart';
import 'screens/halaman_daftar_target.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TargetTabunganApp());
}

/// Widget akar aplikasi Target Tabungan.
class TargetTabunganApp extends StatelessWidget {
  final StorageService? storageService;

  const TargetTabunganApp({
    super.key,
    this.storageService,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Target Tabungan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      home: HalamanDaftarTarget(
        storageService: storageService ?? const StorageService(),
      ),
    );
  }
}
