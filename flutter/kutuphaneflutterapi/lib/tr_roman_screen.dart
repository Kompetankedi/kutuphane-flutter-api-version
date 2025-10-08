// lib/tr_roman_screen.dart
import 'package:flutter/material.dart';
import 'api_service.dart'; // DEĞİŞTİ
import 'dart:convert';
import 'add_edit_roman_screen.dart';

class TrRomanScreen extends StatefulWidget {
  final ApiService apiService; // DEĞİŞTİ
  const TrRomanScreen({super.key, required this.apiService}); // DEĞİŞTİ

  @override
  State<TrRomanScreen> createState() => _TrRomanScreenState();
}

class _TrRomanScreenState extends State<TrRomanScreen> {
  List<Map<String, dynamic>> _romanlar = [];
  List<Map<String, dynamic>> _filteredRomanlar = [];
  bool _isLoading = true;
  String _errorMessage = '';

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchRomans();
    _searchController.addListener(_filterRecords);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // --- 1. VERİ ÇEKME İŞLEMİ (API GET) ---
  Future<void> _fetchRomans() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
      _romanlar = [];
      _filteredRomanlar = [];
    });

    try {
      // API'den Türkçe Romanları çek
      final data = await widget.apiService.fetchData('/trroman');

      setState(() {
        _romanlar = data;
        _isLoading = false;
        _filterRecords(); // Veri çekildikten sonra filtrele
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Veri çekilirken hata oluştu: ${e.toString()}';
        _isLoading = false;
        debugPrint('TrRoman Hata: $_errorMessage');
      });
    }
  }

  // --- 2. KAYITLARI FİLTRELEME VE ARAMA ---
  void _filterRecords() {
    final searchTerm = _searchController.text.toLowerCase().trim();
    if (searchTerm.isEmpty) {
      setState(() {
        _filteredRomanlar = _romanlar;
      });
      return;
    }

    setState(() {
      _filteredRomanlar = _romanlar.where((roman) {
        final ad = roman['KitapAdi']?.toString().toLowerCase() ?? '';
        final yazar = roman['KitapYazar']?.toString().toLowerCase() ?? '';
        final kitapNo = roman['KitapNo']?.toString().toLowerCase() ?? '';

        return ad.contains(searchTerm) ||
            yazar.contains(searchTerm) ||
            kitapNo.contains(searchTerm);
      }).toList();
    });
  }

  // --- 3. KAYIT SİLME İŞLEMİ ---
  Future<void> _deleteRoman(dynamic id) async {
    final bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Silme Onayı'),
        content: Text('$id ID\'li Türkçe romanı silmek istediğinizden emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('İPTAL'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('SİL', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    ) ?? false;

    if (!confirm) return;

    try {
      // API DELETE isteği
      await widget.apiService.deleteData('/trroman/$id');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$id ID\'li kayıt başarıyla silindi.')),
        );
        _fetchRomans(); // Listeyi yeniden çek
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Silme hatası: ${e.toString()}')),
        );
      }
    }
  }

  // --- 4. YENİ KAYIT EKRANINA GİTME (Ekleme/Düzenleme) ---
  void _navigateToAddEdit({Map<String, dynamic>? roman}) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddEditRomanScreen(
          apiService: widget.apiService, // DEĞİŞTİ
          roman: roman,
        ),
      ),
    );

    if (result == true) {
      _fetchRomans(); // Kayıt eklendiyse/güncellendiyse listeyi yenile
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Türkçe Roman İşlemleri'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _navigateToAddEdit(),
            tooltip: 'Yeni Roman Ekle',
          ),
        ],
      ),
      body: Column(
        children: [
          // Arama Çubuğu
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Kitap Adı, Yazar veya Kitap No ile Ara',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),

          // Hata Mesajı veya Yükleniyor Gösterimi
          if (_isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (_errorMessage.isNotEmpty)
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(_errorMessage, style: const TextStyle(color: Colors.red)),
                ),
              ),
            )
          else if (_filteredRomanlar.isEmpty)
              Expanded(
                child: Center(
                  child: Text(_searchController.text.isEmpty
                      ? 'Henüz hiç Türkçe roman kaydı yok.'
                      : 'Arama sonuç vermedi.'),
                ),
              )
            // Liste
            else
              Expanded(
                child: ListView.builder(
                  itemCount: _filteredRomanlar.length,
                  itemBuilder: (context, index) {
                    final roman = _filteredRomanlar[index];
                    // Veri tipleri ve null kontrolü API'den gelen JSON'a göre ayarlandı
                    String ad = roman['KitapAdi']?.toString() ?? 'Bilinmiyor';
                    String yazar = roman['KitapYazar']?.toString() ?? 'Bilinmiyor';
                    String kitapNo = roman['KitapNo']?.toString() ?? '—';
                    dynamic id = roman['id'];

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(child: Text(kitapNo)),
                        title: Text(
                          ad,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'Yazar: $yazar\nKitap No: $kitapNo',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blueGrey),
                              tooltip: 'Düzenle',
                              onPressed: () => _navigateToAddEdit(roman: roman),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteRoman(id),
                            ),
                          ],
                        ),
                        isThreeLine: true,
                      ),
                    );
                  },
                ),
              ),
        ],
      ),
    );
  }
}