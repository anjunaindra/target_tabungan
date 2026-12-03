import 'package:flutter/material.dart';
import '../models/target_tabungan.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Halaman form untuk menambah atau mengubah data [TargetTabungan].
class HalamanFormTarget extends StatefulWidget {
  final TargetTabungan? target;

  const HalamanFormTarget({super.key, this.target});

  @override
  State<HalamanFormTarget> createState() => _HalamanFormTargetState();
}

class _HalamanFormTargetState extends State<HalamanFormTarget> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaController;
  late final TextEditingController _nominalController;

  bool get _isEditMode => widget.target != null;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(
      text: widget.target?.namaTarget ?? '',
    );
    _nominalController = TextEditingController(
      text:
          widget.target != null ? widget.target!.nominalTarget.toString() : '',
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nominalController.dispose();
    super.dispose();
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final nama = _namaController.text.trim();
    final nominal = AppFormatters.parseNominal(_nominalController.text)!;

    final hasil = _isEditMode
        ? widget.target!.copyWith(
            namaTarget: nama,
            nominalTarget: nominal,
          )
        : TargetTabungan(
            id: AppFormatters.buatIdUnik(),
            namaTarget: nama,
            nominalTarget: nominal,
            daftarSetoran: const [],
          );

    Navigator.pop(context, hasil);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Ubah Target' : 'Tambah Target'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.borderSoft),
          ),
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _isEditMode
                      ? 'Perbarui nama dan nominal target'
                      : 'Isi nama dan nominal target tabungan',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _namaController,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Nama Target',
                    hintText: 'Contoh: Beli Laptop, Dana Darurat',
                  ),
                  validator: (value) =>
                      AppFormatters.validasiWajib(value, 'Nama target'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nominalController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _simpan(),
                  decoration: const InputDecoration(
                    labelText: 'Nominal Target (Rp)',
                    hintText: 'Contoh: 5000000',
                    prefixText: 'Rp ',
                  ),
                  validator: (value) =>
                      AppFormatters.validasiNominal(value, 'Nominal target'),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: _simpan,
                    child: Text(
                      _isEditMode ? 'Simpan Perubahan' : 'Simpan Target',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
