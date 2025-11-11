import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import 'package:flutter/material.dart';

import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Material App',
      home: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Exemple de videoPlayer',
          ),
        ),
        body:
            VideoPlayerOverlayExample(),
      ),
    );
  }
}

class VideoPlayerOverlayExample
    extends StatefulWidget {
  const VideoPlayerOverlayExample({
    Key? key,
  }) : super(key: key);

  @override
  State<VideoPlayerOverlayExample>
  createState() =>
      _VideoPlayerOverlayExampleState();
}

class _VideoPlayerOverlayExampleState
    extends
        State<
          VideoPlayerOverlayExample
        > {
  late VideoPlayerController
  _controller;
  bool _showControls = true;

  @override
  void initState() {
    super.initState();

    // Càrrega de fitxer des dels assets
    _controller =
        VideoPlayerController.asset(
            'assets/videos/demo.mp4',
          )
          ..initialize().then((_) {
            setState(() {});
          });

    // Exemple de càrrega des de la xarxa
    /*_controller =
        VideoPlayerController.networkUrl(
            Uri.parse('https://joamuran.net/videos/video1/index.m3u8'),
          )
          ..initialize().then((_) {
            setState(() {});
          });*/
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes
        .remainder(60)
        .toString()
        .padLeft(2, '0');
    final seconds = d.inSeconds
        .remainder(60)
        .toString()
        .padLeft(2, '0');
    return "$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () {
          setState(() {
            _showControls =
                !_showControls;
          });
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            Center(
              child:
                  _controller
                      .value
                      .isInitialized
                  ? AspectRatio(
                      aspectRatio:
                          _controller
                              .value
                              .aspectRatio,
                      child:
                          VideoPlayer(
                            _controller,
                          ),
                    )
                  : const CircularProgressIndicator(),
            ),

            // Capa de controls
            if (_showControls)
              Container(
                color: Colors
                    .black54, // negre amb transparència
                child: Column(
                  children: [
                    // Títol a la part superior
                    Padding(
                      padding:
                          const EdgeInsets.all(
                            8.0,
                          ),
                      child: Text(
                        "Títol del vídeo",
                        style: const TextStyle(
                          color: Colors
                              .white,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const Spacer(),

                    // Controls a la part inferior
                    ValueListenableBuilder<
                      VideoPlayerValue
                    >(
                      valueListenable:
                          _controller,
                      builder:
                          (
                            context,
                            value,
                            child,
                          ) {
                            final pos =
                                value
                                    .position;
                            final dur =
                                value
                                    .duration;

                            return Padding(
                              padding:
                                  const EdgeInsets.all(
                                    8.0,
                                  ),
                              child: Row(
                                children: [
                                  // Botó play/pause
                                  IconButton(
                                    icon: Icon(
                                      value.isPlaying
                                          ? Icons.pause
                                          : Icons.play_arrow,
                                      color: Colors.white,
                                    ),
                                    onPressed: () {
                                      value.isPlaying
                                          ? _controller.pause()
                                          : _controller.play();
                                    },
                                  ),

                                  // Temps actual
                                  Text(
                                    _formatDuration(
                                      pos,
                                    ),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),

                                  // Slider expandit
                                  Expanded(
                                    child: Slider(
                                      activeColor: Colors.red,
                                      inactiveColor: Colors.white54,
                                      min: 0,
                                      max: dur.inSeconds.toDouble(),
                                      value: pos.inSeconds.toDouble().clamp(
                                        0,
                                        dur.inSeconds.toDouble(),
                                      ),
                                      onChanged:
                                          (
                                            newVal,
                                          ) {
                                            _controller.seekTo(
                                              Duration(
                                                seconds: newVal.toInt(),
                                              ),
                                            );
                                          },
                                    ),
                                  ),

                                  // Temps restant
                                  Text(
                                    "-${_formatDuration(dur - pos)}",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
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
