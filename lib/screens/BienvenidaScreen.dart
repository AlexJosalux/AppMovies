import 'package:flutter/material.dart';
import 'package:pelilex/main.dart';
import 'package:pelilex/screens/RegisterScreen.dart';
import 'package:pelilex/navigations/DrawerNavigator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BienvenidaScreen extends StatelessWidget {
  const BienvenidaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141414),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15.0),
                child: Image.asset(
                  "assets/images/logope.png",
                  height: 200,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 180,
                      width: double.infinity,
                      color: Colors.red[900],
                      child: const Icon(Icons.movie, size: 80, color: Colors.white),
                    );
                  },
                ),
              ),
            ),
          
            const SizedBox(height: 30),
            const Text(
              "Iniciar sesión",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 20),
            usuario(),
            const SizedBox(height: 20),
            password(),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: FilledButton.icon(
                onPressed: () {
                  login(context, correoLogin, passwordLogin);
                },
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.red[700],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                label: const Text(
                  "Iniciar sesión",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                icon: const Icon(Icons.account_box, size: 30),
              ),
            ),
            const SizedBox(height: 15),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const RegisterScreen()),
                );
              },
              child: const Text(
                "¿No tienes una cuenta? Regístrate aquí",
                style: TextStyle(color: Colors.red, fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

TextEditingController correoLogin = TextEditingController();
TextEditingController passwordLogin = TextEditingController();

Widget usuario() {
  return TextField(
    controller: correoLogin,
    style: const TextStyle(fontSize: 18, color: Colors.white),
    keyboardType: TextInputType.emailAddress,
    decoration: InputDecoration(
      filled: true,
      fillColor: Colors.grey[800],
      prefixIcon: const Icon(Icons.person_outline, color: Colors.white),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
      labelText: "Ingrese su correo",
      labelStyle: const TextStyle(color: Colors.white, fontSize: 15),
    ),
  );
}

Widget password() {
  return TextField(
    controller: passwordLogin,
    obscureText: true,
    style: const TextStyle(fontSize: 18, color: Colors.white),
    decoration: InputDecoration(
      filled: true,
      fillColor: Colors.grey[800],
      prefixIcon: const Icon(Icons.lock_outline, color: Colors.white),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
      labelText: "Ingrese su contraseña",
      labelStyle: const TextStyle(color: Colors.white, fontSize: 15),
    ),
  );
}

Future<void> login(context, correo, contrasenia) async {
  try {
    final AuthResponse res = await supabase.auth.signInWithPassword(
      email: correo.text,
      password: contrasenia.text,
    );
    final Session? session = res.session;
    final User? user = res.user;

    Navigator.pushNamed(context, '/drawer');
  } catch (e) {
    print(e);
  }
}