class SensorData {
  final double humidity;
  final double tempC;
  final double tempF;
  final double heatIndexC;
  final double heatIndexF;
  final int moisture;
  final bool isRaining;
  final DateTime timestamp;

  SensorData({
    required this.humidity,
    required this.tempC,
    required this.tempF,
    required this.heatIndexC,
    required this.heatIndexF,
    required this.moisture,
    required this.isRaining,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      humidity: (json['humidity'] ?? 0).toDouble(),
      tempC: (json['tempC'] ?? 0).toDouble(),
      tempF: (json['tempF'] ?? 0).toDouble(),
      heatIndexC: (json['heatIndexC'] ?? 0).toDouble(),
      heatIndexF: (json['heatIndexF'] ?? 0).toDouble(),
      moisture: (json['moisture'] ?? 0).toInt(),
      isRaining: (json['rain'] ?? 0) == 1,
    );
  }

  factory SensorData.demo() {
    return SensorData(
      humidity: 65.0,
      tempC: 28.5,
      tempF: 83.3,
      heatIndexC: 30.2,
      heatIndexF: 86.4,
      moisture: 45,
      isRaining: false,
    );
  }
}

class SensorDataPoint {
  final DateTime time;
  final double value;

  SensorDataPoint(this.time, this.value);
}
