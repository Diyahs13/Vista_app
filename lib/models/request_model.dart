enum RequestStatus { inProgress, completed }

class RequestModel {
  final String id;
  final String title;
  final String address;
  final RequestStatus status;
  final DateTime updatedAt;
  final double latitude;  // CRITICAL: Must have latitude
  final double longitude; // CRITICAL: Must have longitude

  RequestModel({
    required this.id,
    required this.title,
    required this.address,
    required this.status,
    required this.updatedAt,
    required this.latitude,
    required this.longitude,
  });
}
