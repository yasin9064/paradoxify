import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../../features/player/domain/song_model.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user ID
  String? get userId => _auth.currentUser?.uid;

  // ==================== USER PROFILE ====================

  // Create or update user profile
  Future<void> createUserProfile({
    required String userId,
    required String email,
    String? displayName,
    String? photoURL,
  }) async {
    try {
      await _firestore.collection('users').doc(userId).set({
        'email': email,
        'displayName': displayName ?? '',
        'photoURL': photoURL ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Create user profile error: $e');
      rethrow;
    }
  }

  // Get user profile
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      return doc.data();
    } catch (e) {
      debugPrint('Get user profile error: $e');
      return null;
    }
  }

  // Update user profile
  Future<void> updateUserProfile(
    String userId,
    Map<String, dynamic> data,
  ) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Update user profile error: $e');
      rethrow;
    }
  }

  // ==================== LIKED SONGS ====================

  // Like a song
  Future<void> likeSong(Song song) async {
    if (userId == null) return;
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('likedSongs')
          .doc(song.id)
          .set({
            'songId': song.id,
            'title': song.title,
            'artist': song.artist,
            'album': song.album,
            'imageUrl': song.imageUrl,
            'audioUrl': song.audioUrl,
            'duration': song.duration.inSeconds,
            'likedAt': FieldValue.serverTimestamp(),
          });
    } catch (e) {
      debugPrint('Like song error: $e');
      rethrow;
    }
  }

  // Unlike a song
  Future<void> unlikeSong(String songId) async {
    if (userId == null) return;
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('likedSongs')
          .doc(songId)
          .delete();
    } catch (e) {
      debugPrint('Unlike song error: $e');
      rethrow;
    }
  }

  // Get liked songs
  Stream<List<Song>> getLikedSongs() {
    if (userId == null) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('likedSongs')
        .orderBy('likedAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            return Song(
              id: data['songId'] ?? doc.id,
              title: data['title'] ?? '',
              artist: data['artist'] ?? '',
              album: data['album'] ?? '',
              imageUrl: data['imageUrl'] ?? '',
              audioUrl: data['audioUrl'] ?? '',
              duration: Duration(seconds: data['duration'] ?? 0),
            );
          }).toList();
        });
  }

  // Check if song is liked
  Future<bool> isSongLiked(String songId) async {
    if (userId == null) return false;
    try {
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('likedSongs')
          .doc(songId)
          .get();
      return doc.exists;
    } catch (e) {
      debugPrint('Check liked song error: $e');
      return false;
    }
  }

  // ==================== PLAYLISTS ====================

  // Create playlist
  Future<String?> createPlaylist({
    required String name,
    String? description,
    String? coverUrl,
  }) async {
    if (userId == null) return null;
    try {
      final docRef = await _firestore
          .collection('users')
          .doc(userId)
          .collection('playlists')
          .add({
            'name': name,
            'description': description ?? '',
            'coverUrl': coverUrl ?? '',
            'songCount': 0,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
      return docRef.id;
    } catch (e) {
      debugPrint('Create playlist error: $e');
      rethrow;
    }
  }

  // Get playlists
  Stream<List<Map<String, dynamic>>> getPlaylists() {
    if (userId == null) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('playlists')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return {'id': doc.id, ...doc.data()};
          }).toList();
        });
  }

  // Update playlist
  Future<void> updatePlaylist(
    String playlistId,
    Map<String, dynamic> data,
  ) async {
    if (userId == null) return;
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('playlists')
          .doc(playlistId)
          .update({...data, 'updatedAt': FieldValue.serverTimestamp()});
    } catch (e) {
      debugPrint('Update playlist error: $e');
      rethrow;
    }
  }

  // Delete playlist
  Future<void> deletePlaylist(String playlistId) async {
    if (userId == null) return;
    try {
      // Delete all songs in the playlist first
      final songsSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('playlists')
          .doc(playlistId)
          .collection('songs')
          .get();

      for (var doc in songsSnapshot.docs) {
        await doc.reference.delete();
      }

      // Then delete the playlist
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('playlists')
          .doc(playlistId)
          .delete();
    } catch (e) {
      debugPrint('Delete playlist error: $e');
      rethrow;
    }
  }

  // Add song to playlist
  Future<void> addSongToPlaylist(String playlistId, Song song) async {
    if (userId == null) return;
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('playlists')
          .doc(playlistId)
          .collection('songs')
          .doc(song.id)
          .set({
            'songId': song.id,
            'title': song.title,
            'artist': song.artist,
            'album': song.album,
            'imageUrl': song.imageUrl,
            'audioUrl': song.audioUrl,
            'duration': song.duration.inSeconds,
            'addedAt': FieldValue.serverTimestamp(),
          });

      // Update song count
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('playlists')
          .doc(playlistId)
          .update({
            'songCount': FieldValue.increment(1),
            'updatedAt': FieldValue.serverTimestamp(),
          });
    } catch (e) {
      debugPrint('Add song to playlist error: $e');
      rethrow;
    }
  }

  // Remove song from playlist
  Future<void> removeSongFromPlaylist(String playlistId, String songId) async {
    if (userId == null) return;
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('playlists')
          .doc(playlistId)
          .collection('songs')
          .doc(songId)
          .delete();

      // Update song count
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('playlists')
          .doc(playlistId)
          .update({
            'songCount': FieldValue.increment(-1),
            'updatedAt': FieldValue.serverTimestamp(),
          });
    } catch (e) {
      debugPrint('Remove song from playlist error: $e');
      rethrow;
    }
  }

  // Get playlist songs
  Stream<List<Song>> getPlaylistSongs(String playlistId) {
    if (userId == null) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('playlists')
        .doc(playlistId)
        .collection('songs')
        .orderBy('addedAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            return Song(
              id: data['songId'] ?? doc.id,
              title: data['title'] ?? '',
              artist: data['artist'] ?? '',
              album: data['album'] ?? '',
              imageUrl: data['imageUrl'] ?? '',
              audioUrl: data['audioUrl'] ?? '',
              duration: Duration(seconds: data['duration'] ?? 0),
            );
          }).toList();
        });
  }

  // ==================== LISTENING HISTORY ====================

  // Add to listening history
  Future<void> addToHistory(Song song) async {
    if (userId == null) return;
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('history')
          .add({
            'songId': song.id,
            'title': song.title,
            'artist': song.artist,
            'album': song.album,
            'imageUrl': song.imageUrl,
            'playedAt': FieldValue.serverTimestamp(),
          });
    } catch (e) {
      debugPrint('Add to history error: $e');
      // Don't rethrow - history is not critical
    }
  }

  // Get listening history
  Stream<List<Map<String, dynamic>>> getHistory({int limit = 50}) {
    if (userId == null) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('history')
        .orderBy('playedAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return {'id': doc.id, ...doc.data()};
          }).toList();
        });
  }
}
