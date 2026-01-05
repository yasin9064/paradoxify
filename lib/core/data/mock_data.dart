import '../../features/player/domain/song_model.dart';

class MockData {
  static const List<Song> trendingSongs = [
    Song(
      id: '1',
      title: 'Neon Nights',
      artist: 'Cyberwave',
      album: 'Future City',
      imageUrl:
          'https://images.unsplash.com/photo-1493225255756-d9584f8606e9?auto=format&fit=crop&w=500&q=80',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
      duration: Duration(minutes: 3, seconds: 45),
    ),
    Song(
      id: '2',
      title: 'Midnight Drive',
      artist: 'Synth Heroes',
      album: 'Retrograde',
      imageUrl:
          'https://images.unsplash.com/photo-1470225620780-dba8ba36b745?auto=format&fit=crop&w=500&q=80',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
      duration: Duration(minutes: 4, seconds: 12),
    ),
    Song(
      id: '3',
      title: 'Digital Love',
      artist: 'Pixel Hearts',
      album: 'Bitcrush',
      imageUrl:
          'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?auto=format&fit=crop&w=500&q=80',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
      duration: Duration(minutes: 2, seconds: 58),
    ),
    Song(
      id: '4',
      title: 'Void Walker',
      artist: 'Dark Matter',
      album: 'Abyss',
      imageUrl:
          'https://images.unsplash.com/photo-1614613535308-eb5fbd3d2c17?auto=format&fit=crop&w=500&q=80',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3',
      duration: Duration(minutes: 5, seconds: 20),
    ),
  ];
}
