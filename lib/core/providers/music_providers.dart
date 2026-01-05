import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/music_service.dart';
import '../../features/player/domain/song_model.dart';

final musicServiceProvider = Provider<MusicService>((ref) {
  return MusicService();
});

final trendingSongsProvider = FutureProvider<List<Song>>((ref) async {
  final service = ref.watch(musicServiceProvider);
  // Fetch diverse initial songs instead of hardcoded mock data
  return service.searchSongs('weeknd');
});

final searchSongsProvider = FutureProvider.family<List<Song>, String>((
  ref,
  query,
) async {
  final service = ref.watch(musicServiceProvider);
  return service.searchSongs(query);
});
