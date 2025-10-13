// lib/settings_screen.dart
import 'package:flutter/material.dart';

// ApiService sınıfının TANIMI değil, SADECE İTHALATI (import) burada olmalıdır.
import 'api_service.dart';

class SettingsScreen extends StatefulWidget {
  final ApiService apiService;

  // SettingsScreen bir widget'tır, metot değil. Bu sınıf tanımı
  // 'undefined_method' hatasını çözer.
  const SettingsScreen({super.key, required this.apiService});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _ipController;
  late TextEditingController _portController;

  @override
  void initState() {
    super.initState();
    // ApiService'tan mevcut ayarları al ve Controller'lara ata
    _ipController = TextEditingController(text: widget.apiService.currentIp);
    _portController = TextEditingController(text: widget.apiService.currentPort);
  }

  @override
  void dispose() {
    _ipController.dispose();
    _portController.dispose();
    super.dispose();
  }

  // Ayarları kaydetme metodu
  Future<void> _saveSettings() async {
    if (_formKey.currentState!.validate()) {
      try {
        // ApiService'in saveSettings metodunu çağırarak ayarları kalıcı olarak kaydet
        await widget.apiService.saveSettings(
          _ipController.text.trim(),
          _portController.text.trim(),
        );

        if (mounted) {
          // Başarı mesajı göster
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Ayarlar başarıyla kaydedildi ve uygulandı.')),
          );
          // Ayarlar kaydedildikten sonra önceki ekrana geri dön
          Navigator.of(context).pop();
        }

      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Ayarlar kaydedilirken hata oluştu: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bağlantı Ayarları'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Lütfen API sunucunuzun IP adresi ve port numarasını girin.',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),

              // IP Adresi Alanı
              TextFormField(
                controller: _ipController,
                decoration: const InputDecoration(
                  labelText: 'Sunucu IP Adresi',
                  hintText: 'Örn: 192.168.1.10',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.url,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'IP adresi boş bırakılamaz.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Port Alanı
              TextFormField(
                controller: _portController,
                decoration: const InputDecoration(
                  labelText: 'Port Numarası',
                  hintText: 'Örn: 5000',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Port numarası boş bırakılamaz.';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Geçerli bir port numarası girin.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // Kaydet Butonu
              ElevatedButton.icon(
                onPressed: _saveSettings,
                icon: const Icon(Icons.save),
                label: const Text('AYARLARI KAYDET'),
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