import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'dart:math';

class SensorAnalysisScreen extends StatefulWidget {
  const SensorAnalysisScreen({super.key});

  @override
  State<SensorAnalysisScreen> createState() => _SensorAnalysisScreenState();
}

class _SensorAnalysisScreenState extends State<SensorAnalysisScreen> {
  int? _selectedWeek;
  _SensorSummary? _summary;
  bool _isLoading = false;

  static const _csvFiles = {
    1: 'sensor_data/week1_pre_storm_mar9_15.csv',
    2: 'sensor_data/week2_storm_mar16_22.csv',
    3: 'sensor_data/week3_post_storm_mar23_26.csv',
  };

  static const _weekLabels = {
    1: 'Week 1 — Pre-Storm (Mar 9–15)',
    2: 'Week 2 — During Storm (Mar 16–22)',
    3: 'Week 3 — Post-Storm (Mar 23–26)',
  };

  static const _weekDescriptions = {
    1: 'Normal dry pre-summer conditions in Ahmedabad',
    2: 'Thunderstorm with 40-50 km/h winds hit on March 19',
    3: 'Recovery period after the storm passed',
  };

  Future<void> _loadAndAnalyze(int week) async {
    setState(() { _isLoading = true; _selectedWeek = week; _summary = null; });
    try {
      final csvString = await rootBundle.loadString(_csvFiles[week]!);
      final lines = csvString.trim().split('\n');
      // skip header
      final dataLines = lines.skip(1).toList();

      double sumTemp = 0, sumHum = 0, sumSoil = 0, sumHI = 0;
      int rainCount = 0;
      double minTemp = 999, maxTemp = -999;
      double minHum = 999, maxHum = -999;

      for (final line in dataLines) {
        final parts = line.split(',');
        if (parts.length < 6) continue;
        final temp = double.parse(parts[1].trim());
        final hum = double.parse(parts[2].trim());
        final soil = double.parse(parts[3].trim());
        final hi = double.parse(parts[4].trim());
        final rain = int.parse(parts[5].trim());

        sumTemp += temp; sumHum += hum; sumSoil += soil; sumHI += hi;
        if (rain == 1) rainCount++;
        if (temp < minTemp) minTemp = temp;
        if (temp > maxTemp) maxTemp = temp;
        if (hum < minHum) minHum = hum;
        if (hum > maxHum) maxHum = hum;
      }

      final n = dataLines.length;
      _summary = _SensorSummary(
        totalReadings: n,
        avgTemp: sumTemp / n,
        avgHumidity: sumHum / n,
        avgSoilMoisture: sumSoil / n,
        avgHeatIndex: sumHI / n,
        rainPercentage: (rainCount / n) * 100,
        minTemp: minTemp,
        maxTemp: maxTemp,
        minHumidity: minHum,
        maxHumidity: maxHum,
        tempRange: maxTemp - minTemp,
        humidityRange: maxHum - minHum,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading CSV: $e'), backgroundColor: Colors.red),
        );
      }
    }
    if (mounted) setState(() => _isLoading = false);
  }

  bool get _isStormWeek => _summary != null && (
    _summary!.rainPercentage > 30 ||
    (_summary!.tempRange > 15 && _summary!.humidityRange > 40)
  );

  List<_CropSuggestion> get _cropSuggestions {
    if (_summary == null) return [];
    final s = _summary!;

    if (s.avgTemp >= 28 && s.avgHumidity < 40 && s.rainPercentage < 10) {
      // Hot, dry — pre-storm March
      return [
        _CropSuggestion('Bajra (Pearl Millet)', 92, Icons.grass, const Color(0xFF4CAF50),
          'Excellent heat tolerance (up to 42°C). Thrives in dry conditions with low water needs. Ideal for current hot, arid conditions.',
          'Avg Temp: ${s.avgTemp.toStringAsFixed(1)}°C • Soil Moisture: ${s.avgSoilMoisture.toStringAsFixed(1)}%',
          '₹22,000 – ₹28,000/acre'),
        _CropSuggestion('Moong (Green Gram)', 88, Icons.eco, const Color(0xFF8BC34A),
          'Short duration (60-70 days), heat tolerant. Low water requirement perfectly matches current soil moisture levels.',
          'Humidity: ${s.avgHumidity.toStringAsFixed(1)}% • Rain: ${s.rainPercentage.toStringAsFixed(0)}%',
          '₹30,000 – ₹38,000/acre'),
        _CropSuggestion('Sesame (Til)', 85, Icons.spa, const Color(0xFFFF9800),
          'Drought resistant, loves hot weather (25-35°C). Current temperature range is optimal for germination.',
          'Temp Range: ${s.minTemp.toStringAsFixed(1)}–${s.maxTemp.toStringAsFixed(1)}°C',
          '₹25,000 – ₹35,000/acre'),
        _CropSuggestion('Groundnut', 82, Icons.circle, const Color(0xFFD4A574),
          'Well-suited for Gujarat\'s sandy-loamy soil. March sowing in dry conditions sets up for good Kharif yield.',
          'Soil Moisture: ${s.avgSoilMoisture.toStringAsFixed(1)}% • Heat Index: ${s.avgHeatIndex.toStringAsFixed(1)}°C',
          '₹32,000 – ₹42,000/acre'),
        _CropSuggestion('Castor', 78, Icons.nature, const Color(0xFF795548),
          'Very drought tolerant. Low input cost crop. Gujarat is India\'s top castor producer — strong local market.',
          'Rain: ${s.rainPercentage.toStringAsFixed(0)}% • Avg Temp: ${s.avgTemp.toStringAsFixed(1)}°C',
          '₹18,000 – ₹25,000/acre'),
      ];
    } else if (s.avgTemp < 28 && s.avgSoilMoisture > 30 && s.rainPercentage < 25) {
      // Cooler, moist soil — post-storm
      return [
        _CropSuggestion('Vegetables (Okra/Brinjal)', 90, Icons.lunch_dining, const Color(0xFF4CAF50),
          'Post-rain soil moisture is perfect for vegetable sowing. Cooler temps reduce transplant shock. Quick harvest in 45-60 days.',
          'Soil Moisture: ${s.avgSoilMoisture.toStringAsFixed(1)}% • Avg Temp: ${s.avgTemp.toStringAsFixed(1)}°C',
          '₹40,000 – ₹60,000/acre'),
        _CropSuggestion('Cotton', 87, Icons.cloud, Colors.white70,
          'Post-storm soil moisture provides ideal bed preparation. Gujarat is India\'s cotton heartland. Excellent timing for pre-monsoon sowing.',
          'Humidity: ${s.avgHumidity.toStringAsFixed(1)}% • Rain: ${s.rainPercentage.toStringAsFixed(0)}%',
          '₹35,000 – ₹50,000/acre'),
        _CropSuggestion('Maize', 84, Icons.grass, const Color(0xFFCDDC39),
          'Adequate soil moisture eliminates need for initial irrigation. Mild temps (25-30°C) are optimal for maize germination.',
          'Temp Range: ${s.minTemp.toStringAsFixed(1)}–${s.maxTemp.toStringAsFixed(1)}°C',
          '₹20,000 – ₹30,000/acre'),
        _CropSuggestion('Soybean', 80, Icons.eco, const Color(0xFF689F38),
          'Benefits from residual soil moisture. Nitrogen-fixing crop — improves soil health after weather stress.',
          'Soil Moisture: ${s.avgSoilMoisture.toStringAsFixed(1)}% • Heat Index: ${s.avgHeatIndex.toStringAsFixed(1)}°C',
          '₹28,000 – ₹38,000/acre'),
      ];
    } else {
      // Fallback for any other conditions
      return [
        _CropSuggestion('Bajra (Pearl Millet)', 75, Icons.grass, const Color(0xFF4CAF50),
          'Resilient crop suitable for variable conditions.',
          'Avg Temp: ${s.avgTemp.toStringAsFixed(1)}°C',
          '₹22,000 – ₹28,000/acre'),
        _CropSuggestion('Moong (Green Gram)', 70, Icons.eco, const Color(0xFF8BC34A),
          'Short duration crop, low risk.',
          'Humidity: ${s.avgHumidity.toStringAsFixed(1)}%',
          '₹30,000 – ₹38,000/acre'),
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('IoT Sensor Analysis'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1A3A5C), Color(0xFF0E2240)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.sensors, color: Color(0xFF00D68F), size: 28),
                      SizedBox(width: 12),
                      Text('Sensor Data → Crop Insights',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('Select a week\'s IoT sensor data to get AI-powered crop suggestions based on actual field conditions.',
                    style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Week Selector Cards
            const Text('Select Sensor Data', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...([1, 2, 3].map((week) => _buildWeekCard(week))),

            // Results
            if (_isLoading) ...[
              const SizedBox(height: 40),
              const Center(child: CircularProgressIndicator(color: Color(0xFF00D68F))),
              const SizedBox(height: 12),
              const Center(child: Text('Analyzing sensor data...', style: TextStyle(color: Colors.white54))),
            ],

            if (_summary != null && !_isLoading) ...[
              const SizedBox(height: 24),
              _buildSensorSummaryCard(),
              const SizedBox(height: 20),

              if (_isStormWeek) ...[
                _buildStormWarning(),
                const SizedBox(height: 20),
              ],

              Text(_isStormWeek ? 'Advisory' : 'Recommended Crops',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),

              if (!_isStormWeek)
                ..._cropSuggestions.map(_buildCropCard),

              if (_isStormWeek) _buildStormAdvisoryCard(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildWeekCard(int week) {
    final isSelected = _selectedWeek == week;
    final isStorm = week == 2;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: () => _loadAndAnalyze(week),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected
                ? (isStorm ? Colors.orange.withOpacity(0.15) : const Color(0xFF00D68F).withOpacity(0.15))
                : const Color(0xFF1A1F38),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? (isStorm ? Colors.orange : const Color(0xFF00D68F))
                  : Colors.white24,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isStorm ? Colors.orange.withOpacity(0.2) : const Color(0xFF00D68F).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isStorm ? Icons.thunderstorm : (week == 1 ? Icons.wb_sunny : Icons.wb_cloudy),
                  color: isStorm ? Colors.orange : const Color(0xFF00D68F),
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_weekLabels[week]!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text(_weekDescriptions[week]!,
                      style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
                  ],
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle, color: isStorm ? Colors.orange : const Color(0xFF00D68F)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSensorSummaryCard() {
    final s = _summary!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F38),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.analytics, color: Color(0xFF00B4D8), size: 20),
              const SizedBox(width: 8),
              Text('Sensor Summary (${s.totalReadings} readings)',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const Divider(color: Colors.white12, height: 24),
          Row(
            children: [
              Expanded(child: _statTile('🌡️ Avg Temp', '${s.avgTemp.toStringAsFixed(1)}°C',
                sub: '${s.minTemp.toStringAsFixed(0)}° – ${s.maxTemp.toStringAsFixed(0)}°C')),
              Expanded(child: _statTile('💧 Avg Humidity', '${s.avgHumidity.toStringAsFixed(1)}%',
                sub: '${s.minHumidity.toStringAsFixed(0)}% – ${s.maxHumidity.toStringAsFixed(0)}%')),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _statTile('🌱 Soil Moisture', '${s.avgSoilMoisture.toStringAsFixed(1)}%')),
              Expanded(child: _statTile('🌧️ Rain Detected', '${s.rainPercentage.toStringAsFixed(1)}%',
                sub: 'of all readings')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statTile(String label, String value, {String? sub}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        if (sub != null) Text(sub, style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11)),
      ],
    );
  }

  Widget _buildStormWarning() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.red.shade900.withOpacity(0.4), Colors.orange.shade900.withOpacity(0.3)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.redAccent, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 28),
              SizedBox(width: 10),
              Expanded(
                child: Text('⚠️ WEATHER ALERT — Avoid Sowing!',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.redAccent)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Sensor data shows drastic weather changes during this period:\n'
            '• Temperature swung by ${_summary!.tempRange.toStringAsFixed(1)}°C\n'
            '• Humidity varied between ${_summary!.minHumidity.toStringAsFixed(0)}% – ${_summary!.maxHumidity.toStringAsFixed(0)}%\n'
            '• Rain was detected in ${_summary!.rainPercentage.toStringAsFixed(0)}% of readings\n\n'
            'These conditions indicate a severe weather event (thunderstorm). '
            'Sowing seeds during this period will result in poor germination, seed rot, and waterlogging damage.',
            style: TextStyle(color: Colors.white.withOpacity(0.85), height: 1.5),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              children: [
                Icon(Icons.schedule, color: Colors.orange, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text('Recommended: Wait for 5-7 days after the storm passes before sowing.',
                    style: TextStyle(color: Colors.orange, fontWeight: FontWeight.w600, fontSize: 13)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStormAdvisoryCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F38),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('What to do instead:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 12),
          _advisoryItem(Icons.home_work, 'Prepare seedbeds indoors',
            'Start nursery work in protected environments'),
          _advisoryItem(Icons.water_damage, 'Ensure drainage',
            'Clear waterlogged areas to prevent root rot'),
          _advisoryItem(Icons.science, 'Test soil after storm',
            'Re-check soil pH and nutrient levels — storms alter composition'),
          _advisoryItem(Icons.calendar_month, 'Plan for post-storm sowing',
            'Use Week 3 data to plan optimal sowing window'),
        ],
      ),
    );
  }

  Widget _advisoryItem(IconData icon, String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF00B4D8), size: 20),
          const SizedBox(width: 12),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(desc, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
            ],
          )),
        ],
      ),
    );
  }

  Widget _buildCropCard(_CropSuggestion crop) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F38),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: crop.color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(crop.icon, color: crop.color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(crop.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    Text(crop.revenue, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF00D68F).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('${crop.score}%',
                  style: const TextStyle(color: Color(0xFF00D68F), fontWeight: FontWeight.bold, fontSize: 14)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(crop.reason, style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 13, height: 1.4)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(crop.dataPoint,
              style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11, fontFamily: 'monospace')),
          ),
        ],
      ),
    );
  }
}

class _SensorSummary {
  final int totalReadings;
  final double avgTemp, avgHumidity, avgSoilMoisture, avgHeatIndex;
  final double rainPercentage;
  final double minTemp, maxTemp, minHumidity, maxHumidity;
  final double tempRange, humidityRange;

  _SensorSummary({
    required this.totalReadings, required this.avgTemp, required this.avgHumidity,
    required this.avgSoilMoisture, required this.avgHeatIndex, required this.rainPercentage,
    required this.minTemp, required this.maxTemp, required this.minHumidity,
    required this.maxHumidity, required this.tempRange, required this.humidityRange,
  });
}

class _CropSuggestion {
  final String name;
  final int score;
  final IconData icon;
  final Color color;
  final String reason;
  final String dataPoint;
  final String revenue;

  _CropSuggestion(this.name, this.score, this.icon, this.color, this.reason, this.dataPoint, this.revenue);
}
