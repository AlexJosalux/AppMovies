import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pelilex/screens/BienvenidaScreen.dart';
import 'package:pelilex/screens/RegisterScreen.dart';
import 'package:pelilex/navigations/DrawerNavigator.dart';

void main() {
  runApp(const Pelilex());
}

class Pelilex extends StatelessWidget {
  const Pelilex({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pelilex',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF141414),
        colorScheme: const ColorScheme.dark(primary: Colors.red),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const BienvenidaScreen(),        // Login
        '/register': (context) => const RegisterScreen(),  // Registro
        '/drawer': (context) => const DrawerNavigation(),  // Shell principal
      },
    );
  }
}