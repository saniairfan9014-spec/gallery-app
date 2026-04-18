import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';

class SupabaseService {
  final supabase = Supabase.instance.client;

  // -----------------------------
  // Images & Albums
  // -----------------------------
  Future<List<Map<String, dynamic>>> getImages({int? albumId}) async {
    try {
      var query = supabase.from('images').select();
      if (albumId != null) query = query.eq('album_id', albumId);
      final data = await query;
      debugPrint("[DEBUG] getImages: fetched ${data.length} items");
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      debugPrint("[ERROR] getImages failed: $e");
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getAlbums() async {
    try {
      final data = await supabase.from('albums').select();
      debugPrint("[DEBUG] getAlbums: fetched ${data.length} albums -> $data");
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      debugPrint("[ERROR] getAlbums failed: $e");
      return [];
    }
  }

  Future<int?> addAlbum(String name) async {
    try {
      debugPrint("[DEBUG] Creating new album: $name");
      final response = await supabase
          .from('albums')
          .insert({'name': name})
          .select(); // returns inserted row(s)
      if (response != null && response.isNotEmpty) {
        final id = response[0]['id'] as int;
        debugPrint("[DEBUG] New album created with id: $id");
        return id;
      }
      debugPrint("[WARN] addAlbum returned empty response");
      return null;
    } catch (e) {
      debugPrint("[ERROR] addAlbum failed: $e");
      return null;
    }
  }

  Future<void> addImage(String url, String title, int? albumId) async {
    try {
      // Auto-create "Unknown Album" if albumId is null
      if (albumId == null) {
        final albums = await getAlbums();
        final unknownAlbum = albums.firstWhere(
              (a) => a['name'] == 'Unknown Album',
          orElse: () => {},
        );
        if (unknownAlbum.isEmpty) {
          albumId = await addAlbum('Unknown Album');
        } else {
          albumId = unknownAlbum['id'] as int;
        }
      }

      await supabase.from('images').insert({
        'path': url,
        'title': title,
        'album_id': albumId,
      });
      debugPrint("[DEBUG] Image added: $title to albumId: $albumId");
    } catch (e) {
      debugPrint("[ERROR] addImage failed: $e");
    }
  }

  Future<String?> uploadImage(Uint8List bytes, String fileName) async {
    try {
      final uniqueName = '$fileName-${DateTime.now().millisecondsSinceEpoch}';
      await supabase.storage.from('images').uploadBinary(uniqueName, bytes);

      // getPublicUrl returns a String directly
      final url = supabase.storage.from('images').getPublicUrl(uniqueName);
      debugPrint("[DEBUG] Image uploaded: $uniqueName, url: $url");
      return url;
    } catch (e) {
      debugPrint("[ERROR] Storage upload failed: $e");
      return null;
    }
  }

  Future<void> deleteImage(int id) async {
    try {
      await supabase.from('images').delete().eq('id', id);
      debugPrint("[DEBUG] Image deleted: id $id");
    } catch (e) {
      debugPrint("[ERROR] deleteImage failed: $e");
    }
  }

  Future<List<Map<String, dynamic>>> getAlbumsWithImages() async {
    try {
      // FIX: use relationship alias so images fetch correctly
      final data = await supabase
          .from('albums')
          .select('id, name, images:images(id, path, title)')
          .order('id', ascending: true);
      debugPrint("[DEBUG] getAlbumsWithImages: $data");
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      debugPrint("[ERROR] getAlbumsWithImages failed: $e");
      return [];
    }
  }

  // -----------------------------
// Users Table Functions
// -----------------------------
  Future<Map<String, dynamic>?> getUser() async {
    try {
      final data = await supabase.from('users').select().limit(1);
      if (data.isNotEmpty) {
        debugPrint("[DEBUG] getUser fetched: ${data[0]}");
        return data[0] as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      debugPrint("[ERROR] getUser failed: $e");
      return null;
    }
  }

  Future<int?> addUser(Map<String, dynamic> userData) async {
    try {
      final response = await supabase
          .from('users')
          .insert(userData)
          .select();
      if (response != null && response.isNotEmpty) {
        debugPrint("[DEBUG] User added: ${response[0]}");
        return response[0]['id'] as int;
      }
      return null;
    } catch (e) {
      debugPrint("[ERROR] addUser failed: $e");
      return null;
    }
  }

  Future<void> updateUser(int id, Map<String, dynamic> userData) async {
    try {
      await supabase
          .from('users')
          .update({
        ...userData,
        'updated_at': DateTime.now().toIso8601String(),
      })
          .eq('id', id);
      debugPrint("[DEBUG] User updated: id $id");
    } catch (e) {
      debugPrint("[ERROR] updateUser failed: $e");
    }
  }

  Future<Map<String, dynamic>> getUserStats() async {
    try {
      final images = await supabase.from('images').select('id');
      final albums = await supabase.from('albums').select('id');
      return {
        'images': images.length,
        'albums': albums.length,
      };
    } catch (e) {
      debugPrint("[ERROR] getUserStats failed: $e");
      return {'images': 0, 'albums': 0};
    }
  }
}