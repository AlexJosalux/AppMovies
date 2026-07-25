import 'package:flutter/material.dart';
import 'package:pelilex/main.dart';
import 'package:pelilex/screens/PeliculasScreen.dart';
import 'package:pelilex/screens/BuscadorScreen.dart';
import 'package:pelilex/screens/PerfilScreen.dart';

class DrawerNavigation extends StatefulWidget {
  const DrawerNavigation({super.key});

  @override
  State<DrawerNavigation> createState() => _DrawerNavigationState();
}

class _DrawerNavigationState extends State<DrawerNavigation> {
  int indicePestana = 0;
  String nick = '';
  String correo = '';
  bool cargando = true;

  final List<Widget> pantallas = [
    const PeliculasScreen(),  
    const BuscadorScreen(),    
    const PerfilScreen(),      
  ];

  Future<void> cargarDatosUsuario() async {
    final user = supabase.auth.currentUser;
    if (user != null) {
      final data = await supabase.from('usuarios').select().eq('id', user.id);
      if (data.isNotEmpty) {
        setState(() {
          nick = data[0]['nick'] ?? 'Usuario';
          correo = data[0]['correo'] ?? '';
          cargando = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    cargarDatosUsuario();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color.fromARGB(210, 51, 0, 255), Color.fromARGB(255, 82, 105, 255)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: cargando
                  ? const Center(child: CircularProgressIndicator(color: Colors.white))
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const CircleAvatar(
                          radius: 35,
                          backgroundColor: Colors.white,
                          child: Icon(Icons.person, size: 40, color: Colors.red),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          nick,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          correo,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Inicio'),
              onTap: () {
                Navigator.pop(context);
                setState(() => indicePestana = 0);
              },
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Perfil'),
              onTap: () {
                Navigator.pop(context);
                setState(() => indicePestana = 2);
              },
            ),
            ListTile(
              leading: const Icon(Icons.feedback),
              title: const Text('Enviar sugerencia'),
              onTap: () => Navigator.pop(context),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Salir', style: TextStyle(color: Colors.red)),
              onTap: () async {
                await supabase.auth.signOut();
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context, '/');
              },
            ),
          ],
        ),
      ),
      body: pantallas[indicePestana],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: indicePestana,
        onTap: (valor) => setState(() => indicePestana = valor),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color.fromARGB(255, 67, 54, 244),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.movie), label: 'Películas'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Buscar'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}