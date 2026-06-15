import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:pelilex/screens/DetallesScreen.dart';

class PeliculasScreen extends StatefulWidget {
  const PeliculasScreen({super.key});

  @override
  State<PeliculasScreen> createState() => _PeliculasScreenState();
}

class _PeliculasScreenState extends State<PeliculasScreen> {
  String categoriaSeleccionada = 'Todas';
  List todasLasPeliculas = [];
  List peliculasFiltradas = [];
  bool cargado = false;

  Future<void> cargarPeliculas() async {
    String jsonString = await DefaultAssetBundle.of(context)
        .loadString("assets/data/peliculas3.json");
    
    final decoded = json.decode(jsonString);
    todasLasPeliculas = decoded['peliculas'] ?? [];
    peliculasFiltradas = todasLasPeliculas;
    setState(() {
      cargado = true;
    });
  }

  Set<String> obtenerCategorias() {
    Set<String> categorias = {'Todas'};
    for (var pelicula in todasLasPeliculas) {
      List generos = pelicula['genero'] ?? [];
      for (var genero in generos) {
        categorias.add(genero.toString());
      }
    }
    return categorias;
  }

  void filtrarPeliculas(String categoria) {
    setState(() {
      categoriaSeleccionada = categoria;
      if (categoria == 'Todas') {
        peliculasFiltradas = todasLasPeliculas;
      } else {
        peliculasFiltradas = todasLasPeliculas.where((pelicula) {
          List generos = pelicula['genero'] ?? [];
          return generos.contains(categoria);
        }).toList();
      }
    });
  }

  void perfil(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2B2B2B),
        title: const Text("Perfil"),
        content: const Text("Datos del usuario para actualizar"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cerrar"),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    cargarPeliculas();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141414),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "PELILEX",
          style: TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => perfil(context),
            icon: const Icon(Icons.account_box),
            iconSize: 40,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 20.0, bottom: 10.0, top: 10.0),
            child: Text(
              "Películas en Tendencia",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          if (cargado)
            SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 15),
                children: obtenerCategorias().map((categoria) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: FilterChip(
                      label: Text(categoria),
                      selected: categoriaSeleccionada == categoria,
                      onSelected: (selected) {
                        filtrarPeliculas(categoria);
                      },
                      backgroundColor: const Color(0xFF2B2B2B),
                      selectedColor: Colors.red,
                      labelStyle: TextStyle(
                        color: categoriaSeleccionada == categoria
                            ? Colors.white
                            : Colors.white70,
                      ),
                      side: BorderSide.none,
                    ),
                  );
                }).toList(),
              ),
            ),
          const SizedBox(height: 10),
          Expanded(child: listaPeliculas()),
        ],
      ),
    );
  }

  Widget listaPeliculas() {
    if (!cargado) {
      return const Center(child: CircularProgressIndicator(color: Colors.red));
    }

    if (peliculasFiltradas.isEmpty) {
      return const Center(
        child: Text(
          "No hay películas en esta categoría",
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
      );
    }

    return ListView.builder(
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
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF2B2B2B),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 5,
                  offset: const Offset(0, 3),
                )
              ],
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(15),
                    bottomLeft: Radius.circular(15),
                  ),
                  child: Image.network(
                    item['imagen'] ?? '',
                    width: 110,
                    height: 150,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 110,
                        height: 150,
                        color: Colors.grey[800],
                        child: const Icon(Icons.movie, size: 40, color: Colors.white54),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['titulo'] ?? 'Sin título',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item['descripcion'] ?? 'Sin descripción',
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 16),
                          const SizedBox(width: 5),
                          Text("${item['valoracion'] ?? 'N/A'}"),
                          const SizedBox(width: 15),
                          Text(
                            "${item['anio'] ?? ''}",
                            style: const TextStyle(color: Colors.white70, fontSize: 13),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
                const SizedBox(width: 10),
              ],
            ),
          ),
        );
      },
    );
  }
}