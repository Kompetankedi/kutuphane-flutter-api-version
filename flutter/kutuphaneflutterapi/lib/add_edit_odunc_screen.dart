// lib/add_edit_odunc_screen.dart
import 'package:flutter/material.dart';
import 'api_service.dart';
import 'package:intl/intl.dart';

class AddEditOduncScreen extends StatefulWidget {
  final ApiService apiService;
  final Map<String, dynamic>? kayit;

  const AddEditOduncScreen({super.key, required this.apiService, this.kayit});

  @override
  State<AddEditOduncScreen> createState() => _AddEditOduncScreenState();
}

class _AddEditOduncScreenState extends State<AddEditOduncScreen> {
  final _formKey = GlobalKey<FormState>();

  // SÜTUN ADLARI: Oisim, Osınıf, Okitapid, Oalınmatarihi, Okitap
  late TextEditingController _isimController;
  late TextEditingController _sinifController;
  late TextEditingController _kitapController;
  late TextEditingController _kitapIdController;
  late DateTime _alinmaTarihi;
  late bool _isEditing;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.kayit != null;

    if (_isEditing) {
      // Düzenleme
      _isimController = TextEditingController(
        text: widget.kayit!['Oisim']?.toString() ?? '',
      );
      _sinifController = TextEditingController(
        text: widget.kayit!['Osınıf']?.toString() ?? '',
      );
      _kitapController = TextEditingController(
        text: widget.kayit!['Okitap']?.toString() ?? '',
      );
      _kitapIdController = TextEditingController(
        text: widget.kayit!['Okitapid']?.toString() ?? '',
      );

      // Güvenli tarih parsing
      try {
        String tarihStr = widget.kayit!['Oalınmatarihi']?.toString() ?? '';
        if (tarihStr.isNotEmpty && tarihStr != 'null') {
          _alinmaTarihi = DateTime.parse(tarihStr);
        } else {
          _alinmaTarihi = DateTime.now();
        }
      } catch (e) {
        print('Date parsing error in edit mode: $e');
        _alinmaTarihi = DateTime.now();
      }
    } else {
      // Ekleme
      _isimController = TextEditingController();
      _sinifController = TextEditingController();
      _kitapController = TextEditingController();
      _kitapIdController = TextEditingController();
      _alinmaTarihi = DateTime.now();
    }
  }

  @override
  void dispose() {
    _isimController.dispose();
    _sinifController.dispose();
    _kitapController.dispose();
    _kitapIdController.dispose();
    super.dispose();
  }

  // Tarih Seçici
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _alinmaTarihi,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _alinmaTarihi) {
      setState(() {
        _alinmaTarihi = picked;
      });
    }
  }

  // Kaydetme İşlemi
  Future<void> _saveRecord() async {
    if (!_formKey.currentState!.validate()) return;

    final Map<String, dynamic> data = {
      // SÜTUN ADLARI DOĞRULANDI
      'Oisim': _isimController.text.trim(),
      'Osınıf': _sinifController.text.trim(),
      'Okitap': _kitapController.text.trim(),
      'Okitapid': int.tryParse(_kitapIdController.text.trim()) ?? 0,
      'Oalınmatarihi': DateFormat('yyyy-MM-dd').format(_alinmaTarihi),
      'Oalındımı': widget.kayit?['Oalındımı'] ?? 'ALINMADI',
      // API'ye null veya boş string göndermek yerine null gönderilebilir.
      'Oiadetarih':
          widget.kayit?['Oiadetarih']?.toString().toUpperCase() == 'NULL'
          ? null
          : widget.kayit?['Oiadetarih'],
    };

    String successMessage;
    // Endpoint: '/odunc' olarak güncellendi.
    String endpoint = '/odunc';

    try {
      if (_isEditing) {
        final id = widget.kayit!['id'];
        await widget.apiService.updateData('$endpoint/$id', data);
        successMessage = 'Kayıt başarıyla güncellendi.';
      } else {
        await widget.apiService.postData(endpoint, data);
        successMessage = 'Yeni kayıt başarıyla eklendi.';
      }

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(successMessage)));
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Hata: ${e.toString()}')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Ödünç Kaydı Düzenle' : 'Yeni Ödünç Kaydı Ekle',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Öğrenci Adı (Oisim)
              TextFormField(
                controller: _isimController,
                decoration: const InputDecoration(
                  labelText: 'Öğrenci Adı Soyadı',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.trim().isEmpty ? 'Boş bırakılamaz.' : null,
              ),
              const SizedBox(height: 16),

              // Sınıf (Osınıf)
              TextFormField(
                controller: _sinifController,
                decoration: const InputDecoration(
                  labelText: 'Sınıfı (Örn: 9/A)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.trim().isEmpty ? 'Boş bırakılamaz.' : null,
              ),
              const SizedBox(height: 16),

              // Kitap Adı (Okitap)
              TextFormField(
                controller: _kitapController,
                decoration: const InputDecoration(
                  labelText: 'Kitap Adı',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value!.trim().isEmpty ? 'Boş bırakılamaz.' : null,
              ),
              const SizedBox(height: 16),

              // Kitap ID (Okitapid)
              TextFormField(
                controller: _kitapIdController,
                decoration: const InputDecoration(
                  labelText: 'Kitap ID',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) => int.tryParse(value!) == null
                    ? 'Geçerli bir Kitap ID giriniz.'
                    : null,
              ),
              const SizedBox(height: 24),

              // Alınma Tarihi (Oalınmatarihi)
              Row(
                children: [
                  Text(
                    'Alınma Tarihi: ${DateFormat('dd.MM.yyyy').format(_alinmaTarihi)}',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(width: 10),
                  TextButton(
                    onPressed: () => _selectDate(context),
                    child: const Text('Tarih Seç'),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 24),

              // Kaydet Butonu
              Center(
                child: ElevatedButton.icon(
                  onPressed: _saveRecord,
                  icon: const Icon(Icons.save),
                  label: Text(_isEditing ? 'GÜNCELLE' : 'EKLE'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
