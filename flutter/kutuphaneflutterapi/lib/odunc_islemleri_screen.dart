// lib/odunc_islemleri_screen.dart
import 'package:flutter/material.dart';
import 'api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';
import 'add_edit_odunc_screen.dart';

enum OduncFilter { all, notReturned }

class OduncIslemleriScreen extends StatefulWidget {
  final ApiService apiService;
  const OduncIslemleriScreen({super.key, required this.apiService});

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
    _searchController.addListener(_filterRecords);
    // Use post-frame callback to prevent blocking UI during navigation
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchOduncKayitlari();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // --- 1. VERİ ÇEKME İŞLEMİ (API GET) ---
  Future<void> _fetchOduncKayitlari() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
      _oduncKayitlari = [];
      _filteredOduncKayitlari = [];
    });

    try {
      // Endpoint: '/odunc' olarak güncellendi.
      final data = await widget.apiService.fetchData('/odunc');
      if (mounted) {
        setState(() {
          _oduncKayitlari = data.cast<Map<String, dynamic>>();
          _isLoading = false;
          _filterRecords();
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Veri çekilirken hata oluştu: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  // --- 2. KAYITLARI FİLTRELEME VE ARAMA ---
  void _filterRecords() {
    String searchTerm = _searchController.text.toLowerCase().trim();

    List<Map<String, dynamic>> tempFilter = _oduncKayitlari.where((kayit) {
      bool matchesFilter = true;

      // İade Edilmedi filtresi: Oalındımı sütun adı kullanıldı.
      if (_currentFilter == OduncFilter.notReturned) {
        matchesFilter =
            kayit['Oalındımı']?.toString().toUpperCase() == 'ALINMADI';
      }

      // Arama terimi filtresi: Oisim ve Osınıf sütun adları kullanıldı.
      bool matchesSearch = false;
      if (searchTerm.isNotEmpty) {
        String isim = kayit['Oisim']?.toString().toLowerCase() ?? '';
        String sinif = kayit['Osınıf']?.toString().toLowerCase() ?? '';
        matchesSearch = isim.contains(searchTerm) || sinif.contains(searchTerm);

        // Okitapid'ye göre arama (numara olarak)
        if (!matchesSearch && int.tryParse(searchTerm) != null) {
          matchesSearch = kayit['Okitapid'] == int.parse(searchTerm);
        }
      } else {
        matchesSearch = true;
      }

      return matchesFilter && matchesSearch;
    }).toList();

    setState(() {
      _filteredOduncKayitlari = tempFilter;
    });
  }

  // --- 3. KAYIT SİLME İŞLEMİ ---
  Future<void> _deleteRecord(dynamic id) async {
    final bool confirm =
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Silme Onayı'),
            content: Text(
              '$id ID\'li ödünç kaydını silmek istediğinizden emin misiniz?',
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
      // Endpoint: '/odunc' olarak güncellendi.
      await widget.apiService.deleteData('/odunc/$id');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$id ID\'li kayıt başarıyla silindi.')),
        );
        _fetchOduncKayitlari();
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
        builder: (context) =>
            AddEditOduncScreen(apiService: widget.apiService, kayit: kayit),
      ),
    );

    if (result == true) {
      _fetchOduncKayitlari();
    }
  }

  // --- 5. İADE İŞLEMİNİ GERÇEKLEŞTİRME ---
  Future<void> _iadeEt(Map<String, dynamic> kayit) async {
    final int id = kayit['id'];

    // Güncellenecek veriyi hazırla: Oalındımı ve Oiadetarih sütun adları kullanıldı.
    final Map<String, dynamic> updatedData = Map.from(kayit);
    updatedData['Oalındımı'] = 'ALINDI'; // ALINDI olarak işaretle
    updatedData['Oiadetarih'] = DateFormat('yyyy-MM-dd').format(DateTime.now());

    try {
      // Endpoint: '/odunc' olarak güncellendi.
      await widget.apiService.updateData('/odunc/$id', updatedData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${kayit['Oisim']} adlı öğrencinin iadesi yapıldı.'),
          ),
        );
        _fetchOduncKayitlari();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('İade hatası: ${e.toString()}')));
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
                  child: Text(
                    _errorMessage,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              ),
            )
          else if (_filteredOduncKayitlari.isEmpty)
            Expanded(
              child: Center(
                child: Text(
                  _searchController.text.isEmpty &&
                          _currentFilter == OduncFilter.all
                      ? 'Henüz hiç ödünç kaydı yok.'
                      : 'Arama/Filtre sonuç vermedi.',
                ),
              ),
            )
          // Liste
          else
            Expanded(
              child: ListView.builder(
                itemCount: _filteredOduncKayitlari.length,
                itemBuilder: (context, index) {
                  final kayit = _filteredOduncKayitlari[index];
                  // SÜTUN ADLARI DOĞRULANDI
                  dynamic id = kayit['id'];
                  String ogrenciIsim =
                      kayit['Oisim']?.toString() ?? 'Bilinmiyor';
                  String ogrenciSinif = kayit['Osınıf']?.toString() ?? '—';
                  dynamic kitapId = kayit['Okitapid'];
                  String kitap = kayit['Okitap']?.toString() ?? 'ID: $kitapId';

                  // Tarih formatlama - Güvenli date parsing
                  String alinmaTarihi = '—';
                  try {
                    if (kayit['Oalınmatarihi'] != null) {
                      String dateStr = kayit['Oalınmatarihi'].toString();
                      if (dateStr.isNotEmpty && dateStr != 'null') {
                        DateTime parsedDate = DateTime.parse(dateStr);
                        alinmaTarihi = DateFormat(
                          'dd.MM.yyyy',
                        ).format(parsedDate);
                      }
                    }
                  } catch (e) {
                    print('Date parsing error for Oalınmatarihi: $e');
                    alinmaTarihi = kayit['Oalınmatarihi']?.toString() ?? '—';
                  }

                  String iadeTarihi = '—';
                  try {
                    if (kayit['Oiadetarih'] != null) {
                      String dateStr = kayit['Oiadetarih'].toString();
                      if (dateStr.toUpperCase() == 'NULL' || dateStr.isEmpty) {
                        iadeTarihi = 'Bekleniyor';
                      } else {
                        DateTime parsedDate = DateTime.parse(dateStr);
                        iadeTarihi = DateFormat(
                          'dd.MM.yyyy',
                        ).format(parsedDate);
                      }
                    } else {
                      iadeTarihi = 'Bekleniyor';
                    }
                  } catch (e) {
                    print('Date parsing error for Oiadetarih: $e');
                    iadeTarihi = 'Bekleniyor';
                  }

                  String alindiMi =
                      kayit['Oalındımı']?.toString().toUpperCase() ?? '—';

                  // İade Edilmediyse İade Et butonu, edildiyse Tamamlandı ikonu
                  Widget actionButton;
                  if (alindiMi == 'ALINMADI') {
                    actionButton = IconButton(
                      icon: const Icon(
                        Icons.check_circle_outline,
                        color: Colors.green,
                      ),
                      tooltip: 'İade Et',
                      onPressed: () => _iadeEt(kayit),
                    );
                  } else {
                    actionButton = const Icon(
                      Icons.done_all,
                      color: Colors.green,
                    );
                  }

                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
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
                                  ? (Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? Colors.green.shade300
                                        : Colors.green.shade800)
                                  : (Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? Colors.red.shade300
                                        : Colors.red.shade800),
                            ),
                          ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          actionButton,
                          IconButton(
                            icon: const Icon(
                              Icons.edit,
                              color: Colors.blueGrey,
                            ),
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
