import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';

// Simple playlist model
class Playlist {
  final String id;
  final String name;
  final String? coverUrl;
  final int songCount;

  Playlist({
    required this.id,
    required this.name,
    this.coverUrl,
    required this.songCount,
  });
}

// Provider for liked songs
final likedSongsProvider = StateProvider<Set<String>>((ref) => {});

// Provider for playlists
final playlistsProvider = StateProvider<List<Playlist>>(
  (ref) => [
    Playlist(id: '1', name: 'Liked Songs', songCount: 0),
    Playlist(id: '2', name: 'My Favorites', songCount: 0),
  ],
);

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Your Library',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(icon: const Icon(LucideIcons.search), onPressed: () {}),
          IconButton(
            icon: const Icon(LucideIcons.plus),
            onPressed: _showCreatePlaylistDialog,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.secondary,
          labelColor: AppColors.secondary,
          unselectedLabelColor: Colors.white54,
          tabs: const [
            Tab(text: 'Playlists'),
            Tab(text: 'Artists'),
            Tab(text: 'Albums'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildPlaylistsTab(), _buildArtistsTab(), _buildAlbumsTab()],
      ),
    );
  }

  Widget _buildPlaylistsTab() {
    final playlists = ref.watch(playlistsProvider);
    final likedSongs = ref.watch(likedSongsProvider);

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: playlists.length,
      itemBuilder: (context, index) {
        final playlist = playlists[index];
        final isLikedSongs = playlist.id == '1';
        final displayCount = isLikedSongs
            ? likedSongs.length
            : playlist.songCount;

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
          leading: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              gradient: isLikedSongs
                  ? LinearGradient(
                      colors: [AppColors.accent, AppColors.primary],
                    )
                  : LinearGradient(colors: [AppColors.surface, AppColors.card]),
            ),
            child: Icon(
              isLikedSongs ? Icons.favorite : LucideIcons.music,
              color: Colors.white,
              size: 28,
            ),
          ),
          title: Text(
            playlist.name,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          subtitle: Text(
            '$displayCount song${displayCount != 1 ? 's' : ''}',
            style: const TextStyle(color: Colors.white54),
          ),
          trailing: IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white54),
            onPressed: () {
              _showPlaylistOptions(playlist);
            },
          ),
          onTap: () {
            // TODO: Navigate to playlist detail screen
          },
        );
      },
    );
  }

  Widget _buildArtistsTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.mic2, size: 64, color: Colors.white24),
          const SizedBox(height: 16),
          const Text(
            'No artists yet',
            style: TextStyle(color: Colors.white54, fontSize: 16),
          ),
          const SizedBox(height: 8),
          const Text(
            'Play some music to see your artists here',
            style: TextStyle(color: Colors.white38, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildAlbumsTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.disc, size: 64, color: Colors.white24),
          const SizedBox(height: 16),
          const Text(
            'No albums yet',
            style: TextStyle(color: Colors.white54, fontSize: 16),
          ),
          const SizedBox(height: 8),
          const Text(
            'Play some music to see your albums here',
            style: TextStyle(color: Colors.white38, fontSize: 12),
          ),
        ],
      ),
    );
  }

  void _showCreatePlaylistDialog() {
    final TextEditingController nameController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Create Playlist',
          style: TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: nameController,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Playlist name',
            hintStyle: const TextStyle(color: Colors.white38),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white24),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.secondary),
            ),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white54),
            ),
          ),
          TextButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                final newPlaylist = Playlist(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text,
                  songCount: 0,
                );
                ref.read(playlistsProvider.notifier).state = [
                  ...ref.read(playlistsProvider),
                  newPlaylist,
                ];
                Navigator.pop(context);
              }
            },
            child: Text('Create', style: TextStyle(color: AppColors.secondary)),
          ),
        ],
      ),
    );
  }

  void _showPlaylistOptions(Playlist playlist) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.edit, color: Colors.white),
              title: const Text(
                'Rename',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement rename
              },
            ),
            if (playlist.id != '1') // Can't delete Liked Songs
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.redAccent),
                title: const Text(
                  'Delete',
                  style: TextStyle(color: Colors.redAccent),
                ),
                onTap: () {
                  ref.read(playlistsProvider.notifier).state = ref
                      .read(playlistsProvider)
                      .where((p) => p.id != playlist.id)
                      .toList();
                  Navigator.pop(context);
                },
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
