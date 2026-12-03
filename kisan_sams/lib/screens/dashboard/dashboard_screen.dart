import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/sensor_provider.dart';
import '../../providers/weather_provider.dart';
import '../../widgets/sensor_card.dart';
import '../../widgets/weather_card.dart';
import '../../widgets/alert_banner.dart';
import '../sensor_analysis/sensor_analysis_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00D68F), Color(0xFF00B4D8)],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.eco, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            Text(
              l10n.appTitle,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          Consumer<SensorProvider>(
            builder: (context, provider, _) {
              return Container(
                margin: const EdgeInsets.only(right: 12),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: provider.isConnected
                            ? const Color(0xFF00D68F)
                            : Colors.red,
                        boxShadow: [
                          BoxShadow(
                            color: (provider.isConnected
                                    ? const Color(0xFF00D68F)
                                    : Colors.red)
                                .withOpacity(0.5),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      provider.isConnected ? l10n.online : l10n.offline,
                      style: TextStyle(
                        color: provider.isConnected
                            ? const Color(0xFF00D68F)
                            : Colors.red,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // IoT Sensor Analysis Banner
            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SensorAnalysisScreen())),
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF1A3A5C), Color(0xFF0E2240)]),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF00D68F).withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00D68F).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.sensors, color: Color(0xFF00D68F), size: 24),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('IoT Sensor Analysis', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          SizedBox(height: 4),
                          Text('Upload CSV sensor data → Get crop suggestions',
                            style: TextStyle(color: Colors.white54, fontSize: 12)),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios, color: Colors.white38, size: 16),
                  ],
                ),
              ),
            ),
            // Alerts Section
            Consumer<SensorProvider>(
              builder: (context, provider, _) {
                final alerts = provider.activeAlerts;
                
                if (alerts.isEmpty) return const SizedBox.shrink();
                
                return Column(
                  children: [
                    ...alerts.map((alert) {
                      IconData icon;
                      switch (alert.id) {
                        case 'soil_critical_dry':
                        case 'soil_dry':
                          icon = Icons.water_drop;
                          break;
                        case 'extreme_heat':
                        case 'high_heat':
                        case 'heat_index':
                          icon = Icons.thermostat;
                          break;
                        case 'frost_risk':
                        case 'cold_stress':
                          icon = Icons.ac_unit;
                          break;
                        case 'fungal_risk':
                          icon = Icons.coronavirus;
                          break;
                        case 'waterlogging':
                          icon = Icons.waves;
                          break;
                        case 'raining':
                        case 'post_rain':
                          icon = Icons.umbrella;
                          break;
                        case 'optimal':
                          icon = Icons.eco;
                          break;
                        default:
                          icon = Icons.info_outline;
                      }
                      
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: AlertBanner(
                          message: '${alert.title}: ${alert.message}',
                          type: alert.type,
                          icon: icon,
                        ),
                      );
                    }),
                    const SizedBox(height: 12),
                  ],
                );
              },
            ),
            
            // Weather Section
            Consumer<WeatherProvider>(
              builder: (context, provider, _) {
                if (provider.currentWeather == null) {
                  return const SizedBox.shrink();
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WeatherCard(weather: provider.currentWeather!),
                    if (provider.farmingRecommendation.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00D68F).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFF00D68F).withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.lightbulb_outline,
                              color: Color(0xFF00D68F),
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                provider.farmingRecommendation,
                                style: const TextStyle(
                                  color: Color(0xFF00D68F),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                  ],
                );
              },
            ),
            
            // Sensor Cards Section
            Text(
              l10n.sensors,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            
            Consumer<SensorProvider>(
              builder: (context, provider, _) {
                final data = provider.currentData;
                if (data == null) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF00D68F),
                    ),
                  );
                }
                
                return Column(
                  children: [
                    // Row 1: Temperature & Humidity
                    Row(
                      children: [
                        Expanded(
                          child: SensorCard(
                            icon: Icons.thermostat,
                            title: l10n.temperature,
                            value: '${data.tempC.toStringAsFixed(1)}°C',
                            subtitle: '${data.tempF.toStringAsFixed(1)}°F',
                            color: const Color(0xFFFF6B6B),
                            progress: (data.tempC / 50).clamp(0.0, 1.0),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SensorCard(
                            icon: Icons.water_drop_outlined,
                            title: l10n.humidity,
                            value: '${data.humidity.toStringAsFixed(1)}%',
                            subtitle: 'Relative',
                            color: const Color(0xFF00B4D8),
                            progress: (data.humidity / 100).clamp(0.0, 1.0),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Row 2: Heat Index & Soil Moisture
                    Row(
                      children: [
                        Expanded(
                          child: SensorCard(
                            icon: Icons.local_fire_department,
                            title: l10n.heatIndex,
                            value: '${data.heatIndexC.toStringAsFixed(1)}°C',
                            subtitle: '${data.heatIndexF.toStringAsFixed(1)}°F',
                            color: const Color(0xFFFF9F1C),
                            progress: (data.heatIndexC / 50).clamp(0.0, 1.0),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SensorCard(
                            icon: Icons.grass,
                            title: l10n.soilMoisture,
                            value: '${data.moisture}%',
                            subtitle: _getMoistureStatus(data.moisture),
                            color: const Color(0xFF00D68F),
                            progress: (data.moisture / 100).clamp(0.0, 1.0),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Rain Status
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: data.isRaining
                            ? const Color(0xFF00B4D8).withOpacity(0.15)
                            : const Color(0xFF1A1F38),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: data.isRaining
                              ? const Color(0xFF00B4D8).withOpacity(0.3)
                              : Colors.transparent,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            data.isRaining ? Icons.umbrella : Icons.wb_sunny,
                            color: data.isRaining
                                ? const Color(0xFF00B4D8)
                                : const Color(0xFFFF9F1C),
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            l10n.rainStatus,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 12,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            data.isRaining ? l10n.rainDetected : l10n.noRain,
                            style: TextStyle(
                              color: data.isRaining
                                  ? const Color(0xFF00B4D8)
                                  : const Color(0xFF00D68F),
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
            
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
  
  String _getMoistureStatus(int moisture) {
    if (moisture < 20) return 'Very Dry';
    if (moisture < 40) return 'Dry';
    if (moisture < 60) return 'Optimal';
    if (moisture < 80) return 'Moist';
    return 'Very Wet';
  }
}
