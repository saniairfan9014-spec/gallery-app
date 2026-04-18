import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import 'full_gallery_screen.dart';
import 'full_image.dart';

class AlbumImagesScreen extends StatefulWidget {
  final int albumId;
  final String albumName;

  const AlbumImagesScreen({
    super.key,
    required this.albumId,
    required this.albumName,
  });

  @override
  State<AlbumImagesScreen> createState() => _AlbumImagesScreenState();
}

class _AlbumImagesScreenState extends State<AlbumImagesScreen> {
  final SupabaseService service = SupabaseService();
  List images = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadImages();
  }

  Future<void> loadImages() async {
    final data = await service.getImages(albumId: widget.albumId);
    setState(() {
      images = data;
      isLoading = false;
    });
  }

  void openGallery(int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FullGalleryScreen(
          images: images,
          initialIndex: index,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.albumName)),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : images.isEmpty
          ? const Center(child: Text("No images in this album"))
          : GridView.builder(
        padding: const EdgeInsets.all(10),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: images.length,
        itemBuilder: (context, index) {
          final img = images[index];

          return GestureDetector(
            onTap: () => openGallery(index),
            child: Card(
              child: Image.network(
                img['path'],
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                const Icon(Icons.broken_image),
              ),
            ),
          );
        },
      ),
    );
  }
}