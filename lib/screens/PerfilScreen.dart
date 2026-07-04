import 'package:flutter/material.dart';
import 'package:pelilex/main.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  String nick = '';
  String correo = '';
  String fechaNacimiento = '';
  bool cargado = false;

  Future<void> cargarDatos() async {
    final user = supabase.auth.currentUser;
    if (user != null) {
      final data = await supabase.from('usuarios').select().eq('id', user.id);
      if (data.isNotEmpty) {
        setState(() {
          nick = data[0]['nick'] ?? 'Sin nick';
          correo = data[0]['correo'] ?? 'Sin correo';
          fechaNacimiento = data[0]['fecha_nacimiento'] ?? 'Sin fecha';
          cargado = true;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    cargarDatos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141414),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Perfil'),
      ),
      body: !cargado
          ? const Center(child: CircularProgressIndicator(color: Colors.red))
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.red,
                    child: Icon(Icons.person, size: 50, color: Colors.white),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    nick,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    correo,
                    style: const TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Nacimiento: $fechaNacimiento',
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  const SizedBox(height: 40),
                  ListTile(
                    leading: const Icon(Icons.feedback, color: Colors.white),
                    title: const Text('Enviar sugerencia', style: TextStyle(color: Colors.white)),
                    onTap: () {},
                  ),
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.red),
                    title: const Text('Cerrar sesión', style: TextStyle(color: Colors.red)),
                    onTap: () async {
                      await supabase.auth.signOut();
                      Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
                    },
                  ),
                ],
              ),
            ),
    );
  }
}