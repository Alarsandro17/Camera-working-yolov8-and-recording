import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'video_player_screen.dart';

class RecordingsScreen extends StatefulWidget {
  const RecordingsScreen({super.key});

  @override
  State<RecordingsScreen> createState() => _RecordingsScreenState();
}

class _RecordingsScreenState extends State<RecordingsScreen> {
  List<dynamic> detections = [];
  final String apiUrl = "http://192.168.1.30:8000/api/detections";

  @override
  void initState() {
    super.initState();
    loadDetections();
  }

  Future<void> loadDetections() async {
    try {
      final res = await http.get(Uri.parse(apiUrl));
      final data = jsonDecode(res.body);

      setState(() {
        detections = data["detections"];
      });
    } catch (e) {
      debugPrint("❌ Error cargando detecciones: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text("📂 Grabaciones", style: TextStyle(color: Colors.white)),
      ),
      body: detections.isEmpty
          ? const Center(child: Text("No hay grabaciones aún",
          style: TextStyle(color: Colors.white70)))
          : ListView.builder(
        itemCount: detections.length,
        itemBuilder: (context, index) {
          final item = detections[index];
          final url =
              "http://192.168.1.30:8000/videos/${item['filename']}";

          return ListTile(
            leading: const Icon(Icons.videocam, color: Colors.redAccent),
            title: Text(item["label"],
                style: const TextStyle(color: Colors.white)),
            subtitle: Text(item["timestamp"],
                style: const TextStyle(color: Colors.white70)),
            trailing: const Icon(Icons.play_arrow, color: Colors.white),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => VideoPlayerScreen(url: url),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
