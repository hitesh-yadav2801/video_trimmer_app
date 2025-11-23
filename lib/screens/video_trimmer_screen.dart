import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_trimmer/video_trimmer.dart';

import 'video_trimmer_preview_screen.dart';
import '../utils/video_utils.dart';

class VideoTrimmerScreen extends StatefulWidget {
  final File file;

  const VideoTrimmerScreen(this.file, {super.key});

  @override
  State<VideoTrimmerScreen> createState() => _VideoTrimmerScreenState();
}

class _VideoTrimmerScreenState extends State<VideoTrimmerScreen> {
  final Trimmer _trimmer = Trimmer();

  double _startValue = 0.0;
  double _endValue = 0.0;
  bool _isPlaying = false;
  
  // Video metadata
  int _originalFileSize = 0;
  double _bitrate = 0.0;
  Duration _videoDuration = Duration.zero;
  String _videoInfoText = '';
  bool _isCalculating = true;

  @override
  void initState() {
    super.initState();
    _loadVideo();
    _initializeVideoMetadata();
  }

  void _loadVideo() {
    _trimmer.loadVideo(videoFile: widget.file);
  }

  Future<void> _initializeVideoMetadata() async {
    try {
      // Get file size
      _originalFileSize = await VideoUtils.getVideoFileSize(widget.file);
      
      // Wait a bit for video to load and get duration
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (_trimmer.videoPlayerController != null) {
        _videoDuration = _trimmer.videoPlayerController!.value.duration;
        _bitrate = VideoUtils.calculateBitrate(_originalFileSize, _videoDuration);
        
        // Set initial end value to full video duration
        _endValue = _videoDuration.inMilliseconds.toDouble();
        
        _calculateTrimmedInfo();
      }
      
      if (mounted) {
        setState(() {
          _isCalculating = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isCalculating = false;
          _videoInfoText = 'Size unavailable';
        });
      }
    }
  }

  void _calculateTrimmedInfo() {
    if (_bitrate == 0) return;
    
    final trimmedDuration = VideoUtils.calculateTrimmedDuration(_startValue, _endValue);
    final trimmedSize = VideoUtils.calculateTrimmedSize(_bitrate, trimmedDuration);
    
    setState(() {
      _videoInfoText = VideoUtils.getVideoInfoString(trimmedDuration, trimmedSize);
    });
  }

  @override
  void dispose() {
    if (_isPlaying) {
      _trimmer.videoPlaybackControl(
        startValue: _startValue,
        endValue: _endValue,
      );
    }
    _trimmer.dispose();
    super.dispose();
  }

  void _goToPreview() {
    if (_isPlaying) {
      _trimmer.videoPlaybackControl(
        startValue: _startValue,
        endValue: _endValue,
      ).then((_) {
        setState(() => _isPlaying = false);
      });
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => VideoTrimmerPreviewScreen(
          videoFile: widget.file,
          startValue: _startValue,
          endValue: _endValue,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B141A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1F2C34),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () {
            if (_isPlaying) {
              _trimmer.videoPlaybackControl(
                startValue: _startValue,
                endValue: _endValue,
              );
            }
            Navigator.of(context).pop();
          },
        ),
        title: const Text(
          "Trim Video",
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: _goToPreview,
            child: const Text(
              "PREVIEW",
              style: TextStyle(
                color: Color(0xFF25D366),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
        elevation: 0,
      ),
      body: Column(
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
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              children: [
                // Video info display (duration · size)
                if (!_isCalculating && _videoInfoText.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(left: 20, bottom: 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.volume_up,
                            color: Colors.white.withValues(alpha: 0.9),
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _videoInfoText,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                
                Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    child: TrimViewer(
                      trimmer: _trimmer,
                      viewerHeight: 60.0,
                      viewerWidth: MediaQuery.of(context).size.width - 20,
                      durationStyle: DurationStyle.FORMAT_MM_SS,
                      maxVideoLength: const Duration(seconds: 60),
                      editorProperties: TrimEditorProperties(
                        borderPaintColor: const Color(0xFF25D366),
                        borderWidth: 4,
                        borderRadius: 8,
                        circlePaintColor: const Color(0xFF25D366),
                      ),
                      areaProperties: TrimAreaProperties.edgeBlur(
                        thumbnailQuality: 20,
                      ),
                      onChangeStart: (value) {
                        _startValue = value;
                        _calculateTrimmedInfo();
                      },
                      onChangeEnd: (value) {
                        _endValue = value;
                        _calculateTrimmedInfo();
                      },
                      onChangePlaybackState: (value) {
                        if (mounted) {
                          setState(() => _isPlaying = value);
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: () async {
                    bool playbackState = await _trimmer.videoPlaybackControl(
                      startValue: _startValue,
                      endValue: _endValue,
                    );
                    setState(() {
                      _isPlaying = playbackState;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: const Color(0xFF25D366),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF25D366).withValues(alpha: 0.3),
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
                const SizedBox(height: 10),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

