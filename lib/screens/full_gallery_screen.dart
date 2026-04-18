// full_gallery_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/supabase_service.dart';

class FullGalleryScreen extends StatefulWidget {
  final List images;
  final int initialIndex;

  const FullGalleryScreen({
    super.key,
    required this.images,
    required this.initialIndex,
  });

  @override
  State<FullGalleryScreen> createState() => _FullGalleryScreenState();
}

class _FullGalleryScreenState extends State<FullGalleryScreen> {
  late PageController _controller;
  late int currentIndex;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
    _controller = PageController(initialPage: currentIndex);
  }

  void showOptions() async {
    final image = widget.images[currentIndex];

    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.copy),
            title: const Text("Copy URL"),
            onTap: () => Navigator.pop(context, 'copy'),
          ),
          ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: const Text("Delete"),
            onTap: () => Navigator.pop(context, 'delete'),
          ),
        ],
      ),
    );

    if (action == 'copy') {
      Clipboard.setData(ClipboardData(text: image['path']));
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Copied")));
    }

    if (action == 'delete') {
      await SupabaseService().deleteImage(image['id']);
      setState(() {
        widget.images.removeAt(currentIndex);
      });
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final img = widget.images[currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text(img['title'] ?? ''),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: showOptions,
          )
        ],
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.images.length,
        onPageChanged: (i) => setState(() => currentIndex = i),
        itemBuilder: (_, index) {
          final image = widget.images[index];
          return InteractiveViewer(
            child: Center(
              child: Image.network(
                image['path'],
                fit: BoxFit.contain,
              ),
            ),
          );
        },
      ),
    );
  }
}