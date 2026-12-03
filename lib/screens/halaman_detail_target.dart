import 'package:flutter/material.dart';
import '../models/setoran.dart';
import '../models/target_tabungan.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/dialog_konfirmasi_hapus.dart';
import '../widgets/target_progress_section.dart';
import 'halaman_form_target.dart';

/// Halaman detail target tabungan beserta daftar setoran dan form tambah setoran.
class HalamanDetailTarget extends StatefulWidget {
  final TargetTabungan target;
  final StorageService storageService;

  const HalamanDetailTarget({
    super.key,
    required this.target,
    required this.storageService,
  });

  @override
  State<HalamanDetailTarget> createState() => _HalamanDetailTargetState();
}

class _HalamanDetailTargetState extends State<HalamanDetailTarget> {
  late TargetTabungan _target;

  @override
  void initState() {
    super.initState();
    _target = widget.target;
  }

  Future<void> _simpanTargetKeStorage(TargetTabungan targetBaru) async {
    final semuaTarget = await widget.storageService.muatSemuaTarget();
    final index = semuaTarget.indexWhere((item) => item.id == targetBaru.id);

    if (index != -1) {
      semuaTarget[index] = targetBaru;
    } else {
      semuaTarget.add(targetBaru);
    }

    await widget.storageService.simpanSemuaTarget(semuaTarget);
    if (!mounted) return;
    setState(() {
      _target = targetBaru;
    });
  }

