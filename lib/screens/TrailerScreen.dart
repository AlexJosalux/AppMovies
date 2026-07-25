import 'dart:async'; 
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

class Trailerscreen extends StatefulWidget {
  final String videoUrl;

  const Trailerscreen({super.key, required this.videoUrl});

  @override
  State<Trailerscreen> createState() => _TrailerscreenState();
}

class _TrailerscreenState extends State<Trailerscreen> {
  late VideoPlayerController _controller;
  bool _isError = false;
  bool _isLoaded = false;
  

  bool _showControls = true;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    _inicializarVideo();
  }

  void _inicializarVideo() async {
    try {
      print('🎬 Cargando tráiler desde: ${widget.videoUrl}');
      
      _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
      await _controller.initialize();
      
      if (mounted) {
        setState(() {
          _isLoaded = true;
          _showControls = true;
        });
        _controller.play();
        _startHideTimer(); 
      }
    } catch (e) {
      print('❌ Error al cargar el video: $e');
      if (mounted) {
        setState(() => _isError = true);
      }
    }
  }
  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && _showControls) {
        setState(() {
          _showControls = false;
        });
      }
    });
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
    if (_showControls) {
      _startHideTimer();
    } else {
      _hideTimer?.cancel();
    }
  }

  // ⏪ RETROCEDER 10 SEGUNDOS
  void _retroceder() {
    final posicionActual = _controller.value.position;
    final nuevaPosicion = posicionActual - const Duration(seconds: 10);
    _controller.seekTo(nuevaPosicion < Duration.zero ? Duration.zero : nuevaPosicion);
    _startHideTimer(); 
  }

  void _adelantar() {
    final posicionActual = _controller.value.position;
    final duracionTotal = _controller.value.duration;
    final nuevaPosicion = posicionActual + const Duration(seconds: 10);
    _controller.seekTo(nuevaPosicion > duracionTotal ? duracionTotal : nuevaPosicion);
    _startHideTimer(); 
  }

  void _togglePlayPause() {
    setState(() {
      if (_controller.value.isPlaying) {
        _controller.pause();
      } else {
        _controller.play();
      }
      _startHideTimer(); 
    });
  }

  @override
  void dispose() {
    _hideTimer?.cancel(); 
    _controller.dispose();
    super.dispose();
  }

  String _formatoTiempo(Duration tiempo) {
    final minutos = tiempo.inMinutes.remainder(60).toString().padLeft(2, '0');
    final segundos = tiempo.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutos:$segundos';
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
        title: const Text(
          'Tráiler',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
        ),
      ),
      body: _isError
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 80, color: Colors.red[700]),
                  const SizedBox(height: 16),
                  const Text(
                    'Error al cargar el tráiler',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Verifica el enlace del video',
                    style: TextStyle(color: Colors.white54, fontSize: 14),
                  ),
                ],
              ),
            )
          : _isLoaded
              ? GestureDetector( 
                  onTap: _toggleControls,
                  behavior: HitTestBehavior.opaque,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AspectRatio(
                        aspectRatio: _controller.value.aspectRatio,
                        child: VideoPlayer(_controller),
                      ),
                      
                      AnimatedOpacity(
                        opacity: _showControls ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 300),
                        child: Stack(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [Colors.black.withOpacity(0.8), Colors.transparent],
                                ),
                              ),
                            ),

                            Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              child: SafeArea(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // BARRA DE PROGRESO
                                      VideoProgressIndicator(
                                        _controller,
                                        allowScrubbing: true,
                                        colors: const VideoProgressColors(
                                          playedColor: Colors.red,
                                          bufferedColor: Colors.white38,
                                          backgroundColor: Colors.white24,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceEvenly, // 👈 Más responsivo
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.replay_10, color: Colors.white, size: 32),
                                            onPressed: _retroceder,
                                            tooltip: 'Retroceder 10s',
                                          ),
                                          
                                          IconButton(
                                            icon: Icon(
                                              _controller.value.isPlaying ? Icons.pause_circle : Icons.play_circle,
                                              color: Colors.white,
                                              size: 50,
                                            ),
                                            onPressed: _togglePlayPause,
                                            tooltip: _controller.value.isPlaying ? 'Pausar' : 'Reproducir',
                                          ),
                                          
                                          IconButton(
                                            icon: const Icon(Icons.forward_10, color: Colors.white, size: 32),
                                            onPressed: _adelantar,
                                            tooltip: 'Adelantar 10s',
                                          ),
                                        ],
                                      ),
                                      
                                      // TIEMPO
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            _formatoTiempo(_controller.value.position),
                                            style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500),
                                          ),
                                          Text(
                                            _formatoTiempo(_controller.value.duration),
                                            style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              : const Center(
                  child: CircularProgressIndicator(color: Colors.red),
                ),
    );
  }
}