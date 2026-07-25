import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:pelilex/main.dart';
import 'package:pelilex/screens/DetallesScreen.dart';
import 'package:pelilex/screens/PerfilScreen.dart';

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
  
  String? _fotoUrl;
  String? _nickUsuario;

  @override
  void initState() {
    super.initState();
    cargarPeliculas();
    _cargarFotoPerfil();
  }

  Future<void> _cargarFotoPerfil() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final response = await supabase
          .from('usuarios')
          .select('foto, nick')
          .eq('id', user.id)
          .maybeSingle();

      if (response != null && mounted) {
        setState(() {
          _fotoUrl = response['foto'] as String?;
          _nickUsuario = response['nick'] as String?;
        });
      }
    } catch (e) {
      print('Error al cargar foto: $e');
    }
  }

  Future<void> cargarPeliculas() async {
    String jsonString = await DefaultAssetBundle.of(context).loadString("assets/data/peliculas3.json");
    final decoded = json.decode(jsonString);
    setState(() {
      todasLasPeliculas = decoded['peliculas'] ?? [];
      peliculasFiltradas = todasLasPeliculas;
      cargado = true;
    });
  }

  Set<String> obtenerCategorias() {
    Set<String> categorias = {'Todas'};
    for (var pelicula in todasLasPeliculas) {
      List generos = pelicula['genero'] ?? [];
      for (var genero in generos) categorias.add(genero.toString());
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

  Future<void> _irAPerfil() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PerfilScreen()),
    );
    if (mounted) {
      _cargarFotoPerfil();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141414),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "PELILEX PREMIUM",
          style: TextStyle(color: Color.fromARGB(255, 244, 231, 54), fontWeight: FontWeight.bold, letterSpacing: 2),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: GestureDetector(
              onTap: _irAPerfil,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_nickUsuario != null && _nickUsuario!.isNotEmpty)
                    Text(
                      _nickUsuario!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  if (_nickUsuario != null && _nickUsuario!.isNotEmpty)
                    const SizedBox(width: 8),
                  // Foto de perfil
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: const Color.fromARGB(255, 1, 35, 255),
                    backgroundImage: (_fotoUrl != null && _fotoUrl!.isNotEmpty)
                        ? NetworkImage(_fotoUrl!)
                        : null,
                    child: (_fotoUrl == null || _fotoUrl!.isEmpty)
                        ? const Icon(Icons.person, color: Colors.white, size: 20)
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 20.0, bottom: 10.0, top: 10.0),
            child: Text(
              "Categorías",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
          if (cargado)
            SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 15),
                children: obtenerCategorias().map((categoria) {
                  final esSeleccionada = categoriaSeleccionada == categoria;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: FilterChip(
                      label: Text(categoria),
                      selected: esSeleccionada,
                      onSelected: (_) => filtrarPeliculas(categoria),
                      backgroundColor: const Color(0xFF2B2B2B),
                      selectedColor: const Color.fromARGB(255, 43, 0, 255),
                      labelStyle: TextStyle(
                        color: esSeleccionada ? Colors.white : Colors.white70,
                        fontWeight: esSeleccionada ? FontWeight.bold : FontWeight.normal,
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
    if (!cargado) return const Center(child: CircularProgressIndicator(color: Colors.red));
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
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => DetallesScreen(pelicula: item)),
          ),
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
                    errorBuilder: (_, __, ___) => Container(
                      width: 110,
                      height: 150,
                      color: Colors.grey[800],
                      child: const Icon(Icons.movie, size: 40, color: Colors.white54),
                    ),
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
                          Text(
                            "${item['valoracion'] ?? 'N/A'}",
                            style: const TextStyle(color: Colors.white),
                          ),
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
              ],
            ),
          ),
        );
      },
    );
  }
}