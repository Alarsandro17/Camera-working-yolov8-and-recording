import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:web_socket_channel/web_socket_channel.dart';
import 'recordings_screen.dart';
import '../screens/widgets/detection_painter.dart';

class DetectionViewer extends StatefulWidget {
  const DetectionViewer({super.key});

  @override
  State<DetectionViewer> createState() => _DetectionViewerState();
}

class _DetectionViewerState extends State<DetectionViewer> {
  final String wsUrl = 'ws://192.168.1.30:8000/ws/detect';
  final String cameraUrl = 'http://192.168.1.20:8080/shot.jpg';

  late final WebSocketChannel channel;
  List<dynamic> detections = [];
  Uint8List? currentFrame;
  Timer? frameTimer;

  final double originalWidth = 640;
  final double originalHeight = 480;

  @override
  void initState() {
    super.initState();

    channel = WebSocketChannel.connect(Uri.parse(wsUrl));

    channel.stream.listen((data) {
      try {
        final decoded = jsonDecode(data);
        setState(() {
          detections = decoded['detections'] ?? [];
        });
      } catch (e) {
        debugPrint('❌ Error parsing detections: $e');
      }
    }, onError: (error) {
      debugPrint('❌ Error WS: $error');
    });

    frameTimer = Timer.periodic(const Duration(milliseconds: 200), (_) async {
      try {
        final response = await http.get(Uri.parse(cameraUrl));
        if (response.statusCode == 200) {
          setState(() {
            currentFrame = response.bodyBytes;
          });
        }
      } catch (e) {
        debugPrint('⚠️ Error cargando imagen: $e');
      }
    });
  }

  @override
  void dispose() {
    frameTimer?.cancel();
    channel.sink.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        centerTitle: true,
        title: const Text(
          '🔫 Detección YOLOv8 - Sentry',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.video_library_rounded, color: Colors.redAccent),
            tooltip: "Ver grabaciones",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RecordingsScreen()),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: currentFrame == null
            ? const Text(
          "Cargando stream...",
          style: TextStyle(color: Colors.white70),
        )
            : AspectRatio(
          aspectRatio: originalWidth / originalHeight,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.memory(currentFrame!, fit: BoxFit.cover),
              CustomPaint(
                painter: DetectionPainter(
                  detections,
                  originalWidth: originalWidth,
                  originalHeight: originalHeight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
