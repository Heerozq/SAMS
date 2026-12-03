import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:hive_flutter/hive_flutter.dart';
import '../models/sensor_data.dart';
import '../models/system_alert.dart';
import '../widgets/alert_banner.dart'; // For AlertType
import '../services/notification_service.dart';

class SensorProvider extends ChangeNotifier {
  static const String defaultIp = "192.168.1.100";
  static const int defaultPort = 80;
  static const int maxDataPoints = 50;

  String _nodeMcuIp = defaultIp;
  int _port = defaultPort;
  bool _isConnected = false;
  String _lastError = '';
  SensorData? _currentData;
  Timer? _fetchTimer;
  
  final NotificationService _notificationService = NotificationService();

  // Historical data for charts
  final List<SensorDataPoint> _temperatureHistory = [];
  final List<SensorDataPoint> _humidityHistory = [];
  final List<SensorDataPoint> _moistureHistory = [];
  final List<SensorDataPoint> _heatIndexHistory = [];
  
  // IoT Alerts
  List<SystemAlert> _activeAlerts = [];
  DateTime? _lastRainTime;

  // Getters
  bool get isConnected => _isConnected;
  String get lastError => _lastError;
  SensorData? get currentData => _currentData;
  String get nodeMcuIp => _nodeMcuIp;
  int get port => _port;
  List<SystemAlert> get activeAlerts => _activeAlerts;

  List<SensorDataPoint> get temperatureHistory => _temperatureHistory;
  List<SensorDataPoint> get humidityHistory => _humidityHistory;
  List<SensorDataPoint> get moistureHistory => _moistureHistory;
  List<SensorDataPoint> get heatIndexHistory => _heatIndexHistory;

  SensorProvider() {
    _loadSettings();
    _currentData = SensorData.demo();
    _generateDemoHistory();
    startFetching();
  }

  /// Load saved IP settings from Hive
  void _loadSettings() {
    final box = Hive.box('settings');
    _nodeMcuIp = box.get('nodeMcuIp', defaultValue: defaultIp);
    _port = box.get('nodeMcuPort', defaultValue: defaultPort);
  }

  /// Save IP settings to Hive
  Future<void> _saveSettings() async {
    final box = Hive.box('settings');
    await box.put('nodeMcuIp', _nodeMcuIp);
    await box.put('nodeMcuPort', _port);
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
    _saveSettings();
    // Restart fetching with new connection
    stopFetching();
    startFetching();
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
        
        _evaluateAlerts();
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

  void _evaluateAlerts() {
    if (_currentData == null) return;
    
    final data = _currentData!;
    final List<SystemAlert> newAlerts = [];
    
    // Track rain stopping
    if (data.isRaining) {
      _lastRainTime = DateTime.now();
    }
    
    // 1 & 2: Soil Moisture
    if (data.moisture < 20) {
      newAlerts.add(SystemAlert(
        id: 'soil_critical_dry', title: 'Soil Too Dry', 
        message: 'Irrigate immediately! Crops are water-stressed.', type: AlertType.error));
    } else if (data.moisture <= 35) {
      newAlerts.add(SystemAlert(
        id: 'soil_dry', title: 'Soil Getting Dry', 
        message: 'Consider irrigation within 12 hours.', type: AlertType.warning));
    }
    
    // 3 & 4: Heat
    if (data.tempC > 40) {
      newAlerts.add(SystemAlert(
        id: 'extreme_heat', title: 'Extreme Heat', 
        message: 'Extreme heat! Apply mulch, irrigate in evening, provide shade.', type: AlertType.error));
    } else if (data.tempC > 35) {
      newAlerts.add(SystemAlert(
        id: 'high_heat', title: 'High Temperature', 
        message: 'Avoid mid-day field work. Irrigate early morning/evening.', type: AlertType.warning));
    }
    
    // 5 & 6: Cold
    if (data.tempC < 5) {
      newAlerts.add(SystemAlert(
        id: 'frost_risk', title: 'Frost Risk', 
        message: 'Frost danger! Cover seedlings. Irrigate before sunset.', type: AlertType.info));
    } else if (data.tempC < 10) {
      newAlerts.add(SystemAlert(
        id: 'cold_stress', title: 'Cold Stress', 
        message: 'Cold weather — protect sensitive crops.', type: AlertType.warning));
    }
    
    // 7: Fungal Risk
    if (data.humidity > 85 && data.tempC > 25) {
      newAlerts.add(SystemAlert(
        id: 'fungal_risk', title: 'Fungal Disease Risk', 
        message: 'High humidity & warm temps. Monitor crops for leaf spots.', type: AlertType.warning));
    }
    
    // 10: Heat Index
    if (data.heatIndexC > 45) {
      newAlerts.add(SystemAlert(
        id: 'heat_index', title: 'Heat Index Danger', 
        message: 'Dangerous heat index! Avoid field work. Risk of heat stroke.', type: AlertType.error));
    }
    
    // 8, 9, 11, 12: Rain and Water
    if (data.isRaining) {
      if (data.moisture > 90) {
        newAlerts.add(SystemAlert(
          id: 'waterlogging', title: 'Waterlogging Risk', 
          message: 'Waterlogging risk! Open drainage channels immediately.', type: AlertType.error));
      } else {
        newAlerts.add(SystemAlert(
          id: 'raining', title: 'Rain Detected', 
          message: 'Rain active — do NOT spray pesticides.', type: AlertType.info));
      }
    } else {
      // Check post-rain window
      if (_lastRainTime != null && DateTime.now().difference(_lastRainTime!).inHours < 2) {
        newAlerts.add(SystemAlert(
          id: 'post_rain', title: 'Post-Rain Window', 
          message: 'Rain stopped. Good time for fertilizer application.', type: AlertType.info));
      }
      
      // 11. Optimal Conditions (Not too hot/cold, good moisture, no rain)
      if (data.moisture >= 40 && data.moisture <= 80 && 
          data.tempC >= 20 && data.tempC <= 30 &&
          !data.isRaining) {
        newAlerts.add(SystemAlert(
          id: 'optimal', title: 'Optimal Conditions', 
          message: 'Perfect conditions for sowing/transplanting!', type: AlertType.info));
      }
    }
    
    // Show system notifications for major alerts
    for (var alert in newAlerts) {
      if (alert.type == AlertType.error || alert.type == AlertType.warning) {
        _notificationService.showIoTAlert(alert);
      }
    }
    
    _activeAlerts = newAlerts;
  }

  // Alert checks (legacy)
  bool get isSoilDry => _currentData != null && _currentData!.moisture < 30;
  bool get isTemperatureHigh => _currentData != null && _currentData!.tempC > 35;
  bool get isRaining => _currentData?.isRaining ?? false;

  @override
  void dispose() {
    _fetchTimer?.cancel();
    super.dispose();
  }
}
