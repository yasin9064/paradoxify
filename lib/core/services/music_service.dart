import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../../features/player/domain/song_model.dart';

class MusicService {
  static const String _baseUrl = 'https://itunes.apple.com/search';

  /// Fetches songs matching the query from iTunes Search API
  Future<List<Song>> searchSongs(String query) async {
    debugPrint('🎵 MusicService: Fetching songs for query: "$query"');

    try {
      final uri = Uri.parse(
        '$_baseUrl?term=$query&media=music&entity=song&limit=20',
      );
      debugPrint('🌐 MusicService: Making request to: $uri');

      final response = await http
          .get(uri)
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              debugPrint('⏱️ MusicService: Request timed out after 10 seconds');
              throw Exception('Request timed out');
            },
          );

      debugPrint(
        '📡 MusicService: Response status code: ${response.statusCode}',
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List;

        debugPrint(
          '✅ MusicService: Successfully fetched ${results.length} songs',
        );

        final songs = results.map((track) {
          // iTunes image is usually 100x100, we can try to hack it to 600x600 for better quality
          String artworkUrl = (track['artworkUrl100'] as String?) ?? '';
          artworkUrl = artworkUrl.replaceAll('100x100bb', '600x600bb');

          return Song(
            id:
                (track['trackId']?.toString()) ??
                DateTime.now().millisecondsSinceEpoch.toString(),
            title: track['trackName'] ?? 'Unknown Title',
            artist: track['artistName'] ?? 'Unknown Artist',
            album: track['collectionName'] ?? 'Unknown Album',
            imageUrl: artworkUrl,
            audioUrl: track['previewUrl'] ?? '', // iTunes gives a 30s preview
            duration: Duration(milliseconds: track['trackTimeMillis'] ?? 0),
          );
        }).toList();

        debugPrint('🎶 MusicService: Returning ${songs.length} songs');
        return songs;
      } else {
        debugPrint('❌ MusicService: Failed with status ${response.statusCode}');
        debugPrint('Response body: ${response.body}');
        throw Exception('Failed to load songs: HTTP ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      debugPrint('💥 MusicService: Error fetching songs: $e');
      debugPrint('Stack trace: $stackTrace');

      // Return empty list instead of throwing to prevent app crash
      return [];
    }
  }
}
