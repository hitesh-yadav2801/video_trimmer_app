import 'dart:io';

class VideoUtils {
  /// Get the file size of a video in bytes
  static Future<int> getVideoFileSize(File file) async {
    try {
      return await file.length();
    } catch (e) {
      return 0;
    }
  }

  /// Calculate video bitrate (bytes per millisecond)
  static double calculateBitrate(int fileSize, Duration duration) {
    if (duration.inMilliseconds == 0) return 0;
    return fileSize / duration.inMilliseconds;
  }

  /// Calculate trimmed video size based on bitrate and duration
  static int calculateTrimmedSize(double bitrate, Duration trimmedDuration) {
    return (bitrate * trimmedDuration.inMilliseconds).round();
  }

  /// Format file size to human-readable format (KB, MB, GB)
  static String formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      final kb = bytes / 1024;
      return '${kb.toStringAsFixed(1)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      final mb = bytes / (1024 * 1024);
      return '${mb.toStringAsFixed(1)} MB';
    } else {
      final gb = bytes / (1024 * 1024 * 1024);
      return '${gb.toStringAsFixed(1)} GB';
    }
  }

  /// Format duration to MM:SS format
  static String formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(1, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// Calculate trimmed duration from millisecond values
  static Duration calculateTrimmedDuration(double startMs, double endMs) {
    final durationMs = (endMs - startMs).round();
    return Duration(milliseconds: durationMs > 0 ? durationMs : 0);
  }

  /// Get video info string in WhatsApp format (duration · size)
  static String getVideoInfoString(Duration duration, int sizeBytes) {
    final durationStr = formatDuration(duration);
    final sizeStr = formatFileSize(sizeBytes);
    return '$durationStr · $sizeStr';
  }
}

