import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/supabase_service.dart';

class AddImageScreen extends StatefulWidget {
  const AddImageScreen({super.key});

  @override
  State<AddImageScreen> createState() => _AddImageScreenState();
}

class _AddImageScreenState extends State<AddImageScreen> {
  final SupabaseService service = SupabaseService();
  final TextEditingController _titleController = TextEditingController();

  List<Map<String, dynamic>> albums = [];
  int? selectedAlbumId;
  Uint8List? imageBytes;
  final picker = ImagePicker();
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchAlbums();
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> fetchAlbums() async {
    final data = await service.getAlbums();
    setState(() {
      albums = data;
    });
  }

  Future<void> pickImage() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        imageBytes = bytes;
      });
    }
  }

  Future<void> uploadImage() async {
    final title = _titleController.text.trim();

    if (imageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select an image")),
      );
      return;
    }
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a title")),
      );
      return;
    }
    if (selectedAlbumId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select an album")),
      );
      return;
    }

    setState(() => isLoading = true);

    final url = await service.uploadImage(imageBytes!, title);
    if (url != null) {
      await service.addImage(url, title, selectedAlbumId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Image uploaded successfully")),
        );
        // Clear form
        setState(() {
          imageBytes = null;
          selectedAlbumId = null;
        });
        _titleController.clear();
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Upload failed, please try again")),
        );
      }
    }

    if (mounted) setState(() => isLoading = false);
  }

  Future<void> createAlbumDialog() async {
    final controller = TextEditingController();
    int? newAlbumId;

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Create Album"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Album Name"),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                final id = await service.addAlbum(name);
                if (id != null) {
                  newAlbumId = id; // capture before popping
                }
                Navigator.pop(ctx);
              }
            },
            child: const Text("Create"),
          ),
        ],
      ),
    );

    // After dialog closes, update albums list and select the new album
    if (newAlbumId != null) {
      await fetchAlbums(); // refresh list so new album appears in dropdown
      setState(() {
        selectedAlbumId = newAlbumId;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Image"),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Title — use controller so we can clear it
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: "Image Title",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Album picker
            DropdownButtonFormField<int>(
              decoration: const InputDecoration(
                labelText: "Select Album",
                border: OutlineInputBorder(),
              ),
              value: selectedAlbumId,
              items: [
                ...albums.map((album) => DropdownMenuItem<int>(
                  value: album['id'] as int,
                  child: Text(album['name'] ?? 'Unnamed'),
                )),
                const DropdownMenuItem<int>(
                  value: -1,
                  child: Text("➕ Create New Album"),
                ),
              ],
              onChanged: (value) async {
                if (value == -1) {
                  // Don't setState here — let createAlbumDialog handle it
                  await createAlbumDialog();
                } else {
                  setState(() => selectedAlbumId = value);
                }
              },
            ),
            const SizedBox(height: 16),

            // Image preview
            InkWell(
              onTap: pickImage,
              child: Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.teal),
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.teal.withOpacity(0.1),
                ),
                child: imageBytes != null
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.memory(imageBytes!, fit: BoxFit.cover),
                )
                    : const Center(child: Text("Tap to select image")),
              ),
            ),
            const SizedBox(height: 24),

            // Upload button
            ElevatedButton(
              onPressed: isLoading ? null : uploadImage,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Upload Image"),
            ),
          ],
        ),
      ),
    );
  }
}