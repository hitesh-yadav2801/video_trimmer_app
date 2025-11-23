import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_editor/video_editor.dart';

import 'video_editor_preview_screen.dart';
import '../utils/video_utils.dart';

class VideoEditorScreen extends StatefulWidget {
  final File file;

  const VideoEditorScreen(this.file, {super.key});

  @override
  State<VideoEditorScreen> createState() => _VideoEditorScreenState();
}

class _VideoEditorScreenState extends State<VideoEditorScreen> {
  late final VideoEditorController _controller;
  bool _isInitialized = false;
  
  // Video metadata
  int _originalFileSize = 0;
  double _bitrate = 0.0;
  String _videoInfoText = '';

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  Future<void> _initializeController() async {
    _controller = VideoEditorController.file(
      widget.file,
      minDuration: const Duration(seconds: 1),
      maxDuration: const Duration(minutes: 5), // Changed to 5 minutes (or set to any duration you want)
    );

    await _controller.initialize();
    
    // Initialize video metadata
    await _initializeVideoMetadata();
    
    // Add listener for trim changes
    _controller.addListener(_onControllerUpdate);
    
    if (mounted) {
      setState(() => _isInitialized = true);
    }
  }

  Future<void> _initializeVideoMetadata() async {
    try {
      _originalFileSize = await VideoUtils.getVideoFileSize(widget.file);
      final videoDuration = _controller.videoDuration;
      _bitrate = VideoUtils.calculateBitrate(_originalFileSize, videoDuration);
      _calculateTrimmedInfo();
    } catch (e) {
      if (mounted) {
        setState(() {
          _videoInfoText = 'Size unavailable';
        });
      }
    }
  }

  void _onControllerUpdate() {
    _calculateTrimmedInfo();
  }

  void _calculateTrimmedInfo() {
    if (_bitrate == 0) return;
    
    final trimmedDuration = _controller.endTrim - _controller.startTrim;
    final trimmedSize = VideoUtils.calculateTrimmedSize(_bitrate, trimmedDuration);
    
    if (mounted) {
      setState(() {
        _videoInfoText = VideoUtils.getVideoInfoString(trimmedDuration, trimmedSize);
      });
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerUpdate);
    _controller.dispose();
    super.dispose();
  }

  void _goToPreview() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => VideoEditorPreviewScreen(
          controller: _controller,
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
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          "Edit Video",
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          if (_isInitialized)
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
      body: _isInitialized
          ? Column(
              children: [
                // Video Preview
                Expanded(
                  child: Container(
                    color: Colors.black,
                    child: Center(
                      child: CropGridViewer.preview(controller: _controller),
                    ),
                  ),
                ),

                // Controls Section
                Container(
                  color: const Color(0xFF1F2C34),
                  child: Column(
                    children: [
                      // Editing Options
                      _buildEditingOptions(),
                      
                      const SizedBox(height: 10),
                      
                      // Trim Timeline
                      _buildTrimTimeline(),
                      
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            )
          : const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF25D366),
              ),
            ),
    );
  }

  Widget _buildEditingOptions() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildOptionButton(
            icon: Icons.crop,
            label: "Crop",
            onTap: () => _showCropDialog(),
          ),
          _buildOptionButton(
            icon: Icons.rotate_right,
            label: "Rotate",
            onTap: () => _controller.rotate90Degrees(RotateDirection.right),
          ),
          _buildOptionButton(
            icon: Icons.rotate_left,
            label: "Rotate Left",
            onTap: () => _controller.rotate90Degrees(RotateDirection.left),
          ),
          _buildOptionButton(
            icon: Icons.flip,
            label: "Flip",
            onTap: () => _controller.rotate90Degrees(RotateDirection.left),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF25D366).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: const Color(0xFF25D366),
                size: 24,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrimTimeline() {
    return Column(
      children: [
        // Video info display (duration · size)
        if (_videoInfoText.isNotEmpty)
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
        
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDuration(_controller.startTrim),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 12,
                ),
              ),
              Text(
                _formatDuration(_controller.endTrim),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 10),
          child: TrimSlider(
            controller: _controller,
            height: 60,
            horizontalMargin: 0,
            child: TrimTimeline(
              controller: _controller,
              padding: const EdgeInsets.only(top: 10),
            ),
          ),
        ),
      ],
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _showCropDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1F2C34),
        title: const Text(
          "Crop Aspect Ratio",
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildCropOption("Free", null),
            _buildCropOption("Square (1:1)", 1.0),
            _buildCropOption("Portrait (9:16)", 9 / 16),
            _buildCropOption("Landscape (16:9)", 16 / 9),
            _buildCropOption("Instagram (4:5)", 4 / 5),
          ],
        ),
      ),
    );
  }

  Widget _buildCropOption(String label, double? aspectRatio) {
    return ListTile(
      title: Text(
        label,
        style: const TextStyle(color: Colors.white),
      ),
      onTap: () {
        if (aspectRatio != null) {
          _controller.preferredCropAspectRatio = aspectRatio;
        } else {
          _controller.preferredCropAspectRatio = null;
        }
        Navigator.pop(context);
        setState(() {});
      },
    );
  }
}

