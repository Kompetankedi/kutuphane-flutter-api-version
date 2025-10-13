// lib/tr_roman_screen.dart
import 'package:flutter/material.dart';
import 'api_service.dart';
import 'dart:convert';
import 'add_edit_roman_screen.dart';

class TrRomanScreen extends StatefulWidget {
  final ApiService apiService;
  const TrRomanScreen({super.key, required this.apiService});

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
    _searchController.addListener(_filterRecords);
    // Use post-frame callback to prevent blocking UI during navigation
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchRomans();
    });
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
      // Endpoint: '/trroman' olarak güncellendi.
      final data = await widget.apiService.fetchData('/trroman');

      setState(() {
        _romanlar = data.cast<Map<String, dynamic>>();
        _isLoading = false;
        _filterRecords();
      });
    } catch (e) {
      setState(() {
        _errorMessage =
            'Türkçe Romanlar çekilirken hata oluştu: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  // --- 2. KAYITLARI FİLTRELEME VE ARAMA ---
  void _filterRecords() {
    String searchTerm = _searchController.text.toLowerCase().trim();

    setState(() {
      _filteredRomanlar = _romanlar.where((roman) {
        // Sütun Adları: KitapAdi, KitapYazar, KitapNo
        String ad = roman['KitapAdi']?.toString().toLowerCase() ?? '';
        String yazar = roman['KitapYazar']?.toString().toLowerCase() ?? '';
        String kitapNo = roman['KitapNo']?.toString().toLowerCase() ?? '';

        return ad.contains(searchTerm) ||
            yazar.contains(searchTerm) ||
            kitapNo.contains(searchTerm);
      }).toList();
    });
  }

  // --- 3. KAYIT SİLME İŞLEMİ ---
  Future<void> _deleteRoman(dynamic id) async {
    final bool confirm =
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Silme Onayı'),
            content: Text(
              '$id ID\'li Türkçe Romanı silmek istediğinizden emin misiniz?',
            ),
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
        ) ??
        false;

    if (!confirm) return;

    try {
      // Endpoint: '/trroman' olarak güncellendi.
      await widget.apiService.deleteData('/trroman/$id');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Kayıt başarıyla silindi.')));
        _fetchRomans();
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
        builder: (context) =>
            AddEditRomanScreen(apiService: widget.apiService, roman: roman),
      ),
    );

    if (result == true) {
      _fetchRomans();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Türkçe Romanlar'),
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
                  child: Text(
                    _errorMessage,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              ),
            )
          else if (_filteredRomanlar.isEmpty)
            Expanded(
              child: Center(
                child: Text(
                  _searchController.text.isEmpty
                      ? 'Türkçe Roman kaydı bulunmamaktadır.'
                      : 'Arama sonuç vermedi.',
                ),
              ),
            )
          // Liste
          else
            Expanded(
              child: ListView.builder(
                itemCount: _filteredRomanlar.length,
                itemBuilder: (context, index) {
                  final roman = _filteredRomanlar[index];
                  // SÜTUN ADLARI DOĞRULANDI
                  String ad = roman['KitapAdi']?.toString() ?? 'Bilinmiyor';
                  String yazar =
                      roman['KitapYazar']?.toString() ?? 'Bilinmiyor';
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
                      subtitle: Text('Yazar: $yazar\nKitap No: $kitapNo'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.edit,
                              color: Colors.blueGrey,
                            ),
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
