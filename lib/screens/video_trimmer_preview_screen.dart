import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_trimmer/video_trimmer.dart';

class VideoTrimmerPreviewScreen extends StatefulWidget {
  final File videoFile;
  final double startValue;
  final double endValue;

  const VideoTrimmerPreviewScreen({
    super.key,
    required this.videoFile,
    required this.startValue,
    required this.endValue,
  });

  @override
  State<VideoTrimmerPreviewScreen> createState() =>
      _VideoTrimmerPreviewScreenState();
}

class _VideoTrimmerPreviewScreenState
    extends State<VideoTrimmerPreviewScreen> {
  final Trimmer _trimmer = Trimmer();
  bool _isPlaying = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadVideo();
  }

  Future<void> _loadVideo() async {
    await _trimmer.loadVideo(videoFile: widget.videoFile);
    if (mounted) {
      setState(() => _isLoading = false);
      _playTrimmedVideo();
    }
  }

  Future<void> _playTrimmedVideo() async {
    if (!_isLoading) {
      bool playbackState = await _trimmer.videoPlaybackControl(
        startValue: widget.startValue,
        endValue: widget.endValue,
      );
      if (mounted) {
        setState(() => _isPlaying = playbackState);
      }
    }
  }

  @override
  void dispose() {
    if (_isPlaying) {
      _trimmer.videoPlaybackControl(
        startValue: widget.startValue,
        endValue: widget.endValue,
      );
    }
    _trimmer.dispose();
    super.dispose();
  }

  String _formatDuration(double milliseconds) {
    final duration = Duration(milliseconds: milliseconds.toInt());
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
            if (_isPlaying) {
              _trimmer.videoPlaybackControl(
                startValue: widget.startValue,
                endValue: widget.endValue,
              );
            }
            Navigator.of(context).pop();
          },
        ),
        title: const Text(
          "Preview",
          style: TextStyle(color: Colors.white),
        ),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF25D366),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: Container(
                    color: Colors.black,
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 9 / 16,
                        child: VideoViewer(trimmer: _trimmer),
                      ),
                    ),
                  ),
                ),
                Container(
                  color: const Color(0xFF1F2C34),
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: () async {
                          bool playbackState =
                              await _trimmer.videoPlaybackControl(
                            startValue: widget.startValue,
                            endValue: widget.endValue,
                          );
                          setState(() => _isPlaying = playbackState);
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
                            _isPlaying ? Icons.pause : Icons.play_arrow,
                            size: 40,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "Trimmed Video Preview",
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Duration: ${_formatDuration(widget.startValue)} - ${_formatDuration(widget.endValue)}",
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        "Length: ${_formatDuration(widget.endValue - widget.startValue)}",
                        style: TextStyle(
                          color: const Color(0xFF25D366).withValues(alpha: 0.9),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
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

