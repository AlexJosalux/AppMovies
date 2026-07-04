import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

class Reproductorscreen extends StatefulWidget {
  const Reproductorscreen({super.key});

  @override
  State<Reproductorscreen> createState() => _ReproductorscreenState();
}

class _ReproductorscreenState extends State<Reproductorscreen> {
  late VideoPlayerController _controller;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(
      Uri.parse('https://rdfxfvdxkpwcehojgngp.supabase.co/storage/v1/object/public/videos/El%20origen.mp4'),
    )..initialize().then((_) {
      setState(() {});
      _controller.play();
      _isPlaying = true;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('El Origen', style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: Center(
        child: _controller.value.isInitialized
            ? AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    VideoPlayer(_controller),
                    // Controles superpuestos
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withOpacity(0.8),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // Barra de progreso
                          VideoProgressIndicator(
                            _controller,
                            allowScrubbing: true,
                            colors: const VideoProgressColors(
                              playedColor: Colors.red,
                              bufferedColor: Colors.grey,
                              backgroundColor: Colors.white24,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                          ),
                          const SizedBox(height: 20),
                          // Botones de control
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              // Retroceder 10 segundos
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    final position = _controller.value.position;
                                    final rewind = position - const Duration(seconds: 10);
                                    _controller.seekTo(rewind < Duration.zero ? Duration.zero : rewind);
                                  });
                                },
                                icon: const Icon(Icons.replay_10, color: Colors.white, size: 30),
                              ),
                              // Play/Pause
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    if (_isPlaying) {
                                      _controller.pause();
                                    } else {
                                      _controller.play();
                                    }
                                    _isPlaying = !_isPlaying;
                                  });
                                },
                                icon: Icon(
                                  _isPlaying ? Icons.pause_circle_outline : Icons.play_circle_outline,
                                  color: Colors.white,
                                  size: 50,
                                ),
                              ),
                              // Adelantar 10 segundos
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    final position = _controller.value.position;
                                    final forward = position + const Duration(seconds: 10);
                                    final duration = _controller.value.duration;
                                    _controller.seekTo(forward > duration ? duration : forward);
                                  });
                                },
                                icon: const Icon(Icons.forward_10, color: Colors.white, size: 30),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            : const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.red),
                  SizedBox(height: 20),
                  Text(
                    'Cargando video...',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
      ),
    );
  }
}