// test/widget_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Gerekli import'lar
import 'package:kutuphaneflutterapi/main.dart';
import 'package:kutuphaneflutterapi/api_service.dart';

void main() {
  testWidgets('Initial screen renders MainScreen', (WidgetTester tester) async {
    // 1. Gerekli bağımsız değişkeni (apiService) sağlamak için sahte bir örnek oluşturun.
    final ApiService mockApiService = ApiService();

    // 2. Uygulamamızı API servisi ile birlikte yükleyin.
    await tester.pumpWidget(MyApp(apiService: mockApiService));

    // MainScreen'in yüklendiğini kontrol edin.
    // MainScreen'in AppBar başlığı 'Kütüphane Yönetim Sistemi' olmalıdır.
    expect(find.text('Kütüphane Yönetim Sistemi'), findsOneWidget);

    // Menüdeki bir öğenin görünür olduğunu kontrol edin
    expect(find.text('Ödünç İşlemleri'), findsOneWidget);
  });
}