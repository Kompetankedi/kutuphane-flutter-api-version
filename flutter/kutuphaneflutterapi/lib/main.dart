// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'main_screen.dart'; // Ana Ekran
import 'api_service.dart'; // API Servisi
import 'theme_provider.dart'; // Tema Provider (Bu dosyayı da eklemeyi unutmayın)

void main() async {
  // Widget'ların başlatılmasını bekler (SharedPreferences için gerekli)
  WidgetsFlutterBinding.ensureInitialized();

  // ApiService'i tek bir kez başlat
  final apiService = ApiService();

  // Tema ayarını yüklemek için ThemeProvider'ı başlat
  final themeProvider = ThemeProvider();
  await themeProvider.loadThemeMode(); // Ayarları yükle

  runApp(
    ChangeNotifierProvider(
      create: (context) => themeProvider,
      child: MyApp(apiService: apiService), // ApiService'i MyApp'e ilet
    ),
  );
}

class MyApp extends StatelessWidget {
  final ApiService apiService; // ApiService'i constructor ile al
  const MyApp({super.key, required this.apiService});

  @override
  Widget build(BuildContext context) {
    // ThemeProvider'ı dinle
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'Kütüphane Yönetim',
      debugShowCheckedModeBanner: false,
      themeMode: themeProvider.themeMode, // Tema modunu uygula
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueGrey),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blueGrey,
            brightness: Brightness.dark
        ),
        useMaterial3: true,
      ),
      // MainScreen'e ApiService'i geçir
      home: MainScreen(apiService: apiService),
    );
  }
}