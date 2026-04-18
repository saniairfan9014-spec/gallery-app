import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/supabase_service.dart';
import 'add_image_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SupabaseService service = SupabaseService();
  List albums = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadAlbums();
  }

  Future<void> loadAlbums() async {
    setState(() => isLoading = true);
    final data = await service.getAlbumsWithImages();

    // Check if there is at least one album; if not, create "Unknown Album"
    if (data.isEmpty) {
      final unknownId = await service.addAlbum("Unknown Album");
      if (unknownId != null) {
        final newData = await service.getAlbumsWithImages();
        setState(() {
          albums = newData;
          isLoading = false;
        });
        return;
      }
    }

    setState(() {
      albums = data;
      isLoading = false;
    });
  }

  void openAlbum(Map<String, dynamic> album) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AlbumImagesScreen(album: album),
      ),
    ).then((_) => loadAlbums());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Gallery"),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // Open Add Image screen
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddImageScreen()),
          );
          // Reload albums after adding image
          loadAlbums();
        },
        backgroundColor: Colors.teal,
        child: const Icon(Icons.add),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : albums.isEmpty
          ? const Center(child: Text("No albums found"))
          : ListView.builder(
        padding: const EdgeInsets.all(10),
        itemCount: albums.length,
        itemBuilder: (context, index) {
          final album = albums[index];
          final images = album['images'] as List<dynamic>? ?? [];
          return GestureDetector(
            onTap: () => openAlbum(album),
            child: Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    color: Colors.grey[200],
                    child: Text(
                      album['name'] ?? 'Unnamed Album',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  images.isNotEmpty
                      ? SizedBox(
                    height: 120,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.all(8),
                      itemCount: images.length,
                      itemBuilder: (_, imgIndex) {
                        final img = images[imgIndex];
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Image.network(
                            img['path'] ?? '',
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                            const Icon(Icons.broken_image),
                          ),
                        );
                      },
                    ),
                  )
                      : const Padding(
                    padding: EdgeInsets.all(10),
                    child: Text(
                      'No images in this album',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── ALBUM IMAGES SCREEN ─────────────────────────────────────
class AlbumImagesScreen extends StatelessWidget {
  final Map<String, dynamic> album;

  const AlbumImagesScreen({super.key, required this.album});

  @override
  Widget build(BuildContext context) {
    final images = album['images'] as List<dynamic>? ?? [];
    return Scaffold(
      appBar: AppBar(title: Text(album['name'] ?? 'Album'), backgroundColor: Colors.teal),
      body: images.isEmpty
          ? const Center(child: Text("No images in this album"))
          : GridView.builder(
        padding: const EdgeInsets.all(10),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: images.length,
        itemBuilder: (_, index) {
          final img = images[index];
          return Image.network(
            img['path'] ?? '',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, size: 40),
          );
        },
      ),
    );
  }
}