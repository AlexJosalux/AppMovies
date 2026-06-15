import 'package:flutter/material.dart';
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

  final List<Widget> pantallas = [
    const PeliculasScreen(),  
    const BuscadorScreen(),    
    const PerfilScreen(),      
  ];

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
              decoration: const BoxDecoration(color: Colors.blue),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(radius: 30, child: Icon(Icons.person, size: 40)),
                  const SizedBox(height: 10),
                  const Text('Tu Nombre', style: TextStyle(color: Colors.white, fontSize: 18)),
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
              leading: const Icon(Icons.feedback),
              title: const Text('Enviar sugerencia'),
              onTap: () => Navigator.pop(context),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Salir', style: TextStyle(color: Colors.red)),
              onTap: () {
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
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.movie), label: 'Películas'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Buscar'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}