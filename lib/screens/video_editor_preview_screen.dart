import 'package:flutter/material.dart';
import 'package:video_editor/video_editor.dart';

class VideoEditorPreviewScreen extends StatefulWidget {
  final VideoEditorController controller;

  const VideoEditorPreviewScreen({
    super.key,
    required this.controller,
  });

  @override
  State<VideoEditorPreviewScreen> createState() =>
      _VideoEditorPreviewScreenState();
}

class _VideoEditorPreviewScreenState extends State<VideoEditorPreviewScreen> {
  @override
  void initState() {
    super.initState();
    widget.controller.video.play();
  }

  @override
  void dispose() {
    widget.controller.video.pause();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B141A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1F2C34),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            widget.controller.video.pause();
            Navigator.of(context).pop();
          },
        ),
        title: const Text(
          "Preview",
          style: TextStyle(color: Colors.white),
        ),
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: Colors.black,
              child: Center(
                child: AspectRatio(
                  aspectRatio: widget.controller.video.value.aspectRatio,
                  child: CropGridViewer.preview(controller: widget.controller),
                ),
              ),
            ),
          ),
          Container(
            color: const Color(0xFF1F2C34),
            padding: const EdgeInsets.symmetric(vertical: 30),
            child: Column(
              children: [
                // Play/Pause button
                ValueListenableBuilder(
                  valueListenable: widget.controller.video,
                  builder: (context, value, child) {
                    return GestureDetector(
                      onTap: () {
                        if (value.isPlaying) {
                          widget.controller.video.pause();
                        } else {
                          widget.controller.video.play();
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: const Color(0xFF25D366),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF25D366)
                                  .withValues(alpha: 0.3),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Icon(
                          value.isPlaying ? Icons.pause : Icons.play_arrow,
                          size: 40,
                          color: Colors.white,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                Text(
                  "Edited Video Preview",
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "Duration: ${_formatDuration(widget.controller.startTrim)} - ${_formatDuration(widget.controller.endTrim)}",
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  "Length: ${_formatDuration(widget.controller.endTrim - widget.controller.startTrim)}",
                  style: TextStyle(
                    color: const Color(0xFF25D366).withValues(alpha: 0.9),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  "Rotation: ${widget.controller.rotation}°",
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

