// lib/main_screen.dart
import 'package:flutter/material.dart';
import 'api_service.dart'; // ApiService'i dahil et
import 'odunc_islemleri_screen.dart'; // Ödünç İşlemleri
import 'tr_roman_screen.dart'; // Türkçe Roman
import 'yabanci_roman_screen.dart'; // Yabancı Roman
import 'settings_screen.dart'; // Ayarlar

class MainScreen extends StatefulWidget {
  final ApiService apiService; // ApiService'i constructor ile al
  const MainScreen({super.key, required this.apiService});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  bool _isConnected = false;
  bool _isCheckingConnection = true;

  @override
  void initState() {
    super.initState();
    _checkServerConnection();
  }

  // Sunucu bağlantısını kontrol et
  Future<void> _checkServerConnection() async {
    setState(() {
      _isCheckingConnection = true;
    });

    try {
      // Dedicated test endpoint kullan
      final isConnected = await widget.apiService.testConnection();
      if (mounted) {
        setState(() {
          _isConnected = isConnected;
          _isCheckingConnection = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isConnected = false;
          _isCheckingConnection = false;
        });
      }
    }
  }

  // Ortak navigasyon fonksiyonu
  void _navigateToScreen(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (context) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kütüphane Yönetim Sistemi'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          // Ayarlar Ekranı
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => _navigateToScreen(
              SettingsScreen(
                apiService: widget.apiService,
              ), // apiService'i geçir
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Sunucu Bağlantı Durumu Kartı
            Card(
              color: _isCheckingConnection
                  ? Colors.grey.shade200
                  : _isConnected
                  ? Colors.green.shade50
                  : Colors.red.shade50,
              child: ListTile(
                leading: _isCheckingConnection
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        _isConnected ? Icons.cloud_done : Icons.cloud_off,
                        color: _isConnected ? Colors.green : Colors.red,
                        size: 32,
                      ),
                title: Text(
                  _isCheckingConnection
                      ? 'Bağlantı Kontrol Ediliyor...'
                      : _isConnected
                      ? 'Sunucuya Bağlı'
                      : 'Sunucuya Bağlanılamıyor',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _isCheckingConnection
                        ? Colors.grey.shade700
                        : _isConnected
                        ? Colors.green.shade900
                        : Colors.red.shade900,
                  ),
                ),
                subtitle: Text(
                  'Sunucu: ${widget.apiService.currentIp}:${widget.apiService.currentPort}',
                  style: TextStyle(
                    color: _isCheckingConnection
                        ? Colors.grey.shade600
                        : _isConnected
                        ? Colors.green.shade700
                        : Colors.red.shade700,
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Bağlantıyı Yeniden Kontrol Et',
                  onPressed: _checkServerConnection,
                ),
              ),
            ),
            const SizedBox(height: 10),
            // Ödünç İşlemleri Kartı (Hata Veren Kısım Düzeltildi)
            Card(
              child: ListTile(
                leading: const Icon(Icons.swap_horiz, color: Colors.blue),
                title: const Text('Ödünç İşlemleri'),
                subtitle: const Text('Kitap Kayıt, İade ve Düzenleme'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () => _navigateToScreen(
                  // ÇÖZÜM: apiService'i OduncIslemleriScreen'e prop olarak gönderiyoruz.
                  OduncIslemleriScreen(apiService: widget.apiService),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Türkçe Roman Kartı
            Card(
              child: ListTile(
                leading: const Icon(Icons.menu_book, color: Colors.brown),
                title: const Text('Türkçe Romanlar'),
                subtitle: const Text('Türkçe Edebiyat Kitapları'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () => _navigateToScreen(
                  TrRomanScreen(
                    apiService: widget.apiService,
                  ), // apiService'i geçir
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Yabancı Roman Kartı
            Card(
              child: ListTile(
                leading: const Icon(Icons.travel_explore, color: Colors.orange),
                title: const Text('Yabancı Romanlar'),
                subtitle: const Text('Çeviri Roman Kitapları'),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () => _navigateToScreen(
                  YabanciRomanScreen(
                    apiService: widget.apiService,
                  ), // apiService'i geçir
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
