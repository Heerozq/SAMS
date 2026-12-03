class WeatherData {
  final double temperature;
  final double feelsLike;
  final int humidity;
  final String condition;
  final String icon;
  final double windSpeed;
  final String cityName;
  
  WeatherData({
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.condition,
    required this.icon,
    required this.windSpeed,
    required this.cityName,
  });
  
  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      temperature: (json['main']['temp'] ?? 0).toDouble(),
      feelsLike: (json['main']['feels_like'] ?? 0).toDouble(),
      humidity: (json['main']['humidity'] ?? 0).toInt(),
      condition: json['weather'][0]['main'] ?? 'Unknown',
      icon: json['weather'][0]['icon'] ?? '01d',
      windSpeed: (json['wind']['speed'] ?? 0).toDouble(),
      cityName: json['name'] ?? 'Unknown',
    );
  }
  
  factory WeatherData.demo() {
    return WeatherData(
      temperature: 28.5,
      feelsLike: 30.2,
      humidity: 65,
      condition: 'Partly Cloudy',
      icon: '02d',
      windSpeed: 12.5,
      cityName: 'Ahmedabad',
    );
  }
  
  String get iconUrl => 'https://openweathermap.org/img/wn/$icon@2x.png';
}

class DailyForecast {
  final DateTime date;
  final double tempMax;
  final double tempMin;
  final String condition;
  final String icon;
  
  DailyForecast({
    required this.date,
    required this.tempMax,
    required this.tempMin,
    required this.condition,
    required this.icon,
  });
  
  factory DailyForecast.fromJson(Map<String, dynamic> json) {
    return DailyForecast(
      date: DateTime.fromMillisecondsSinceEpoch(json['dt'] * 1000),
      tempMax: (json['main']['temp_max'] ?? 0).toDouble(),
      tempMin: (json['main']['temp_min'] ?? 0).toDouble(),
      condition: json['weather'][0]['main'] ?? 'Unknown',
      icon: json['weather'][0]['icon'] ?? '01d',
    );
  }
  
  static List<DailyForecast> demoList() {
    final now = DateTime.now();
    final conditions = ['Sunny', 'Cloudy', 'Rain', 'Sunny', 'Partly Cloudy', 'Sunny', 'Cloudy'];
    final icons = ['01d', '03d', '10d', '01d', '02d', '01d', '03d'];
    
    return List.generate(7, (i) => DailyForecast(
      date: now.add(Duration(days: i)),
      tempMax: 30 + (i % 3).toDouble(),
      tempMin: 22 + (i % 2).toDouble(),
      condition: conditions[i],
      icon: icons[i],
    ));
  }
}
