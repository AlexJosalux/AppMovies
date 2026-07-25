import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:pelilex/screens/DetallesScreen.dart';

class BuscadorScreen extends StatefulWidget {
  const BuscadorScreen({super.key});

  @override
  State<BuscadorScreen> createState() => _BuscadorScreenState();
}

class _BuscadorScreenState extends State<BuscadorScreen> {
  final TextEditingController _searchController = TextEditingController();
  List todasLasPeliculas = [];
  List peliculasFiltradas = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarPeliculas();
  }

  Future<void> _cargarPeliculas() async {
    try {
      String jsonString = await DefaultAssetBundle.of(context)
          .loadString("assets/data/peliculas3.json");
      final decoded = json.decode(jsonString);
      final lista = decoded['peliculas'] ?? [];
      
      setState(() {
        todasLasPeliculas = lista;
        peliculasFiltradas = lista;
        cargando = false;
      });
    } catch (e) {
      setState(() => cargando = false);
    }
  }

  void _buscar(String query) {
    setState(() {
      if (query.isEmpty) {
        peliculasFiltradas = todasLasPeliculas;
      } else {
        peliculasFiltradas = todasLasPeliculas.where((pelicula) {
          final titulo = (pelicula['titulo'] ?? '').toLowerCase();
          final descripcion = (pelicula['descripcion'] ?? '').toLowerCase();
          final busqueda = query.toLowerCase();
          return titulo.contains(busqueda) || descripcion.contains(busqueda);
        }).toList();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141414),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Buscar',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: _buscar,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              decoration: InputDecoration(
                hintText: 'Buscar películas...',
                hintStyle: TextStyle(color: Colors.white54),
                prefixIcon: const Icon(Icons.search, color: Colors.red),
                filled: true,
                fillColor: const Color(0xFF2B2B2B),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Colors.red, width: 2),
                ),
              ),
            ),
          ),
          Expanded(
            child: cargando
                ? const Center(child: CircularProgressIndicator(color: Colors.red))
                : peliculasFiltradas.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 80,
                              color: Colors.white54,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No se encontraron películas',
                              style: TextStyle(color: Colors.white54, fontSize: 16),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: peliculasFiltradas.length,
                        itemBuilder: (context, index) {
                          final item = peliculasFiltradas[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => DetallesScreen(pelicula: item),
                                ),
                              );
                            },
                            child: Container(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2B2B2B),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      item['imagen'] ?? '',
                                      width: 80,
                                      height: 120,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Container(
                                          width: 80,
                                          height: 120,
                                          color: Colors.grey[800],
                                          child: const Icon(Icons.movie, color: Colors.white54),
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item['titulo'] ?? 'Sin título',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            const Icon(Icons.star, color: Colors.amber, size: 16),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${item['valoracion'] ?? 'N/A'}/10',
                                              style: const TextStyle(color: Colors.white70),
                                            ),
                                            const SizedBox(width: 16),
                                            Text(
                                              '${item['anio'] ?? ''}',
                                              style: TextStyle(color: Colors.white54),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}