class DetectionRecord {
  final String id;
  final String type;
  final double confidence;
  final DateTime timestamp;
  final String imageUrl;

  DetectionRecord({
    required this.id,
    required this.type,
    required this.confidence,
    required this.timestamp,
    required this.imageUrl,
  });
}
