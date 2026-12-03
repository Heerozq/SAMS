import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/sensor_data.dart';
import '../services/ai_service.dart';

class SensorProvider extends ChangeNotifier {
  static const String defaultIp = "10.72.196.38";
  static const int defaultPort = 80;
  static const int maxDataPoints = 50;

  String _nodeMcuIp = defaultIp;
  int _port = defaultPort;
  bool _isConnected = false;
  String _lastError = '';
  SensorData? _currentData;
  Timer? _fetchTimer;

  // Historical data for charts
  final List<SensorDataPoint> _temperatureHistory = [];
  final List<SensorDataPoint> _humidityHistory = [];
  final List<SensorDataPoint> _moistureHistory = [];
  final List<SensorDataPoint> _heatIndexHistory = [];

  String _apiKey = '';
  String get apiKey => _apiKey;

  // Getters
  bool get isConnected => _isConnected;
  String get lastError => _lastError;
  SensorData? get currentData => _currentData;
  String get nodeMcuIp => _nodeMcuIp;
  int get port => _port;

  List<SensorDataPoint> get temperatureHistory => _temperatureHistory;
  List<SensorDataPoint> get humidityHistory => _humidityHistory;
  List<SensorDataPoint> get moistureHistory => _moistureHistory;
  List<SensorDataPoint> get heatIndexHistory => _heatIndexHistory;

  SensorProvider() {
    // Start with demo data for UI preview
    _currentData = SensorData.demo();
    _generateDemoHistory();
    startFetching();
  }

  void _generateDemoHistory() {
    final now = DateTime.now();
    for (int i = 30; i >= 0; i--) {
      final time = now.subtract(Duration(seconds: i * 2));
      _temperatureHistory.add(SensorDataPoint(time, 25 + (i % 5) + (i * 0.1)));
      _humidityHistory.add(SensorDataPoint(time, 60 + (i % 10)));
      _moistureHistory.add(SensorDataPoint(time, 40 + (i % 15)));
      _heatIndexHistory.add(SensorDataPoint(time, 27 + (i % 5) + (i * 0.05)));
    }
  }

  void updateConnection(String ip, int port) {
    _nodeMcuIp = ip;
    _port = port;
    notifyListeners();
  }

  void updateApiKey(String key) {
    _apiKey = key;
    AIService.setApiKey(key);
    notifyListeners();
  }

  void startFetching() {
    _fetchTimer?.cancel();
    _fetchTimer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => fetchData(),
    );
  }

  void stopFetching() {
    _fetchTimer?.cancel();
  }

  Future<void> fetchData() async {
    try {
      final url = Uri.parse('http://$_nodeMcuIp:$_port/');
      final response = await http.get(url).timeout(
        const Duration(seconds: 8),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _currentData = SensorData.fromJson(data);
        _isConnected = true;
        _lastError = '';

        // Add to history
        final now = DateTime.now();
        _addToHistory(_temperatureHistory, SensorDataPoint(now, _currentData!.tempC));
        _addToHistory(_humidityHistory, SensorDataPoint(now, _currentData!.humidity));
        _addToHistory(_moistureHistory, SensorDataPoint(now, _currentData!.moisture.toDouble()));
        _addToHistory(_heatIndexHistory, SensorDataPoint(now, _currentData!.heatIndexC));
      } else {
        _isConnected = false;
        _lastError = 'HTTP ${response.statusCode}';
      }
    } on TimeoutException {
      _isConnected = false;
      _lastError = 'Connection Timeout';
    } catch (e) {
      _isConnected = false;
      _lastError = e.toString().length > 30 
          ? '${e.toString().substring(0, 30)}...' 
          : e.toString();
    }
    notifyListeners();
  }

  void _addToHistory(List<SensorDataPoint> history, SensorDataPoint point) {
    history.add(point);
    if (history.length > maxDataPoints) {
      history.removeAt(0);
    }
  }

  @override
  void dispose() {
    _fetchTimer?.cancel();
    super.dispose();
  }
}
