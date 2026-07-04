import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pelilex/screens/BienvenidaScreen.dart';
import 'package:pelilex/screens/RegisterScreen.dart';
import 'package:pelilex/navigations/DrawerNavigator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Supabase.initialize(
    url: 'https://rdfxfvdxkpwcehojgngp.supabase.co',
    publishableKey: 'sb_publishable_udwpvL6CzicjZYtLjIDs6Q_6Kj4vBGx',
  );

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  
  runApp(const Pelilex());
}

// Get a reference your Supabase client
final supabase = Supabase.instance.client;

class Pelilex extends StatelessWidget {
  const Pelilex({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pelilex',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF141414),
        colorScheme: const ColorScheme.dark(primary: Colors.red),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const BienvenidaScreen(),
        '/register': (context) => const RegisterScreen(),
        '/drawer': (context) => const DrawerNavigation(),
      },
    );
  }
}