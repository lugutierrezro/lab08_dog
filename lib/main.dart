import 'package:flutter/material.dart';
import 'application/use_cases/manage_dogs_use_case.dart';
import 'infrastructure/adapters/sqflite_dog_repository.dart';
import 'presentation/screens/dog_list_screen.dart';

void main() {
  // Inicialización de la cadena de dependencias (Arquitectura Hexagonal)
  final repository = SqfliteDogRepository();
  final useCase = ManageDogsUseCase(repository);

  runApp(MyApp(useCase: useCase));
}

class MyApp extends StatelessWidget {
  final ManageDogsUseCase useCase;

  const MyApp({super.key, required this.useCase});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mantenimiento de Canes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blueGrey,
          brightness: Brightness.dark,
          primary: const Color(0xFF2563EB), // Azul corporativo
          secondary: const Color(0xFF475569), // Gris pizarra
          background: const Color(0xFF0F172A), // Azul muy oscuro
          surface: const Color(0xFF1E293B), // Tarjetas
        ),
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Color(0xFF1E293B),
          labelStyle: TextStyle(color: Color(0xFF94A3B8)),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF334155)),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF2563EB), width: 1.5),
          ),
        ),
        textTheme: const TextTheme(
          headlineMedium: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
          titleLarge: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
          bodyLarge: TextStyle(color: Color(0xFF94A3B8)),
        ),
      ),
      home: DogListScreen(useCase: useCase),
    );
  }
}
