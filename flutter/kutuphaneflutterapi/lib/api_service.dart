// lib/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Varsayılan API Bağlantı Bilgileri (Eğer Kayıt Yoksa Kullanılır)
  final String _defaultIp =
      '192.168.1.10'; // API'nizin çalıştığı sunucu IP'sini buraya yazın
  final String _defaultPort = '5000'; // Node.js API'nizin portu

  // Mevcut Ayarları Tutmak İçin (UI'da Göstermek veya bağlantı kurmak için)
  String _currentIp = '192.168.1.10';
  String _currentPort = '5000';

  String get currentIp => _currentIp;
  String get currentPort => _currentPort;

  String get _baseUrl => 'http://$_currentIp:$_currentPort/api';

  // Servis yapıcı (constructor)
  ApiService() {
    _loadSettings();
  }

  // Ayarları yükler (SharedPreferences'tan)
  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _currentIp = prefs.getString('server_ip') ?? _defaultIp;
    _currentPort = prefs.getString('server_port') ?? _defaultPort;
  }

  // Ayarları kaydeder (SharedPreferences'a)
  Future<void> saveSettings(String ip, String port) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('server_ip', ip);
    await prefs.setString('server_port', port);
    // Mevcut değişkenleri güncelle
    _currentIp = ip;
    _currentPort = port;
  }

  // Test sunucu bağlantısı
  Future<bool> testConnection() async {
    await _loadSettings();
    final url = '$_baseUrl/test';
    try {
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // GET (Okuma) Metodu
  // Örnek: endpoint = '/trroman' veya '/odunc'
  Future<List<Map<String, dynamic>>> fetchData(String endpoint) async {
    await _loadSettings();
    final url = '$_baseUrl$endpoint';
    try {
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        // UTF-8 kodlamasını kullanarak JSON'ı çöz
        final String decodedBody = utf8.decode(response.bodyBytes);
        final List<dynamic> jsonList = json.decode(decodedBody);

        // List<Map<String, dynamic>> formatına dönüştür
        return jsonList.cast<Map<String, dynamic>>();
      } else {
        throw Exception(
          'Veri çekme hatası: Sunucu ${response.statusCode} döndürdü. Detay: ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('API GET isteği başarısız: $e');
    }
  }

  // POST (Ekleme) Metodu
  // Örnek: endpoint = '/trroman', data = {...}
  Future<String> postData(String endpoint, Map<String, dynamic> data) async {
    await _loadSettings();
    final url = '$_baseUrl$endpoint';
    try {
      final response = await http
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(data),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response.body; // Başarılı mesajı döndürür
      } else {
        throw Exception(
          'Kayıt ekleme hatası: Sunucu ${response.statusCode} döndürdü. Detay: ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('API POST isteği başarısız: $e');
    }
  }

  // PUT (Güncelleme) Metodu
  // Örnek: endpoint = '/odunc/1', data = {...}
  Future<String> updateData(String endpoint, Map<String, dynamic> data) async {
    await _loadSettings();
    final url = '$_baseUrl$endpoint';
    try {
      final response = await http
          .put(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(data),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response.body; // Başarılı mesajı döndürür
      } else {
        throw Exception(
          'Kayıt güncelleme hatası: Sunucu ${response.statusCode} döndürdü. Detay: ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('API PUT isteği başarısız: $e');
    }
  }

  // DELETE (Silme) Metodu
  // Örnek: endpoint = '/trroman/1'
  Future<String> deleteData(String endpoint) async {
    await _loadSettings();
    final url = '$_baseUrl$endpoint';
    try {
      final response = await http
          .delete(Uri.parse(url))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response.body;
      } else {
        throw Exception(
          'Kayıt silme hatası: Sunucu ${response.statusCode} döndürdü. Detay: ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('API DELETE isteği başarısız: $e');
    }
  }
}
