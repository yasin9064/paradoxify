import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';
import '../services/database_service.dart';
import '../../features/player/domain/song_model.dart';

// ==================== AUTH PROVIDERS ====================

// Auth service provider
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

// Database service provider
final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService();
});

// Auth state provider
final authStateProvider = StreamProvider<User?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges;
});

// Current user provider
final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.value;
});

// ==================== USER PROFILE PROVIDERS ====================

// User profile provider
final userProfileProvider =
    StreamProvider.family<Map<String, dynamic>?, String>((ref, userId) {
      final database = ref.watch(databaseServiceProvider);
      return database.getUserProfile(userId).asStream();
    });

// ==================== LIKED SONGS PROVIDERS ====================

// Liked songs stream provider
final likedSongsStreamProvider = StreamProvider<List<Song>>((ref) {
  final database = ref.watch(databaseServiceProvider);
  return database.getLikedSongs();
});

// Liked song IDs provider (for quick lookup)
final likedSongIdsProvider = Provider<Set<String>>((ref) {
  final likedSongs = ref.watch(likedSongsStreamProvider);
  return likedSongs.when(
    data: (songs) => songs.map((s) => s.id).toSet(),
    loading: () => {},
    error: (_, __) => {},
  );
});

// Check if song is liked provider
final isSongLikedProvider = Provider.family<bool, String>((ref, songId) {
  final likedIds = ref.watch(likedSongIdsProvider);
  return likedIds.contains(songId);
});

// ==================== PLAYLISTS PROVIDERS ====================

// Playlists stream provider
final playlistsStreamProvider = StreamProvider<List<Map<String, dynamic>>>((
  ref,
) {
  final database = ref.watch(databaseServiceProvider);
  return database.getPlaylists();
});

// Playlist songs provider
final playlistSongsProvider = StreamProvider.family<List<Song>, String>((
  ref,
  playlistId,
) {
  final database = ref.watch(databaseServiceProvider);
  return database.getPlaylistSongs(playlistId);
});

// ==================== LISTENING HISTORY PROVIDERS ====================

// Listening history provider
final listeningHistoryProvider = StreamProvider<List<Map<String, dynamic>>>((
  ref,
) {
  final database = ref.watch(databaseServiceProvider);
  return database.getHistory();
});

// ==================== STATE MANAGEMENT PROVIDERS ====================

// Loading state provider for auth operations
final authLoadingProvider = StateProvider<bool>((ref) => false);

// Error message provider
final authErrorProvider = StateProvider<String?>((ref) => null);

// Sign in provider
final signInProvider = FutureProvider.family<UserCredential?, SignInParams>((
  ref,
  params,
) async {
  final authService = ref.watch(authServiceProvider);
  final database = ref.watch(databaseServiceProvider);

  ref.read(authLoadingProvider.notifier).state = true;
  ref.read(authErrorProvider.notifier).state = null;

  try {
    UserCredential? credential;

    switch (params.method) {
      case SignInMethod.email:
        credential = await authService.signInWithEmail(
          email: params.email!,
          password: params.password!,
        );
        break;
      case SignInMethod.google:
        credential = await authService.signInWithGoogle();
        break;
    }

    if (credential?.user != null) {
      // Create/update user profile in Firestore
      await database.createUserProfile(
        userId: credential!.user!.uid,
        email: credential.user!.email ?? '',
        displayName: credential.user!.displayName,
        photoURL: credential.user!.photoURL,
      );
    }

    ref.read(authLoadingProvider.notifier).state = false;
    return credential;
  } catch (e) {
    ref.read(authLoadingProvider.notifier).state = false;
    final errorMsg = authService.getErrorMessage(e);
    ref.read(authErrorProvider.notifier).state = errorMsg;
    rethrow;
  }
});

// Sign up provider
final signUpProvider = FutureProvider.family<UserCredential?, SignUpParams>((
  ref,
  params,
) async {
  final authService = ref.watch(authServiceProvider);
  final database = ref.watch(databaseServiceProvider);

  ref.read(authLoadingProvider.notifier).state = true;
  ref.read(authErrorProvider.notifier).state = null;

  try {
    final credential = await authService.signUpWithEmail(
      email: params.email,
      password: params.password,
      displayName: params.displayName,
    );

    if (credential?.user != null) {
      // Create user profile in Firestore
      await database.createUserProfile(
        userId: credential!.user!.uid,
        email: params.email,
        displayName: params.displayName,
      );
    }

    ref.read(authLoadingProvider.notifier).state = false;
    return credential;
  } catch (e) {
    ref.read(authLoadingProvider.notifier).state = false;
    final errorMsg = authService.getErrorMessage(e);
    ref.read(authErrorProvider.notifier).state = errorMsg;
    rethrow;
  }
});

// ==================== HELPER CLASSES ====================

enum SignInMethod { email, google }

class SignInParams {
  final SignInMethod method;
  final String? email;
  final String? password;

  SignInParams({required this.method, this.email, this.password});
}

class SignUpParams {
  final String email;
  final String password;
  final String? displayName;

  SignUpParams({required this.email, required this.password, this.displayName});
}
