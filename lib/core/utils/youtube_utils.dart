import 'package:youtube_player_iframe/youtube_player_iframe.dart';

class YoutubeUtils {
  /// Extracts and cleans the YouTube video ID from various URL formats.
  /// Handles cleaning of metadata parameters like ?si=, ?t=, etc.
  static String? getCleanId(String? url) {
    if (url == null || url.isEmpty) return null;

    // 1. If it's already a clean 11-char ID, return it
    final trimUrl = url.trim();
    if (trimUrl.length == 11 &&
        !trimUrl.contains('/') &&
        !trimUrl.contains('?')) {
      return trimUrl;
    }

    // 2. Use the package's extractor as first pass
    // youtube_player_iframe's convertUrlToId handles basic formats well
    String? id = YoutubePlayerController.convertUrlToId(trimUrl);

    // 3. Robust manual cleanup for cases where the package might be too lenient or strict
    if (id == null || id.isEmpty) {
      // Manual fallback regex for complex URLs
      final RegExp regExp = RegExp(
        r'.*(?:(?:youtu\.be\/|v\/|vi\/|u\/\w\/|embed\/|shorts\/|live\/)|(?:(?:watch)?\?v(?:i)?=|\&v(?:i)?=))([^#\&\?]*).*',
        caseSensitive: false,
      );

      final match = regExp.firstMatch(trimUrl);
      if (match != null && match.groupCount >= 1) {
        id = match.group(1);
      }
    }

    // 4. Final verification: ensure we only return the 11-character base ID
    // Some IDs might come back with trailing parameters if regex wasn't tight enough
    if (id != null) {
      // Remove any remaining query params if they somehow stuck
      if (id.contains('?')) id = id.split('?')[0];
      if (id.contains('&')) id = id.split('&')[0];
      if (id.contains('#')) id = id.split('#')[0];

      if (id.length > 11) {
        id = id.substring(0, 11);
      }
    }

    return (id != null && id.length == 11) ? id : null;
  }
}
