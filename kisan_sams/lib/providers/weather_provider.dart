import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import '../models/weather_data.dart';

class WeatherProvider extends ChangeNotifier {
  // Open-Meteo: Free, no API key required
  static const String _baseUrl = 'https://api.open-meteo.com/v1/forecast';
  // Reverse geocoding for city name
  static const String _geocodeUrl = 'https://nominatim.openstreetmap.org/reverse';
  
  WeatherData? _currentWeather;
  List<DailyForecast> _forecast = [];
  bool _isLoading = false;
  String _error = '';
  String _cityName = 'Your Location';
  bool _locationGranted = false;
  
  // Default location (Ahmedabad — fallback)
  double _latitude = 23.0225;
  double _longitude = 72.5714;
  
  WeatherData? get currentWeather => _currentWeather;
  List<DailyForecast> get forecast => _forecast;
  bool get isLoading => _isLoading;
  String get error => _error;
  bool get locationGranted => _locationGranted;
  
  WeatherProvider() {
    _currentWeather = WeatherData.demo();
    _forecast = DailyForecast.demoList();
    _initLocation();
  }
  
  /// Try to get GPS location, then fetch weather
  Future<void> _initLocation() async {
    await _fetchLocation();
    await fetchWeather();
  }
  
  /// Request GPS location
  Future<void> _fetchLocation() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _locationGranted = false;
        return;
      }
      
      // Check permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _locationGranted = false;
          return;
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        _locationGranted = false;
        return;
      }
      
      // Get current position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
        timeLimit: const Duration(seconds: 10),
      );
      
      _latitude = position.latitude;
      _longitude = position.longitude;
      _locationGranted = true;
      
      // Get city name from coordinates
      await _fetchCityName();
      
    } catch (e) {
      // Use default Ahmedabad location on error
      _locationGranted = false;
    }
  }
  
  /// Reverse geocode to get city/district name
  Future<void> _fetchCityName() async {
    try {
      final url = Uri.parse(
        '$_geocodeUrl?lat=$_latitude&lon=$_longitude&format=json&zoom=10'
      );
      final response = await http.get(url, headers: {
        'User-Agent': 'KisanSAMS/1.0',
      }).timeout(const Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final address = data['address'] ?? {};
        // Try city, then town, then district, then state
        _cityName = address['city'] ?? 
                    address['town'] ?? 
                    address['county'] ?? 
                    address['state_district'] ?? 
                    address['state'] ?? 
                    'Your Location';
      }
    } catch (_) {
      _cityName = _locationGranted ? 'Your Location' : 'Ahmedabad';
    }
  }
  
  void updateLocation(double lat, double lon) {
    _latitude = lat;
    _longitude = lon;
    _locationGranted = true;
    _fetchCityName();
    fetchWeather();
  }
  
  /// Refresh location and weather
  Future<void> refreshWithLocation() async {
    await _fetchLocation();
    await fetchWeather();
  }
  
  Future<void> fetchWeather() async {
    _isLoading = true;
    _error = '';
    notifyListeners();
    
    try {
      final url = Uri.parse(
        '$_baseUrl?latitude=$_latitude&longitude=$_longitude'
        '&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m'
        '&daily=weather_code,temperature_2m_max,temperature_2m_min'
        '&timezone=auto&forecast_days=7'
      );
      
      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Parse current weather
        final current = data['current'];
        final weatherCode = current['weather_code'] as int;
        
        _currentWeather = WeatherData(
          temperature: (current['temperature_2m'] ?? 0).toDouble(),
          feelsLike: (current['apparent_temperature'] ?? 0).toDouble(),
          humidity: (current['relative_humidity_2m'] ?? 0).toInt(),
          condition: _getConditionFromCode(weatherCode),
          icon: _getIconFromCode(weatherCode),
          windSpeed: (current['wind_speed_10m'] ?? 0).toDouble(),
          cityName: _cityName,
        );
        
        // Parse 7-day forecast
        final daily = data['daily'];
        final dates = daily['time'] as List;
        final maxTemps = daily['temperature_2m_max'] as List;
        final minTemps = daily['temperature_2m_min'] as List;
        final codes = daily['weather_code'] as List;
        
        _forecast = List.generate(dates.length, (i) {
          final code = (codes[i] as num).toInt();
          return DailyForecast(
            date: DateTime.parse(dates[i]),
            tempMax: (maxTemps[i] as num).toDouble(),
            tempMin: (minTemps[i] as num).toDouble(),
            condition: _getConditionFromCode(code),
            icon: _getIconFromCode(code),
          );
        });
      } else {
        _error = 'HTTP ${response.statusCode}';
      }
    } catch (e) {
      _error = e.toString();
      _currentWeather ??= WeatherData.demo();
      if (_forecast.isEmpty) _forecast = DailyForecast.demoList();
    }
    
    _isLoading = false;
    notifyListeners();
  }
  
  // WMO Weather Code to readable condition
  static String _getConditionFromCode(int code) {
    if (code == 0) return 'Clear Sky';
    if (code <= 3) return 'Partly Cloudy';
    if (code <= 49) return 'Foggy';
    if (code <= 59) return 'Drizzle';
    if (code <= 69) return 'Rain';
    if (code <= 79) return 'Snow';
    if (code <= 84) return 'Rain Showers';
    if (code <= 86) return 'Snow Showers';
    if (code >= 95) return 'Thunderstorm';
    return 'Cloudy';
  }
  
  static String _getIconFromCode(int code) {
    if (code == 0) return '01d';
    if (code <= 3) return '02d';
    if (code <= 49) return '50d';
    if (code <= 69) return '10d';
    if (code <= 79) return '13d';
    if (code <= 86) return '13d';
    if (code >= 95) return '11d';
    return '03d';
  }
  
  // Farming recommendations based on weather
  String get farmingRecommendation {
    if (_currentWeather == null) return '';
    
    final temp = _currentWeather!.temperature;
    final humidity = _currentWeather!.humidity;
    final condition = _currentWeather!.condition.toLowerCase();
    
    if (condition.contains('rain') || condition.contains('drizzle') || condition.contains('thunder')) {
      return 'Rain expected. Avoid pesticide spraying today.';
    } else if (temp > 35) {
      return 'High temperature. Irrigate crops early morning or evening.';
    } else if (temp < 10) {
      return 'Cold weather. Protect sensitive crops from frost.';
    } else if (humidity > 80) {
      return 'High humidity. Watch for fungal diseases.';
    } else {
      return 'Good conditions for field work.';
    }
  }
}
