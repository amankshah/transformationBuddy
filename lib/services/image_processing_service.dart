import 'dart:io';
import 'package:ffmpeg_kit_flutter/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter/return_code.dart';
import 'package:path_provider/path_provider.dart';

class ImageProcessingService {
  /// Generate GIF from list of image paths
  static Future<String?> generateGif(List<String> imagePaths, {
    int framesPerSecond = 2,
    String? outputFileName,
  }) async {
    if (imagePaths.isEmpty) return null;

    try {
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String outputDir = '${appDir.path}/transformation_gifs';
      await Directory(outputDir).create(recursive: true);

      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String outputPath = '$outputDir/${outputFileName ?? 'transformation_$timestamp'}.gif';

      // Create a temporary directory for processing
      final String tempDir = '${appDir.path}/temp_frames';
      await Directory(tempDir).create(recursive: true);

      // Copy and rename images to sequential format (required by FFmpeg)
      for (int i = 0; i < imagePaths.length; i++) {
        final source = File(imagePaths[i]);
        final destination = File('$tempDir/frame_${i.toString().padLeft(4, '0')}.jpg');
        await source.copy(destination.path);
      }

      // FFmpeg command to create GIF
      final String command = 
        '-framerate $framesPerSecond '
        '-pattern_type glob -i "$tempDir/frame_*.jpg" '
        '-vf "scale=640:-1:flags=lanczos,split[s0][s1];[s0]palettegen[p];[s1][p]paletteuse" '
        '-loop 0 '
        '"$outputPath"';

      final session = await FFmpegKit.execute(command);
      final returnCode = await session.getReturnCode();

      // Cleanup temp directory
      await Directory(tempDir).delete(recursive: true);

      if (ReturnCode.isSuccess(returnCode)) {
        return outputPath;
      } else {
        print('FFmpeg error: ${await session.getOutput()}');
        return null;
      }
    } catch (e) {
      print('Error generating GIF: $e');
      return null;
    }
  }

  /// Generate MP4 video from list of image paths
  static Future<String?> generateVideo(List<String> imagePaths, {
    int framesPerSecond = 2,
    String? outputFileName,
  }) async {
    if (imagePaths.isEmpty) return null;

    try {
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String outputDir = '${appDir.path}/transformation_videos';
      await Directory(outputDir).create(recursive: true);

      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String outputPath = '$outputDir/${outputFileName ?? 'transformation_$timestamp'}.mp4';

      // Create a temporary directory for processing
      final String tempDir = '${appDir.path}/temp_frames';
      await Directory(tempDir).create(recursive: true);

      // Copy and rename images to sequential format
      for (int i = 0; i < imagePaths.length; i++) {
        final source = File(imagePaths[i]);
        final destination = File('$tempDir/frame_${i.toString().padLeft(4, '0')}.jpg');
        await source.copy(destination.path);
      }

      // FFmpeg command to create MP4
      final String command = 
        '-framerate $framesPerSecond '
        '-pattern_type glob -i "$tempDir/frame_*.jpg" '
        '-c:v libx264 '
        '-pix_fmt yuv420p '
        '-crf 23 '
        '-vf "scale=trunc(iw/2)*2:trunc(ih/2)*2" '
        '"$outputPath"';

      final session = await FFmpegKit.execute(command);
      final returnCode = await session.getReturnCode();

      // Cleanup temp directory
      await Directory(tempDir).delete(recursive: true);

      if (ReturnCode.isSuccess(returnCode)) {
        return outputPath;
      } else {
        print('FFmpeg error: ${await session.getOutput()}');
        return null;
      }
    } catch (e) {
      print('Error generating video: $e');
      return null;
    }
  }

  /// Delete generated media file
  static Future<bool> deleteMediaFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      print('Error deleting media file: $e');
      return false;
    }
  }
}

