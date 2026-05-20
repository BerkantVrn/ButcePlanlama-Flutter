import 'package:flutter/material.dart';
import 'screens/ana_ekran.dart'; // Ana ekranı buradan alıyoruz

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bütçe Asistanı',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00C897), // Ana Yeşil Tema
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7FA), // Açık Gri Arka Plan
        fontFamily: 'Roboto',
      ),
      home: const AnaEkran(), // Direkt AnaEkran'a yönlendiriyoruz
    );
  }
}
