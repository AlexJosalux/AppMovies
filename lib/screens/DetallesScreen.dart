import 'package:flutter/material.dart';
import 'package:pelilex/screens/Reproductorscreen.dart';

class DetallesScreen extends StatelessWidget {
  final Map pelicula;

  const DetallesScreen({super.key, required this.pelicula});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(pelicula['titulo'] ?? 'Detalle'),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Image.network(
              pelicula['imagen'] ?? '',
              width: double.infinity,
              height: 250,
              fit: BoxFit.cover,
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pelicula['titulo'] ?? 'Sin título',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text('Año: ${pelicula['anio'] ?? 'N/A'}'),
                  const SizedBox(height: 5),
                  Text('Valoración: ${pelicula['valoracion'] ?? 'N/A'}/10'),
                  const SizedBox(height: 5),
                  Text('Director: ${pelicula['director'] ?? 'Desconocido'}'),
                  const SizedBox(height: 5),
                  Text('Género: ${(pelicula['genero'] as List?)?.join(', ') ?? 'N/A'}'),
                  const SizedBox(height: 15),
                  const Text(
                    'Descripcion',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    pelicula['descripcion'] ?? 'Sin descripcion',
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 25),

                  // Botón Ver Trailer
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const Reproductorscreen()),
                        );
                      },
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Ver Trailer'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const Reproductorscreen()),
                        );
                      },
                      icon: const Icon(Icons.movie),
                      label: const Text('Ver Pelicula'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[800],
                        foregroundColor: Colors.white,
                      ),
                    ),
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