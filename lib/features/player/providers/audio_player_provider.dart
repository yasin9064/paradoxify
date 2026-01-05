import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:flutter/foundation.dart';
import '../domain/song_model.dart';

class AudioPlayerState {
  final bool isPlaying;
  final Duration position;
  final Duration duration;
  final bool isShuffling;
  final LoopMode loopMode;

  AudioPlayerState({
    this.isPlaying = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.isShuffling = false,
    this.loopMode = LoopMode.off,
  });

  AudioPlayerState copyWith({
    bool? isPlaying,
    Duration? position,
    Duration? duration,
    bool? isShuffling,
    LoopMode? loopMode,
  }) {
    return AudioPlayerState(
      isPlaying: isPlaying ?? this.isPlaying,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      isShuffling: isShuffling ?? this.isShuffling,
      loopMode: loopMode ?? this.loopMode,
    );
  }
}

class AudioPlayerNotifier extends StateNotifier<AudioPlayerState> {
  final Ref ref;
  late final AudioPlayer _player;
  List<Song> _playlist = [];
  int _currentIndex = 0;

  AudioPlayerNotifier(this.ref) : super(AudioPlayerState()) {
    _player = AudioPlayer();

    // Listen to player state changes
    _player.playerStateStream.listen((playerState) {
      if (mounted) {
        state = state.copyWith(isPlaying: playerState.playing);
      }
    });

    // Listen to position changes
    _player.positionStream.listen((position) {
      if (mounted) {
        state = state.copyWith(position: position);
      }
    });

    // Listen to duration changes
    _player.durationStream.listen((duration) {
      if (mounted && duration != null) {
        state = state.copyWith(duration: duration);
      }
    });

    // Listen to shuffle mode changes
    _player.shuffleModeEnabledStream.listen((shuffling) {
      if (mounted) {
        state = state.copyWith(isShuffling: shuffling);
      }
    });

    // Listen to loop mode changes
    _player.loopModeStream.listen((loopMode) {
      if (mounted) {
        state = state.copyWith(loopMode: loopMode);
      }
    });

    // Auto-play next song when current finishes
    _player.processingStateStream.listen((processingState) {
      if (processingState == ProcessingState.completed) {
        playNext();
      }
    });
  }

  Future<void> playSong(Song song, {List<Song>? playlist}) async {
    try {
      debugPrint(
        '🎵 AudioPlayer: Attempting to play song: ${song.title} by ${song.artist}',
      );

      // Update playlist if provided
      if (playlist != null && playlist.isNotEmpty) {
        _playlist = playlist;
        _currentIndex = playlist.indexWhere((s) => s.id == song.id);
        if (_currentIndex == -1) _currentIndex = 0;
        debugPrint(
          '📝 AudioPlayer: Playlist updated with ${playlist.length} songs, current index: $_currentIndex',
        );
      } else {
        _playlist = [song];
        _currentIndex = 0;
        debugPrint('📝 AudioPlayer: Playing single song');
      }

      // Update the current song in the UI
      ref.read(currentSongProvider.notifier).state = song;

      // Load and play the new song
      if (song.audioUrl.isNotEmpty) {
        debugPrint('🔗 AudioPlayer: Audio URL: ${song.audioUrl}');
        debugPrint('⏳ AudioPlayer: Setting audio source...');
        await _player.setUrl(song.audioUrl);
        debugPrint('▶️ AudioPlayer: Starting playback...');
        _player.play();
        debugPrint('✅ AudioPlayer: Playback started successfully');
      } else {
        debugPrint('⚠️ AudioPlayer: Song has no audio URL');
      }
    } catch (e, stackTrace) {
      debugPrint('💥 AudioPlayer: Error playing audio: $e');
      debugPrint('Stack trace: $stackTrace');
    }
  }

  void toggle() {
    if (_player.playing) {
      _player.pause();
    } else {
      if (_player.duration != null ||
          _player.processingState != ProcessingState.idle) {
        _player.play();
      } else {
        final current = ref.read(currentSongProvider);
        if (current != null) {
          playSong(current);
        }
      }
    }
  }

  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  Future<void> playNext() async {
    if (_playlist.isEmpty) return;

    if (state.loopMode == LoopMode.one) {
      // Replay current song
      await seek(Duration.zero);
      _player.play();
      return;
    }

    _currentIndex++;
    if (_currentIndex >= _playlist.length) {
      if (state.loopMode == LoopMode.all) {
        _currentIndex = 0;
      } else {
        _currentIndex = _playlist.length - 1;
        _player.pause();
        return;
      }
    }

    await playSong(_playlist[_currentIndex], playlist: _playlist);
  }

  Future<void> playPrevious() async {
    if (_playlist.isEmpty) return;

    // If more than 3 seconds into the song, restart it
    if (state.position.inSeconds > 3) {
      await seek(Duration.zero);
      return;
    }

    _currentIndex--;
    if (_currentIndex < 0) {
      if (state.loopMode == LoopMode.all) {
        _currentIndex = _playlist.length - 1;
      } else {
        _currentIndex = 0;
        return;
      }
    }

    await playSong(_playlist[_currentIndex], playlist: _playlist);
  }

  Future<void> toggleShuffle() async {
    final newShuffleMode = !state.isShuffling;
    await _player.setShuffleModeEnabled(newShuffleMode);
  }

  Future<void> toggleLoopMode() async {
    LoopMode newMode;
    switch (state.loopMode) {
      case LoopMode.off:
        newMode = LoopMode.all;
        break;
      case LoopMode.all:
        newMode = LoopMode.one;
        break;
      case LoopMode.one:
        newMode = LoopMode.off;
        break;
    }
    await _player.setLoopMode(newMode);
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}

final audioPlayerProvider =
    StateNotifierProvider<AudioPlayerNotifier, AudioPlayerState>((ref) {
      return AudioPlayerNotifier(ref);
    });

final currentSongProvider = StateProvider<Song?>((ref) {
  return null;
});
