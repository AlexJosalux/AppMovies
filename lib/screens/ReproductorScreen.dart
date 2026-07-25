import 'dart:async'; 
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

class Reproductorscreen extends StatefulWidget {
  final String videoUrl;
  final String? thumbnailUrl;

  const Reproductorscreen({super.key, required this.videoUrl, this.thumbnailUrl});

  @override
  State<Reproductorscreen> createState() => _ReproductorscreenState();
}

class _ReproductorscreenState extends State<Reproductorscreen> {
  late VideoPlayerController _controller;
  bool _isPlaying = false;
  bool _cargando = true;
  String? _error;
  
  bool _showControls = true;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    _inicializarVideo();
  }

  Future<void> _inicializarVideo() async {
    try {
      _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
      await _controller.initialize();
      if (mounted) {
        setState(() { 
          _cargando = false; 
          _showControls = true; 
        });
        _controller.play();
        _isPlaying = true;
        _startHideTimer(); 
      }
    } catch (e) {
      if (mounted) setState(() { _cargando = false; _error = 'Error al cargar el video'; });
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

  @override
  void dispose() {
    _hideTimer?.cancel(); 
    _controller.dispose();
    super.dispose();
  }

  void _retroceder() {
    final position = _controller.value.position;
    _controller.seekTo(position - const Duration(seconds: 10) < Duration.zero ? Duration.zero : position - const Duration(seconds: 10));
    _startHideTimer(); 
  }

  void _adelantar() {
    final position = _controller.value.position;
    final duration = _controller.value.duration;
    _controller.seekTo(position + const Duration(seconds: 10) > duration ? duration : position + const Duration(seconds: 10));
    _startHideTimer(); 
  }

  void _togglePlayPause() {
    setState(() {
      if (_isPlaying) { 
        _controller.pause(); 
      } else { 
        _controller.play(); 
      }
      _isPlaying = !_isPlaying;
      _startHideTimer(); 
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
        title: const Text('Reproductor', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
        systemOverlayStyle: const SystemUiOverlayStyle(statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.light),
      ),
      body: _cargando
          ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [CircularProgressIndicator(color: Color.fromARGB(255, 63, 54, 244)), SizedBox(height: 20), Text('Cargando video...', style: TextStyle(color: Colors.white, fontSize: 16))]))
          : _error != null
              ? Center(
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.error_outline, size: 80, color: const Color.fromARGB(255, 85, 47, 211)),
                    const SizedBox(height: 16), Text(_error!, style: const TextStyle(color: Colors.white, fontSize: 16)),
                    const SizedBox(height: 20), ElevatedButton(onPressed: _inicializarVideo, child: const Text('Reintentar')),
                  ]))
              : Center(
                  child: AspectRatio(
                    aspectRatio: _controller.value.aspectRatio,
                    child: GestureDetector( 
                      onTap: _toggleControls,
                      behavior: HitTestBehavior.opaque, 
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          VideoPlayer(_controller),
                          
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
                                      colors: [Colors.black.withOpacity(0.8), Colors.transparent]
                                    )
                                  ),
                                ),
                                
                                if (!_isPlaying && widget.thumbnailUrl != null)
                                  Positioned.fill(
                                    child: Image.network(
                                      widget.thumbnailUrl!, 
                                      fit: BoxFit.cover, 
                                      opacity: const AlwaysStoppedAnimation(0.4)
                                    ),
                                  ),
                                
                                if (!_isPlaying)
                                  Container(
                                    decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), shape: BoxShape.circle),
                                    child: IconButton(
                                      icon: const Icon(Icons.play_arrow, color: Colors.white, size: 60), 
                                      onPressed: _togglePlayPause
                                    ),
                                  ),

                                // Controles inferiores
                                Positioned(
                                  bottom: 0, left: 0, right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        VideoProgressIndicator(
                                          _controller, 
                                          allowScrubbing: true, 
                                          colors: const VideoProgressColors(
                                            playedColor: Color.fromARGB(255, 43, 0, 255), 
                                            bufferedColor: Colors.grey, 
                                            backgroundColor: Colors.white24
                                          )
                                        ),
                                        const SizedBox(height: 20),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                          children: [
                                            IconButton(onPressed: _retroceder, icon: const Icon(Icons.replay_10, color: Colors.white, size: 30)),
                                            IconButton(
                                              onPressed: _togglePlayPause, 
                                              icon: Icon(_isPlaying ? Icons.pause_circle_outline : Icons.play_circle_outline, color: Colors.white, size: 50)
                                            ),
                                            IconButton(onPressed: _adelantar, icon: const Icon(Icons.forward_10, color: Colors.white, size: 30)),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }
}