import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Menampilkan dialog konfirmasi sebelum menghapus data.
/// Mengembalikan `true` jika pengguna menekan tombol Hapus.
Future<bool> tampilkanDialogKonfirmasiHapus({
  required BuildContext context,
  required String judul,
  required String pesan,
}) async {
  final hasil = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(
          judul,
          style: Theme.of(dialogContext).textTheme.titleLarge?.copyWith(
                color: AppColors.darkGreen,
                fontWeight: FontWeight.w700,
              ),
        ),
        content: Text(
          pesan,
          style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                color: AppColors.textMuted,
              ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: AppColors.card,
              minimumSize: const Size(0, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      );
    },
  );
  return hasil ?? false;
}
