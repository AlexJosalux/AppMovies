import 'package:flutter/material.dart';
import 'package:pelilex/screens/Reproductorscreen.dart';
import 'package:pelilex/screens/Trailerscreen.dart';

class DetallesScreen extends StatelessWidget {
  final Map pelicula;
  const DetallesScreen({super.key, required this.pelicula});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141414),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(pelicula['titulo'] ?? 'Detalle', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Image.network(pelicula['imagen'] ?? '', width: double.infinity, height: 250, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(height: 250, color: Colors.grey[800], child: const Icon(Icons.movie, size: 80, color: Colors.white54))),
                Container(height: 250, decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withOpacity(0.8)]))),
                Positioned(
                  bottom: 20, left: 20, right: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(pelicula['titulo'] ?? 'Sin título', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.red[700], borderRadius: BorderRadius.circular(4)), child: const Text('HD', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
                          const SizedBox(width: 10),
                          Text('${pelicula['anio'] ?? 'N/A'}', style: const TextStyle(color: Colors.white70)),
                          const SizedBox(width: 15),
                          const Icon(Icons.star, color: Colors.amber, size: 18),
                          const SizedBox(width: 5),
                          Text('${pelicula['valoracion'] ?? 'N/A'}/10', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            final videoUrl = pelicula['video_url'] ?? '';
                            if (videoUrl.isNotEmpty) {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => Reproductorscreen(videoUrl: videoUrl)));
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Video no disponible'), backgroundColor: Colors.orange));
                            }
                          },
                          icon: const Icon(Icons.play_arrow, size: 28),
                          label: const Text('Ver Película', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.red[700], foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            final trailerUrl = pelicula['trailer_url'] ?? '';
                            if (trailerUrl.isNotEmpty) {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => Trailerscreen(videoUrl: trailerUrl)));
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tráiler no disponible'), backgroundColor: Colors.orange));
                            }
                          },
                          icon: const Icon(Icons.movie, size: 24),
                          label: const Text('Ver Tráiler', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[800], foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  const Text('Sinopsis', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 10),
                  Text(pelicula['descripcion'] ?? 'Sin descripción', style: TextStyle(fontSize: 15, color: Colors.white70, height: 1.5)),
                  const SizedBox(height: 25),
                  const Text('Director', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 10),
                  Text(pelicula['director'] ?? 'Desconocido', style: TextStyle(fontSize: 16, color: Colors.white70)),
                  const SizedBox(height: 25),
                  const Text('Género', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8, runSpacing: 8,
                    children: (pelicula['genero'] as List?)?.map((genero) => Chip(label: Text(genero.toString(), style: const TextStyle(color: Colors.white, fontSize: 13)), backgroundColor: const Color(0xFF2B2B2B), side: BorderSide.none)).toList() ?? [],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}