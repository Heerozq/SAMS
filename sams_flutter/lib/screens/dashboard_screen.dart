import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sensor_provider.dart';
import '../widgets/sensor_card.dart';
import '../widgets/status_card.dart';
import '../widgets/chart_card.dart';
import '../widgets/connection_settings.dart';
import 'chat_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ChatScreen()),
          );
        },
        backgroundColor: const Color(0xFF00D68F),
        child: const Icon(Icons.smart_toy, color: Colors.white),
      ),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // App Bar
            SliverAppBar(
              expandedHeight: 80,
              floating: true,
              pinned: true,
              backgroundColor: const Color(0xFF0A0E21),
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
                title: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF00D68F), Color(0xFF00B4D8)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.eco,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SAMS',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Smart Agriculture',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                Consumer<SensorProvider>(
                  builder: (context, provider, _) {
                    return Container(
                      margin: const EdgeInsets.only(right: 16),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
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
                                  blurRadius: 8,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            provider.isConnected ? 'Online' : 'Offline',
                            style: TextStyle(
                              color: provider.isConnected
                                  ? const Color(0xFF00D68F)
                                  : Colors.red,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                IconButton(
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      backgroundColor: Colors.transparent,
                      builder: (_) => const ConnectionSettings(),
                    );
                  },
                  icon: const Icon(Icons.settings, color: Colors.white70),
                ),
              ],
            ),

            // Main Content
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverToBoxAdapter(
                child: Consumer<SensorProvider>(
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Status Cards Row
                        Row(
                          children: [
                            Expanded(
                              child: StatusCard(
                                icon: Icons.wifi,
                                title: 'Connection',
                                value: provider.isConnected
                                    ? 'Connected'
                                    : 'Disconnected',
                                subtitle: provider.isConnected
                                    ? provider.nodeMcuIp
                                    : provider.lastError,
                                isPositive: provider.isConnected,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: StatusCard(
                                icon: Icons.water_drop,
                                title: 'Rain Status',
                                value: data.isRaining ? 'Detected' : 'No Rain',
                                subtitle:
                                    data.isRaining ? 'Cover crops!' : 'Clear sky',
                                isPositive: !data.isRaining,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Sensor Cards Grid
                        const Text(
                          'Live Readings',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Sensor Cards - 2x2 compact layout
                        Row(
                          children: [
                            Expanded(
                              child: SensorCard(
                                icon: Icons.thermostat,
                                title: 'Temperature',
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
                                title: 'Humidity',
                                value: '${data.humidity.toStringAsFixed(1)}%',
                                subtitle: 'Relative',
                                color: const Color(0xFF00B4D8),
                                progress: (data.humidity / 100).clamp(0.0, 1.0),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: SensorCard(
                                icon: Icons.local_fire_department,
                                title: 'Heat Index',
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
                                title: 'Soil Moisture',
                                value: '${data.moisture}%',
                                subtitle: _getMoistureStatus(data.moisture),
                                color: const Color(0xFF00D68F),
                                progress: (data.moisture / 100).clamp(0.0, 1.0),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Charts Section
                        const Text(
                          'Trends',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),

                        ChartCard(
                          title: 'Temperature',
                          data: provider.temperatureHistory,
                          lineColor: const Color(0xFFFF6B6B),
                          unit: '°C',
                        ),

                        const SizedBox(height: 8),

                        ChartCard(
                          title: 'Humidity',
                          data: provider.humidityHistory,
                          lineColor: const Color(0xFF00B4D8),
                          unit: '%',
                        ),

                        const SizedBox(height: 8),

                        ChartCard(
                          title: 'Soil Moisture',
                          data: provider.moistureHistory,
                          lineColor: const Color(0xFF00D68F),
                          unit: '%',
                        ),

                        const SizedBox(height: 24),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getMoistureStatus(int moisture) {
    if (moisture < 20) return 'Very Dry - Water now!';
    if (moisture < 40) return 'Dry - Needs water';
    if (moisture < 60) return 'Optimal moisture';
    if (moisture < 80) return 'Moist - Good';
    return 'Very Wet';
  }
}