  Future<void> _editTarget() async {
    final hasil = await Navigator.push<TargetTabungan>(
      context,
      MaterialPageRoute(
        builder: (_) => HalamanFormTarget(target: _target),
      ),
    );

    if (hasil != null) {
      await _simpanTargetKeStorage(hasil);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Target tabungan berhasil diperbarui')),
      );
    }
  }

  Future<void> _hapusTarget() async {
    final dikonfirmasi = await tampilkanDialogKonfirmasiHapus(
      context: context,
      judul: 'Hapus Target',
      pesan:
          'Apakah Anda yakin ingin menghapus target "${_target.namaTarget}" beserta seluruh setorannya?',
    );

    if (!dikonfirmasi) return;

    final semuaTarget = await widget.storageService.muatSemuaTarget();
    semuaTarget.removeWhere((item) => item.id == _target.id);
    await widget.storageService.simpanSemuaTarget(semuaTarget);

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  Future<void> _tampilkanFormSetoran({Setoran? setoranLama}) async {
    final setoranHasil = await showDialog<Setoran>(
      context: context,
      builder: (_) => _DialogFormSetoran(setoranLama: setoranLama),
    );

    if (setoranHasil == null) return;

    final daftarBaru = List<Setoran>.from(_target.daftarSetoran);
    if (setoranLama == null) {
      daftarBaru.add(setoranHasil);
    } else {
      final index = daftarBaru.indexWhere((s) => s.id == setoranLama.id);
      if (index != -1) {
        daftarBaru[index] = setoranHasil;
      }
    }
    daftarBaru.sort((a, b) => b.tanggal.compareTo(a.tanggal));

    await _simpanTargetKeStorage(_target.copyWith(daftarSetoran: daftarBaru));

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          setoranLama == null
              ? 'Setoran berhasil ditambahkan'
              : 'Setoran berhasil diperbarui',
        ),
      ),
    );
  }

  Future<void> _hapusSetoran(Setoran setoran) async {
    final dikonfirmasi = await tampilkanDialogKonfirmasiHapus(
      context: context,
      judul: 'Hapus Setoran',
      pesan:
          'Hapus setoran sebesar ${AppFormatters.formatRupiah(setoran.jumlah)} pada ${AppFormatters.formatTanggal(setoran.tanggal)}?',
    );

    if (!dikonfirmasi) return;

    final daftarBaru =
        _target.daftarSetoran.where((s) => s.id != setoran.id).toList();
    await _simpanTargetKeStorage(_target.copyWith(daftarSetoran: daftarBaru));

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Setoran berhasil dihapus')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final daftarSetoran = _target.daftarSetoran;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Target'),
        actions: [
          IconButton(
            onPressed: _editTarget,
            tooltip: 'Ubah Target',
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            onPressed: _hapusTarget,
            tooltip: 'Hapus Target',
            icon: const Icon(Icons.delete_outline, color: AppColors.danger),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            sliver: SliverToBoxAdapter(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: _target.sudahTercapai
                        ? AppColors.mossDark.withValues(alpha: 0.28)
                        : AppColors.borderSoft,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _target.namaTarget,
                            style: AppTheme.jakarta(
                              color: AppColors.darkGreen,
                              fontWeight: FontWeight.w800,
                              fontSize: 20,
                            ),
                          ),
                        ),
                        if (_target.sudahTercapai) ...[
                          const SizedBox(width: 8),
                          const BadgeTercapai(),
                        ],
                      ],
                    ),
                    const SizedBox(height: 14),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        AppFormatters.formatRupiah(_target.totalTerkumpul),
                        style: AppTheme.jakarta(
                          color: AppColors.darkGreen,
                          fontWeight: FontWeight.w800,
                          fontSize: 28,
                          letterSpacing: -0.6,
                          tabular: true,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'dari target ${AppFormatters.formatRupiah(_target.nominalTarget)}',
                      style: AppTheme.jakarta(
                        color: AppColors.textMuted,
                        fontSize: 12.5,
                        tabular: true,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TargetProgressSection(target: _target, barHeight: 8),
                    const SizedBox(height: 12),
                    Text(
                      _target.sudahTercapai
                          ? 'Selamat, target tabungan Anda sudah tercapai.'
                          : 'Kurang ${AppFormatters.formatRupiah(_target.sisaTarget)} lagi untuk mencapai target.',
                      style: AppTheme.jakarta(
                        color: _target.sudahTercapai
                            ? AppColors.mossDark
                            : AppColors.textMuted,
                        fontWeight: _target.sudahTercapai
                            ? FontWeight.w600
                            : FontWeight.w400,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 10),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Riwayat Setoran (${daftarSetoran.length})',
                style: AppTheme.jakarta(
                  color: AppColors.darkGreen,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          if (daftarSetoran.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Belum ada data setoran',
                        style: AppTheme.jakarta(
                          color: AppColors.darkGreen,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Tekan tombol Tambah Setoran di bawah untuk mulai mencatat.',
                        textAlign: TextAlign.center,
                        style: AppTheme.jakarta(
                          color: AppColors.textMuted,
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList.builder(
                itemCount: daftarSetoran.length,
                itemBuilder: (context, index) {
                  final setoran = daftarSetoran[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.borderSoft),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      title: Text(
                        AppFormatters.formatRupiah(setoran.jumlah),
                        style: AppTheme.jakarta(
                          color: AppColors.darkGreen,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          tabular: true,
                        ),
                      ),
                      subtitle: Text(
                        AppFormatters.formatTanggal(setoran.tanggal),
                        style: AppTheme.jakarta(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Ubah Setoran',
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 20,
                              color: AppColors.primary,
                            ),
                            onPressed: () =>
                                _tampilkanFormSetoran(setoranLama: setoran),
                          ),
                          IconButton(
                            tooltip: 'Hapus Setoran',
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 20,
                              color: AppColors.danger,
                            ),
                            onPressed: () => _hapusSetoran(setoran),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          decoration: const BoxDecoration(
            color: AppColors.background,
            border: Border(
              top: BorderSide(color: AppColors.borderSoft, width: 1),
            ),
          ),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: () => _tampilkanFormSetoran(),
              child: const Text('Tambah Setoran'),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dialog stateful untuk form tambah/ubah setoran agar lifecycle controller aman.
class _DialogFormSetoran extends StatefulWidget {
  final Setoran? setoranLama;

  const _DialogFormSetoran({this.setoranLama});

  @override
  State<_DialogFormSetoran> createState() => _DialogFormSetoranState();
}

class _DialogFormSetoranState extends State<_DialogFormSetoran> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _jumlahController;
  late DateTime _tanggalDipilih;

  @override
  void initState() {
    super.initState();
    _jumlahController = TextEditingController(
      text: widget.setoranLama != null
          ? widget.setoranLama!.jumlah.toString()
          : '',
    );
    _tanggalDipilih = widget.setoranLama?.tanggal ?? DateTime.now();
  }

  @override
  void dispose() {
    _jumlahController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggalDipilih,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() {
        _tanggalDipilih = picked;
      });
    }
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;
    final jumlah = AppFormatters.parseNominal(_jumlahController.text)!;
    final hasil = widget.setoranLama != null
        ? widget.setoranLama!.copyWith(
            jumlah: jumlah,
            tanggal: _tanggalDipilih,
          )
        : Setoran(
            id: AppFormatters.buatIdUnik(),
            jumlah: jumlah,
            tanggal: _tanggalDipilih,
          );
    Navigator.pop(context, hasil);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.setoranLama == null ? 'Tambah Setoran' : 'Ubah Setoran',
        style: AppTheme.jakarta(
          color: AppColors.darkGreen,
          fontWeight: FontWeight.w700,
          fontSize: 19,
        ),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _jumlahController,
                keyboardType: TextInputType.number,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Jumlah Setoran (Rp)',
                  hintText: 'Contoh: 100000',
                  prefixText: 'Rp ',
                ),
                validator: (value) =>
                    AppFormatters.validasiNominal(value, 'Jumlah setoran'),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _pilihTanggal,
                borderRadius: BorderRadius.circular(16),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Tanggal Setoran',
                  ),
                  child: Text(
                    AppFormatters.formatTanggal(_tanggalDipilih),
                    style: AppTheme.jakarta(
                      color: AppColors.darkGreen,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: _simpan,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
