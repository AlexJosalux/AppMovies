import 'package:flutter/material.dart';
import 'package:pelilex/main.dart';
import 'package:pelilex/screens/RegisterScreen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BienvenidaScreen extends StatelessWidget {
  const BienvenidaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141414),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.network(
              'https://i.postimg.cc/1RYz7hcH/fondope.jpg',
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const Center(child: CircularProgressIndicator(color: Colors.blue));
              },
              errorBuilder: (context, error, stackTrace) {
                return Container(color: const Color(0xFF141414));
              },
            ),
          ),
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.75)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const SizedBox(height: 20),
                const Text("Iniciar sesión", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Colors.white)),
                const SizedBox(height: 10),
                const Text("Bienvenido de nuevo a Pelilex", style: TextStyle(fontSize: 16, color: Colors.white70)),
                const SizedBox(height: 40),
                _usuario(),
                const SizedBox(height: 20),
                _password(),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: FilledButton.icon(
                    onPressed: () => _login(context, correoLogin, passwordLogin),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 17, 0, 255),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    label: const Text("Iniciar sesión", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                    icon: const Icon(Icons.login, size: 28, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 20),
                TextButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RegisterScreen())),
                  child: const Text("¿No tienes una cuenta? Regístrate aquí", style: TextStyle(color: Colors.blue, fontSize: 16, fontWeight: FontWeight.w500)),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _usuario() {
    return TextField(
      controller: correoLogin,
      style: const TextStyle(fontSize: 18, color: Colors.white),
      keyboardType: TextInputType.emailAddress,
      decoration: InputDecoration(
        filled: true, fillColor: Colors.grey[850],
        prefixIcon: const Icon(Icons.person_outline, color: Colors.white70),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.red, width: 2)),
        labelText: "Ingrese su correo", labelStyle: const TextStyle(color: Colors.white70, fontSize: 15),
      ),
    );
  }

  Widget _password() {
    return TextField(
      controller: passwordLogin,
      obscureText: true,
      style: const TextStyle(fontSize: 18, color: Colors.white),
      decoration: InputDecoration(
        filled: true, fillColor: Colors.grey[850],
        prefixIcon: const Icon(Icons.lock_outline, color: Colors.white70),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.red, width: 2)),
        labelText: "Ingrese su contraseña", labelStyle: const TextStyle(color: Colors.white70, fontSize: 15),
      ),
    );
  }
}

TextEditingController correoLogin = TextEditingController();
TextEditingController passwordLogin = TextEditingController();

Future<void> _login(context, correo, contrasenia) async {
  try {
    final AuthResponse res = await supabase.auth.signInWithPassword(
      email: correo.text.trim(),
      password: contrasenia.text.trim(),
    );
    
    if (res.user != null) {
      Navigator.pushNamedAndRemoveUntil(context, '/drawer', (route) => false);
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Correo o contraseña incorrectos"), backgroundColor: Colors.red),
    );
  }
}