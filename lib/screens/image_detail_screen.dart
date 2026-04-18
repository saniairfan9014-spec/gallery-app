import 'package:flutter/material.dart';

class ImageDetailScreen extends StatelessWidget {
  const ImageDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Image Detail")),

      body: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              color: Colors.grey[300],
              child: const Icon(Icons.image, size: 100),
            ),
          ),

          const Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                Text("Image Title", style: TextStyle(fontSize: 18)),
                SizedBox(height: 5),
                Text("Album: Family"),
              ],
            ),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: () {},
                child: const Text("Edit"),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("Delete"),
              ),
            ],
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}