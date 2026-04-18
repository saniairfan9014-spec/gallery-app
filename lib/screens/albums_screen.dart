import 'package:flutter/material.dart';

class AlbumsScreen extends StatelessWidget {
  const AlbumsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Albums")),

      body: ListView(
        children: const [
          ListTile(
            leading: Icon(Icons.folder),
            title: Text("Family"),
          ),
          ListTile(
            leading: Icon(Icons.folder),
            title: Text("Travel"),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: add album
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}