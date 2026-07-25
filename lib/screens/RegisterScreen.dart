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
        backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.red), onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Crear cuenta", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Colors.white)),
              const SizedBox(height: 40),
              _nik(), const SizedBox(height: 20),
              _correo(), const SizedBox(height: 20),
              _edad(context), const SizedBox(height: 20),
              _password(), const SizedBox(height: 20),
              SizedBox(
                width: double.infinity, height: 55,
                child: FilledButton.icon(
                  onPressed: () => _registro(context),
                  style: FilledButton.styleFrom(backgroundColor: Colors.red[700], shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  label: const Text("Registrarse", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                  icon: const Icon(Icons.person_add_alt_1, size: 28, color: Colors.white),
                ),
              ),
              const SizedBox(height: 15),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("¿Ya tienes una cuenta? Inicia sesión", style: TextStyle(color: Colors.red, fontSize: 16)),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _nik() => TextField(controller: nikController, style: const TextStyle(fontSize: 18, color: Colors.white), decoration: _inputDecoration("Ingrese su Nick", Icons.badge_outlined));
  Widget _correo() => TextField(controller: correoController, keyboardType: TextInputType.emailAddress, style: const TextStyle(fontSize: 18, color: Colors.white), decoration: _inputDecoration("Ingrese su correo", Icons.email_outlined));
  
  Widget _password() => TextField(controller: passwordController, obscureText: true, style: const TextStyle(fontSize: 18, color: Colors.white), decoration: _inputDecoration("Cree una contraseña", Icons.lock_outline));

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      filled: true, fillColor: Colors.grey[850],
      prefixIcon: Icon(icon, color: Colors.white54),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.red, width: 2)),
      labelText: label, labelStyle: const TextStyle(color: Colors.white54),
    );
  }

  Widget _edad(BuildContext context) {
    return TextField(
      controller: anioController, readOnly: true,
      onTap: () async {
        DateTime? fecha = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(1900), lastDate: DateTime.now());
        if (fecha != null) anioController.text = "${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}";
      },
      style: const TextStyle(fontSize: 18, color: Colors.white),
      decoration: _inputDecoration("Fecha de nacimiento", Icons.calendar_today_outlined),
    );
  }
}

TextEditingController nikController = TextEditingController();
TextEditingController correoController = TextEditingController();
TextEditingController anioController = TextEditingController();
TextEditingController passwordController = TextEditingController();

Future<void> _registro(context) async {
  if (nikController.text.trim().isEmpty) return _showMsg(context, "El Nick es obligatorio");
  if (!correoController.text.contains('@')) return _showMsg(context, "Correo inválido");
  if (anioController.text.isEmpty) return _showMsg(context, "Selecciona tu fecha de nacimiento");
  if (passwordController.text.length < 6) return _showMsg(context, "Contraseña mínima 6 caracteres");

  try {
    final res = await supabase.auth.signUp(email: correoController.text.trim(), password: passwordController.text.trim());
    if (res.user != null) {
      await supabase.from('usuarios').insert({
        'id': res.user!.id,
        'nick': nikController.text.trim(),
        'correo': correoController.text.trim(),
        'fecha_nacimiento': anioController.text.trim(),
      });
      _showMsg(context, "Registro exitoso. ¡Inicia sesión!", Colors.green);
      Navigator.pop(context);
    }
  } catch (e) {
    String msg = e.toString().contains("User already registered") ? "Este correo ya está registrado" : "Error al registrar";
    _showMsg(context, msg);
  }
}

void _showMsg(context, String msg, [Color color = Colors.red]) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
}