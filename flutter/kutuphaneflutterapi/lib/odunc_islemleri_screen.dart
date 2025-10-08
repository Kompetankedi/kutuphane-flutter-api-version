// lib/odunc_islemleri_screen.dart
import 'package:flutter/material.dart';
import 'api_service.dart' as api; // YENİ: 'api' takma adını kullan
import 'dart:convert';
import 'package:intl/intl.dart';
import 'add_edit_odunc_screen.dart'; // AddEditOduncScreen'in burada tanımlı olduğunu varsayıyoruz.

enum OduncFilter { all, notReturned }

class OduncIslemleriScreen extends StatefulWidget {
  final api.ApiService apiService; // GÜNCELLENDİ
  const OduncIslemleriScreen({super.key, required this.apiService}); // GÜNCELLENDİ

  @override
  State<OduncIslemleriScreen> createState() => _OduncIslemleriScreenState();
}

class _OduncIslemleriScreenState extends State<OduncIslemleriScreen> {
  List<Map<String, dynamic>> _oduncKayitlari = [];
  List<Map<String, dynamic>> _filteredOduncKayitlari = [];
  bool _isLoading = true;
  String _errorMessage = '';

  OduncFilter _currentFilter = OduncFilter.all;

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchOduncKayitlari();
    _searchController.addListener(_filterRecords);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // --- 1. VERİ ÇEKME İŞLEMİ (API GET) ---
  Future<void> _fetchOduncKayitlari() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
      _oduncKayitlari = [];
      _filteredOduncKayitlari = [];
    });

    try {
      // API'den ödünç kayıtlarını çek
      final data = await widget.apiService.fetchData('/odunc');

      setState(() {
        // Gelen verinin List<Map<String, dynamic>> olduğunu varsayıyoruz.
        _oduncKayitlari = data.cast<Map<String, dynamic>>();
        _isLoading = false;
        _filterRecords(); // Veri çekildikten sonra filtrele
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Veri çekilirken hata oluştu: ${e.toString()}';
        _isLoading = false;
        debugPrint('Odunc Kayıtları Hata: $_errorMessage');
      });
    }
  }

  // --- 2. KAYITLARI FİLTRELEME VE ARAMA ---
  void _filterRecords() {
    String searchTerm = _searchController.text.toLowerCase().trim();

    // 1. Filtreye göre kayıtları ayır
    List<Map<String, dynamic>> tempFilter = _oduncKayitlari.where((kayit) {
      bool matchesFilter = true;

      // İade Edilmedi filtresi
      if (_currentFilter == OduncFilter.notReturned) {
        matchesFilter = kayit['AlindiMi']?.toString().toUpperCase() == 'ALINMADI';
      }

      // Arama terimi filtresi
      bool matchesSearch = true;
      if (searchTerm.isNotEmpty) {
        matchesSearch = kayit.values.any((value) {
          // Öğrenci Adı ve Sınıfına göre arama yap
          if (value is String) {
            return value.toLowerCase().contains(searchTerm);
          }
          return false;
        });

        // Kitap ID'ye göre arama (numara olarak)
        if (!matchesSearch && int.tryParse(searchTerm) != null) {
          matchesSearch = kayit['KitapID'] == int.parse(searchTerm);
        }
      }

      return matchesFilter && matchesSearch;
    }).toList();

    setState(() {
      _filteredOduncKayitlari = tempFilter;
    });
  }


  // --- 3. KAYIT SİLME İŞLEMİ ---
  Future<void> _deleteRecord(dynamic id) async {
    final bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Silme Onayı'),
        content: Text('$id ID\'li ödünç kaydını silmek istediğinizden emin misiniz?'),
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
      await widget.apiService.deleteData('/odunc/$id');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$id ID\'li kayıt başarıyla silindi.')),
        );
        _fetchOduncKayitlari(); // Listeyi yeniden çek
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
  void _navigateToAddEdit({Map<String, dynamic>? kayit}) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        // Hata muhtemelen burada değil, AddEditOduncScreen'in kendi dosyasında API/SQL Service değişikliğinden kaynaklanıyor.
        builder: (context) => AddEditOduncScreen(
          apiService: widget.apiService,
          kayit: kayit,
        ),
      ),
    );

    if (result == true) {
      _fetchOduncKayitlari(); // Kayıt eklendiyse/güncellendiyse listeyi yenile
    }
  }

  // --- 5. İADE İŞLEMİNİ GERÇEKLEŞTİRME ---
  Future<void> _iadeEt(Map<String, dynamic> kayit) async {
    final int id = kayit['id'];

    // Güncellenecek veriyi hazırla (ALINDI ve İade Tarihi = Şimdi)
    final Map<String, dynamic> updatedData = Map.from(kayit); // Mevcut kaydı kopyala
    updatedData['AlindiMi'] = 'ALINDI';
    // Tarihi API'nin beklediği formata (yyyy-MM-dd) çevir
    updatedData['IadeTarihi'] = DateFormat('yyyy-MM-dd').format(DateTime.now());
    // Öğrenci Isim ve Sınıfı tekrar string olarak yolla
    updatedData['OgrenciIsim'] = updatedData['OgrenciIsim'].toString();
    updatedData['OgrenciSinif'] = updatedData['OgrenciSinif'].toString();

    try {
      // API PUT isteği
      await widget.apiService.updateData('/odunc/$id', updatedData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${kayit['OgrenciIsim']} adlı öğrencinin iadesi yapıldı.')),
        );
        _fetchOduncKayitlari(); // Listeyi yeniden çek
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('İade hatası: ${e.toString()}')),
        );
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ödünç İşlemleri'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _navigateToAddEdit(),
            tooltip: 'Yeni Ödünç Kaydı Ekle',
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
                labelText: 'Öğrenci Adı/Sınıfı veya Kitap ID ile Ara',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),

          // Filtre Butonları
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ChoiceChip(
                  label: const Text('Tümü'),
                  selected: _currentFilter == OduncFilter.all,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _currentFilter = OduncFilter.all;
                        _filterRecords();
                      });
                    }
                  },
                ),
                ChoiceChip(
                  label: const Text('İade Edilmedikler'),
                  selected: _currentFilter == OduncFilter.notReturned,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _currentFilter = OduncFilter.notReturned;
                        _filterRecords();
                      });
                    }
                  },
                ),
              ],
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
          else if (_filteredOduncKayitlari.isEmpty)
              Expanded(
                child: Center(
                  child: Text(_searchController.text.isEmpty && _currentFilter == OduncFilter.all
                      ? 'Henüz hiç ödünç kaydı yok.'
                      : 'Arama/Filtre sonuç vermedi.'),
                ),
              )
            // Liste
            else
              Expanded(
                child: ListView.builder(
                  itemCount: _filteredOduncKayitlari.length,
                  itemBuilder: (context, index) {
                    final kayit = _filteredOduncKayitlari[index];
                    // Veri tipleri API'den gelen JSON'a göre ayarlandı
                    dynamic id = kayit['id'];
                    String ogrenciIsim = kayit['OgrenciIsim']?.toString() ?? 'Bilinmiyor';
                    String ogrenciSinif = kayit['OgrenciSinif']?.toString() ?? '—';
                    dynamic kitapId = kayit['KitapID'];

                    // Not: KitapAdi burada yok, API'den gelmesi gerekir (JOIN). Şimdilik KitapID'yi kullanacağız.
                    String kitap = 'Kitap ID: $kitapId';

                    // Tarihleri yyyy-MM-dd formatından dd.MM.yyyy formatına çevirme
                    String alinmaTarihi = kayit['AlinmaTarihi']?.toString() ?? '—';
                    if (alinmaTarihi != '—' && alinmaTarihi.length >= 10) {
                      alinmaTarihi = DateFormat('dd.MM.yyyy').format(DateTime.parse(alinmaTarihi.substring(0,10)));
                    }

                    String iadeTarihi = kayit['IadeTarihi']?.toString() ?? '—';
                    if (iadeTarihi.toUpperCase() == 'NULL' || iadeTarihi.isEmpty) {
                      iadeTarihi = 'Bekleniyor';
                    } else if (iadeTarihi != '—' && iadeTarihi.length >= 10) {
                      iadeTarihi = DateFormat('dd.MM.yyyy').format(DateTime.parse(iadeTarihi.substring(0,10)));
                    }

                    String alindiMi = kayit['AlindiMi']?.toString() ?? '—';

                    // İade Edilmediyse İade Et butonu, edildiyse Tamamlandı ikonu
                    Widget actionButton;
                    if (alindiMi == 'ALINMADI') {
                      actionButton = IconButton(
                        icon: const Icon(Icons.check_circle_outline, color: Colors.green),
                        tooltip: 'İade Et',
                        onPressed: () => _iadeEt(kayit),
                      );
                    } else {
                      actionButton = const Icon(Icons.done_all, color: Colors.green);
                    }

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(child: Text(ogrenciSinif)),
                        title: Text(
                          ogrenciIsim,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Kitap: $kitap'),
                            Text('Veriliş: $alinmaTarihi'),
                            Text('İade: $iadeTarihi'),
                            const SizedBox(height: 4),
                            Text(
                              'Durum: $alindiMi',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: alindiMi == 'ALINDI'
                                    ? (Theme.of(context).brightness == Brightness.dark ? Colors.green.shade300 : Colors.green.shade800)
                                    : (Theme.of(context).brightness == Brightness.dark ? Colors.red.shade300 : Colors.red.shade800),
                              ),
                            ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            actionButton,
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blueGrey),
                              tooltip: 'Düzenle',
                              onPressed: () => _navigateToAddEdit(kayit: kayit),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteRecord(id),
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