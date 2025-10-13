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
  // Ortak navigasyon fonksiyonu
  void _navigateToScreen(Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => screen),
    );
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
              SettingsScreen(apiService: widget.apiService), // apiService'i geçir
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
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
                  TrRomanScreen(apiService: widget.apiService), // apiService'i geçir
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
                  YabanciRomanScreen(apiService: widget.apiService), // apiService'i geçir
                ),
              ),
            ),
            const SizedBox(height: 10),

            const Divider(height: 30),

            // Yardım/Bilgi Alanı
            ListTile(
              title: const Text('Bilgi'),
              subtitle: Text('Sunucu IP: ${widget.apiService.currentIp}:${widget.apiService.currentPort}'),
              leading: const Icon(Icons.info_outline, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}