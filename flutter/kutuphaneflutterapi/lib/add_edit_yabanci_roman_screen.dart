// lib/add_edit_yabanci_roman_screen.dart (GÜNCELLENMİŞ - API)

import 'package:flutter/material.dart';
import 'api_service.dart'; // DEĞİŞTİ

class AddEditYabanciRomanScreen extends StatefulWidget {
  final ApiService apiService; // DEĞİŞTİ
  final Map<String, dynamic>? roman;

  const AddEditYabanciRomanScreen({super.key, required this.apiService, this.roman}); // DEĞİŞTİ

  @override
  State<AddEditYabanciRomanScreen> createState() => _AddEditYabanciRomanScreenState();
}

class _AddEditYabanciRomanScreenState extends State<AddEditYabanciRomanScreen> {
  final _formKey = GlobalKey<FormState>();

  // Text Controller'lar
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

  // --- KAYDET/GÜNCELLEME İŞLEMİ (API POST/PUT) ---
  Future<void> _saveRoman() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final romanData = {
      'KitapAdi': _kitapAdiController.text,
      'KitapYazar': _kitapYazarController.text,
      // KitapNo'yu BigInt olarak gönderiyoruz
      'KitapNo': int.tryParse(_kitapNoController.text) ?? 0,
    };

    try {
      String responseMessage;

      if (isEditing) {
        // PUT (Güncelleme)
        final id = widget.roman!['id'];
        responseMessage = await widget.apiService.updateData('/yabanciroman/$id', romanData); // yabanciroman endpoint'i
      } else {
        // POST (Yeni Kayıt)
        responseMessage = await widget.apiService.postData('/yabanciroman', romanData); // yabanciroman endpoint'i
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  isEditing ? 'Kitap başarıyla güncellendi!' : 'Yeni kitap başarıyla eklendi!')),
        );
        Navigator.of(context).pop(true); // İşlem başarılı, listeyi yenilemek için true döndür
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEditing
                ? 'Güncelleme hatası: ${e.toString()}'
                : 'Ekleme hatası: ${e.toString()}'),
          ),
        );
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Yabancı Roman Düzenle' : 'Yeni Yabancı Roman Ekle'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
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