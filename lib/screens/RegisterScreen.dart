import 'package:flutter/material.dart';
import 'package:pelilex/main.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141414),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.red),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                "Crear cuenta",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 40),
              nik(),
              const SizedBox(height: 20),
              correo(),
              const SizedBox(height: 20),
              edad(context),
              const SizedBox(height: 20),
              password(),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: FilledButton.icon(
                  onPressed: () {
                    registro(context);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.red[700],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  label: const Text(
                    "Registrarse",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  icon: const Icon(Icons.person_add_alt_1, size: 28),
                ),
              ),
              const SizedBox(height: 15),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text(
                  "¿Ya tienes una cuenta? Inicia sesión",
                  style: TextStyle(color: Colors.red, fontSize: 16),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

TextEditingController nikController = TextEditingController();
TextEditingController correoController = TextEditingController();
final TextEditingController anioController = TextEditingController();
TextEditingController passwordController = TextEditingController();

Widget nik() {
  return TextField(
    controller: nikController,
    style: const TextStyle(fontSize: 18, color: Colors.white),
    decoration: InputDecoration(
      filled: true,
      fillColor: Colors.grey[850],
      prefixIcon: const Icon(Icons.badge_outlined, color: Colors.white54),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
      labelText: "Ingrese su Nick",
      labelStyle: const TextStyle(color: Colors.white54),
    ),
  );
}

Widget correo() {
  return TextField(
    controller: correoController,
    style: const TextStyle(fontSize: 18, color: Colors.white),
    keyboardType: TextInputType.emailAddress,
    decoration: InputDecoration(
      filled: true,
      fillColor: Colors.grey[850],
      prefixIcon: const Icon(Icons.email_outlined, color: Colors.white54),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
      labelText: "Ingrese su correo",
      labelStyle: const TextStyle(color: Colors.white54),
    ),
  );
}

Widget edad(BuildContext context) {
  return TextField(
    controller: anioController,
    readOnly: true,
    onTap: () async {
      DateTime? fechaSeleccionada = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(1900),
        lastDate: DateTime.now(),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.dark(
                primary: Colors.red,
                onPrimary: Colors.white,
                surface: Color(0xFF2B2B2B),
                onSurface: Colors.white,
              ),
            ),
            child: child!,
          );
        },
      );
      if (fechaSeleccionada != null) {
        String dia = fechaSeleccionada.day.toString().padLeft(2, '0');
        String mes = fechaSeleccionada.month.toString().padLeft(2, '0');
        String anio = fechaSeleccionada.year.toString();
        anioController.text = "$dia/$mes/$anio";
      }
    },
    style: const TextStyle(fontSize: 18, color: Colors.white),
    decoration: InputDecoration(
      filled: true,
      fillColor: Colors.grey[800],
      prefixIcon: const Icon(Icons.calendar_today_outlined, color: Colors.white),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
      labelText: "Fecha de nacimiento",
      labelStyle: const TextStyle(color: Colors.white, fontSize: 15),
    ),
  );
}

Widget password() {
  return TextField(
    controller: passwordController,
    obscureText: true,
    style: const TextStyle(fontSize: 18, color: Colors.white),
    decoration: InputDecoration(
      filled: true,
      fillColor: Colors.grey[850],
      prefixIcon: const Icon(Icons.lock_outline, color: Colors.white54),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red, width: 2),
      ),
      labelText: "Cree una contraseña",
      labelStyle: const TextStyle(color: Colors.white54),
    ),
  );
}

Future<void> registro(context) async {
  try {
    final AuthResponse res = await supabase.auth.signUp(
      email: correoController.text,
      password: passwordController.text,
    );
    final Session? session = res.session;
    final User? user = res.user;

    if (user != null) {
      // Guardar datos adicionales en tabla 'usuarios'
      await supabase.from('usuarios').insert({
        'id': user.id,
        'nick': nikController.text,
        'correo': correoController.text,
        'fecha_nacimiento': anioController.text,
      });

      // Redirigir a Login después de registrarse
      Navigator.pushNamed(context, '/');
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Error: ${e.toString()}"),
        backgroundColor: Colors.red,
      ),
    );
  }
}