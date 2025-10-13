// lib/yabanci_roman_screen.dart
import 'package:flutter/material.dart';
import 'api_service.dart';
import 'dart:convert';
import 'add_edit_yabanci_roman_screen.dart';

class YabanciRomanScreen extends StatefulWidget {
  final ApiService apiService;
  const YabanciRomanScreen({super.key, required this.apiService});

  @override
  State<YabanciRomanScreen> createState() => _YabanciRomanScreenState();
}

class _YabanciRomanScreenState extends State<YabanciRomanScreen> {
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
      // Endpoint: '/yabanciroman' olarak güncellendi.
      final data = await widget.apiService.fetchData('/yabanciroman');

      setState(() {
        _romanlar = data.cast<Map<String, dynamic>>();
        _isLoading = false;
        _filterRecords();
      });
    } catch (e) {
      setState(() {
        _errorMessage =
            'Yabancı Romanlar çekilirken hata oluştu: ${e.toString()}';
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
  Future<void> _deleteYabanciRoman(dynamic id) async {
    final bool confirm =
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Silme Onayı'),
            content: Text(
              '$id ID\'li Yabancı Romanı silmek istediğinizden emin misiniz?',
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
      // Endpoint: '/yabanciroman' olarak güncellendi.
      await widget.apiService.deleteData('/yabanciroman/$id');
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
        builder: (context) => AddEditYabanciRomanScreen(
          apiService: widget.apiService,
          roman: roman,
        ),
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
        title: const Text('Yabancı Romanlar'),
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
                      ? 'Yabancı Roman kaydı bulunmamaktadır.'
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
                            onPressed: () => _deleteYabanciRoman(id),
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
