// lib/add_edit_roman_screen.dart
import 'package:flutter/material.dart';
import 'api_service.dart';

class AddEditRomanScreen extends StatefulWidget {
  final ApiService apiService;
  final Map<String, dynamic>? roman;

  const AddEditRomanScreen({super.key, required this.apiService, this.roman});

  @override
  State<AddEditRomanScreen> createState() => _AddEditRomanScreenState();
}

class _AddEditRomanScreenState extends State<AddEditRomanScreen> {
  final _formKey = GlobalKey<FormState>();

  // Sütun Adları: KitapAdi, KitapYazar, KitapNo
  late final TextEditingController _kitapAdiController;
  late final TextEditingController _kitapYazarController;
  late final TextEditingController _kitapNoController;

  bool get isEditing => widget.roman != null;

  @override
  void initState() {
    super.initState();
    // Mevcut verilerle controller'ları doldurun
    _kitapAdiController = TextEditingController(text: widget.roman?['KitapAdi']?.toString() ?? '');
    _kitapYazarController = TextEditingController(text: widget.roman?['KitapYazar']?.toString() ?? '');
    _kitapNoController = TextEditingController(text: widget.roman?['KitapNo']?.toString() ?? '');
  }

  @override
  void dispose() {
    _kitapAdiController.dispose();
    _kitapYazarController.dispose();
    _kitapNoController.dispose();
    super.dispose();
  }

  Future<void> _saveRoman() async {
    if (!_formKey.currentState!.validate()) return;

    final Map<String, dynamic> data = {
      'KitapAdi': _kitapAdiController.text.trim(),
      'KitapYazar': _kitapYazarController.text.trim(),
      // KitapNo bigint olduğu için int'e çeviriyoruz
      'KitapNo': int.tryParse(_kitapNoController.text.trim()) ?? 0,
    };

    String endpoint = '/trroman';
    String successMessage;

    try {
      if (isEditing) {
        final id = widget.roman!['id'];
        await widget.apiService.updateData('$endpoint/$id', data);
        successMessage = 'Kayıt başarıyla güncellendi.';
      } else {
        await widget.apiService.postData(endpoint, data);
        successMessage = 'Yeni kitap başarıyla eklendi.';
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(successMessage)),
        );
        Navigator.of(context).pop(true); // Başarılı, önceki ekranı yenile
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Türkçe Roman Düzenle' : 'Yeni Türkçe Roman Ekle'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Kitap Adı
              TextFormField(
                controller: _kitapAdiController,
                decoration: const InputDecoration(labelText: 'Kitap Adı', border: OutlineInputBorder()),
                validator: (value) => value == null || value.isEmpty ? 'Kitap Adı gereklidir.' : null,
              ),
              const SizedBox(height: 16),

              // Kitap Yazar
              TextFormField(
                controller: _kitapYazarController,
                decoration: const InputDecoration(labelText: 'Kitap Yazar', border: OutlineInputBorder()),
                validator: (value) => value == null || value.isEmpty ? 'Yazar adı gereklidir.' : null,
              ),
              const SizedBox(height: 16),

              // Kitap No
              TextFormField(
                controller: _kitapNoController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Kitap No', border: OutlineInputBorder()),
                validator: (value) => value == null || int.tryParse(value) == null ? 'Geçerli bir numara girin.' : null,
              ),
              const SizedBox(height: 32),

              // Kaydet Butonu
              ElevatedButton.icon(
                onPressed: _saveRoman,
                icon: const Icon(Icons.save),
                label: Text(isEditing ? 'DEĞİŞİKLİKLERİ KAYDET' : 'KİTAP EKLE'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}