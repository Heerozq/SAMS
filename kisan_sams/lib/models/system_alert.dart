import '../widgets/alert_banner.dart';

class SystemAlert {
  final String id;
  final String title;
  final String message;
  final AlertType type;
  final DateTime timestamp;

  SystemAlert({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}
