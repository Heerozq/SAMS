import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/weather_provider.dart';
import '../../models/weather_data.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch weather on init
    Future.microtask(() {
      context.read<WeatherProvider>().fetchWeather();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.weather),
        actions: [
          // Location indicator
          Consumer<WeatherProvider>(
            builder: (context, provider, _) => Container(
              margin: const EdgeInsets.only(right: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: provider.locationGranted
                    ? const Color(0xFF00D68F).withOpacity(0.2)
                    : Colors.orange.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    provider.locationGranted ? Icons.gps_fixed : Icons.gps_off,
                    size: 14,
                    color: provider.locationGranted
                        ? const Color(0xFF00D68F)
                        : Colors.orange,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    provider.locationGranted ? 'GPS' : 'Default',
                    style: TextStyle(
                      fontSize: 11,
                      color: provider.locationGranted
                          ? const Color(0xFF00D68F)
                          : Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.my_location),
            tooltip: 'Refresh with GPS',
            onPressed: () => context.read<WeatherProvider>().refreshWithLocation(),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<WeatherProvider>().fetchWeather(),
          ),
        ],
      ),
      body: Consumer<WeatherProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF00D68F)),
            );
          }
          
          final weather = provider.currentWeather;
          if (weather == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cloud_off, size: 60, color: Colors.white.withOpacity(0.3)),
                  const SizedBox(height: 16),
                  Text('Unable to load weather', style: TextStyle(color: Colors.white.withOpacity(0.5))),
                ],
              ),
            );
          }
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Current Weather Card
                _buildCurrentWeatherCard(weather),
                
                const SizedBox(height: 20),
                
                // Farming Recommendation
                _buildFarmingRecommendation(provider.farmingRecommendation),
                
                const SizedBox(height: 20),
                
                // Weather Alerts
                _buildWeatherAlerts(weather),
                
                const SizedBox(height: 20),
                
                // 7-Day Forecast
                const Text(
                  '7-Day Forecast',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                _buildForecastList(provider.forecast),
                
                const SizedBox(height: 20),
                
                // Weather Details
                const Text(
                  'Weather Details',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                _buildWeatherDetails(weather),
              ],
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildCurrentWeatherCard(WeatherData weather) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF00B4D8).withOpacity(0.3),
            const Color(0xFF00D68F).withOpacity(0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF00B4D8).withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    weather.cityName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _getFormattedDate(),
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              Icon(
                _getWeatherIcon(weather.condition),
                size: 60,
                color: const Color(0xFF00B4D8),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Text(
                '${weather.temperature.round()}',
                style: const TextStyle(
                  fontSize: 72,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  height: 1,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '°C',
                    style: TextStyle(
                      fontSize: 28,
                      color: Colors.white70,
                    ),
                  ),
                  Text(
                    weather.condition,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      Icon(Icons.thermostat, size: 16, color: Colors.white.withOpacity(0.7)),
                      const SizedBox(width: 4),
                      Text(
                        'Feels ${weather.feelsLike.round()}°',
                        style: TextStyle(color: Colors.white.withOpacity(0.7)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.water_drop, size: 16, color: Colors.white.withOpacity(0.7)),
                      const SizedBox(width: 4),
                      Text(
                        '${weather.humidity}%',
                        style: TextStyle(color: Colors.white.withOpacity(0.7)),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildFarmingRecommendation(String recommendation) {
    if (recommendation.isEmpty) return const SizedBox.shrink();
    
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF00D68F).withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF00D68F).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF00D68F).withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.agriculture, color: Color(0xFF00D68F), size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Farming Tip',
                  style: TextStyle(
                    color: Color(0xFF00D68F),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  recommendation,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildWeatherAlerts(WeatherData weather) {
    final alerts = <Widget>[];
    
    if (weather.temperature > 35) {
      alerts.add(_buildAlertItem(
        Icons.local_fire_department,
        'Heat Warning',
        'High temperature may stress crops. Irrigate during cooler hours.',
        const Color(0xFFFF6B6B),
      ));
    }
    
    if (weather.temperature < 10) {
      alerts.add(_buildAlertItem(
        Icons.ac_unit,
        'Frost Alert',
        'Low temperature may damage sensitive crops. Consider protection.',
        const Color(0xFF00B4D8),
      ));
    }
    
    if (weather.humidity > 85) {
      alerts.add(_buildAlertItem(
        Icons.water,
        'High Humidity',
        'Increased risk of fungal diseases. Monitor crops closely.',
        const Color(0xFFFF9F1C),
      ));
    }
    
    if (weather.condition.toLowerCase().contains('rain')) {
      alerts.add(_buildAlertItem(
        Icons.umbrella,
        'Rain Expected',
        'Avoid pesticide spraying. Ensure proper field drainage.',
        const Color(0xFF00B4D8),
      ));
    }
    
    if (alerts.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF00D68F).withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle, color: Color(0xFF00D68F)),
            const SizedBox(width: 12),
            const Text(
              'No weather alerts. Good conditions for farming!',
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
      );
    }
    
    return Column(children: alerts);
  }
  
  Widget _buildAlertItem(IconData icon, String title, String message, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                Text(
                  message,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildForecastList(List<DailyForecast> forecast) {
    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: forecast.length,
        itemBuilder: (context, index) {
          final day = forecast[index];
          final isToday = index == 0;
          
          return Container(
            width: 80,
            margin: EdgeInsets.only(right: index < forecast.length - 1 ? 10 : 0),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isToday 
                  ? const Color(0xFF00D68F).withOpacity(0.2) 
                  : const Color(0xFF1A1F38),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isToday 
                    ? const Color(0xFF00D68F).withOpacity(0.5) 
                    : Colors.transparent,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text(
                  isToday ? 'Today' : _getDayName(day.date),
                  style: TextStyle(
                    color: isToday ? const Color(0xFF00D68F) : Colors.white.withOpacity(0.7),
                    fontSize: 11,
                    fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                Icon(
                  _getWeatherIcon(day.condition),
                  color: const Color(0xFF00B4D8),
                  size: 28,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${day.tempMax.round()}°',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      ' / ${day.tempMin.round()}°',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildWeatherDetails(WeatherData weather) {
    return Row(
      children: [
        Expanded(
          child: _buildDetailCard(
            Icons.air,
            'Wind',
            '${weather.windSpeed.round()} km/h',
            const Color(0xFF00B4D8),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildDetailCard(
            Icons.water_drop,
            'Humidity',
            '${weather.humidity}%',
            const Color(0xFF00D68F),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildDetailCard(
            Icons.thermostat,
            'Feels Like',
            '${weather.feelsLike.round()}°C',
            const Color(0xFFFF9F1C),
          ),
        ),
      ],
    );
  }
  
  Widget _buildDetailCard(IconData icon, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F38),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
  
  IconData _getWeatherIcon(String condition) {
    final c = condition.toLowerCase();
    if (c.contains('rain')) return Icons.water_drop;
    if (c.contains('cloud')) return Icons.cloud;
    if (c.contains('sun') || c.contains('clear')) return Icons.wb_sunny;
    if (c.contains('storm') || c.contains('thunder')) return Icons.flash_on;
    if (c.contains('snow')) return Icons.ac_unit;
    if (c.contains('fog') || c.contains('mist')) return Icons.foggy;
    return Icons.wb_sunny;
  }
  
  String _getFormattedDate() {
    final now = DateTime.now();
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${days[now.weekday - 1]}, ${months[now.month - 1]} ${now.day}';
  }
  
  String _getDayName(DateTime date) {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[date.weekday - 1];
  }
}
