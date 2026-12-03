import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/crop_provider.dart';
import '../../models/crop.dart';
import '../../models/crop_record.dart';
import '../../providers/farm_profile_provider.dart';
import '../../providers/recommendation_provider.dart';
import '../../providers/weather_provider.dart';
import '../../services/market_service.dart';
import '../../models/market_data.dart';
import '../history/history_screen.dart';
import '../community/new_post_screen.dart';

class CropsScreen extends StatefulWidget {
  const CropsScreen({super.key});

  @override
  State<CropsScreen> createState() => _CropsScreenState();
}

class _CropsScreenState extends State<CropsScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.crops),
          bottom: const TabBar(
            indicatorColor: Color(0xFF00D68F),
            labelColor: Color(0xFF00D68F),
            unselectedLabelColor: Colors.white54,
            tabs: [
              Tab(text: 'My Crops'),
              Tab(text: 'Recommend'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.history_rounded),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HistoryScreen()),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: () => _showFilterDialog(context),
            ),
          ],
        ),
        body: TabBarView(
          children: [
            _buildMyCropsTab(),
            _buildRecommendTab(),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showAddCropDialog(context),
          backgroundColor: const Color(0xFF00D68F),
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text('Add', style: TextStyle(color: Colors.white)),
        ),
      ),
    );
  }

  Widget _buildMyCropsTab() {
    return Consumer<CropProvider>(
      builder: (context, cropProvider, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Soil & Season Selection
              Row(
                children: [
                  Expanded(
                    child: _buildSelectionCard(
                      context,
                      icon: Icons.terrain,
                      title: AppLocalizations.of(context)!.soilType,
                      value: cropProvider.selectedSoilType ?? 'Select',
                      color: const Color(0xFF8B4513),
                      onTap: () => _showSoilPicker(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSelectionCard(
                      context,
                      icon: Icons.calendar_month,
                      title: AppLocalizations.of(context)!.season,
                      value: cropProvider.selectedSeason ?? 'Current',
                      color: const Color(0xFF00D68F),
                      onTap: () => _showSeasonPicker(context),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 20),
              
              // Active Crops
              if (cropProvider.activeRecords.isNotEmpty) ...[
                _buildSectionHeader('Active Crops', cropProvider.activeRecords.length),
                const SizedBox(height: 8),
                ...cropProvider.activeRecords.map((record) => 
                  _buildCropRecordCard(context, record),
                ),
                const SizedBox(height: 20),
              ],
              
              // All Crops Grid
              _buildSectionHeader('Browse Crops', cropProvider.getRecommendedCrops().length),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 0.9,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: cropProvider.getRecommendedCrops().length,
                itemBuilder: (context, index) {
                  final crop = cropProvider.getRecommendedCrops()[index];
                  return _buildCropCard(context, crop);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRecommendTab() {
    return Consumer<RecommendationProvider>(
      builder: (context, recProvider, _) {
        if (recProvider.isLoading) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF00D68F)));
        }

        if (recProvider.recommendations.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.analytics_outlined, size: 64, color: Colors.white54),
                const SizedBox(height: 16),
                const Text('Get AI Crop Recommendations', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Based on your farm profile, weather, and market prices.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () async {
                    final profile = context.read<FarmProfileProvider>().profile;
                    final weather = context.read<WeatherProvider>().currentWeather;
                    // Fetch light live prices (just state level for speed)
                    final prices = await MarketService.fetchPrices(state: profile.state);
                    if (context.mounted) {
                      context.read<RecommendationProvider>().generateRecommendations(
                        profile: profile,
                        currentWeather: weather,
                        livePrices: prices.isEmpty ? MarketPrice.getDemoPrices('Gujarat') : prices,
                      );
                    }
                  },
                  icon: const Icon(Icons.auto_awesome, color: Colors.black),
                  label: const Text('Analyze My Farm', style: TextStyle(color: Colors.black)),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00D68F)),
                )
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: recProvider.recommendations.length,
          itemBuilder: (context, index) {
            final rec = recProvider.recommendations[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(rec.crop.icon ?? '🌱', style: const TextStyle(fontSize: 32)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(rec.crop.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              Text('Score: ${rec.score.totalScore}/100', style: const TextStyle(color: Color(0xFF00D68F), fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00D68F).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFF00D68F).withOpacity(0.3)),
                          ),
                          child: Column(
                            children: [
                              const Text('Est. Profit', style: TextStyle(fontSize: 10, color: Colors.white70)),
                              Text('₹${rec.score.estimatedProfitPerAcre.toInt()}/ac', style: const TextStyle(color: Color(0xFF00D68F), fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(rec.recommendationReason, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                    if (rec.warningLabels.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: rec.warningLabels.map((warning) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF9F1C).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: const Color(0xFFFF9F1C).withOpacity(0.5)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.warning_amber_rounded, size: 14, color: Color(0xFFFF9F1C)),
                              const SizedBox(width: 4),
                              Text(warning, style: const TextStyle(fontSize: 10, color: Color(0xFFFF9F1C))),
                            ],
                          ),
                        )).toList(),
                      ),
                    ],
                    const SizedBox(height: 16),
                    const Divider(color: Colors.white24),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton.icon(
                        onPressed: () {
                          final shareText = '''
Hey community! The AI just recommended I plant **${rec.crop.name}**. 
It gave it a profitability score of ${rec.score.totalScore}/100 and estimated profit of ₹${rec.score.estimatedProfitPerAcre.toInt()}/acre.
Reason given: "${rec.recommendationReason}"

Does anyone have recent experience growing ${rec.crop.name} in this season? Any tips or things I should watch out for?
''';
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => NewPostScreen(initialText: shareText),
                            ),
                          );
                        },
                        icon: const Icon(Icons.forum_outlined, color: Color(0xFF00D68F), size: 18),
                        label: const Text('Ask Community', style: TextStyle(color: Color(0xFF00D68F))),
                        style: TextButton.styleFrom(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }


  
  Widget _buildSelectionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 10,
                    ),
                  ),
                  Text(
                    value,
                    style: TextStyle(
                      color: color,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_drop_down, color: color),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSectionHeader(String title, int count) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0xFF00D68F).withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            count.toString(),
            style: const TextStyle(
              color: Color(0xFF00D68F),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildCropCard(BuildContext context, Crop crop) {
    return GestureDetector(
      onTap: () => _showCropDetails(context, crop),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1F38),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFF00D68F).withOpacity(0.2),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              crop.icon ?? '🌱',
              style: const TextStyle(fontSize: 28),
            ),
            const SizedBox(height: 4),
            Text(
              crop.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${crop.growthDays} days',
              style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 9,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildCropRecordCard(BuildContext context, CropRecord record) {
    final crop = Crop.defaultCrops.firstWhere(
      (c) => c.id == record.cropId,
      orElse: () => Crop.defaultCrops.first,
    );
    
    return GestureDetector(
      onTap: () => _showCropTimelineDialog(context, record, crop),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F38),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF00D68F).withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Text(crop.icon ?? '🌱', style: const TextStyle(fontSize: 32)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.cropName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${record.fieldName} • Day ${record.daysElapsed}/${crop.growthDays}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: (record.daysElapsed / crop.growthDays).clamp(0.0, 1.0),
                    backgroundColor: const Color(0xFF00D68F).withOpacity(0.2),
                    valueColor: const AlwaysStoppedAnimation(Color(0xFF00D68F)),
                    minHeight: 4,
                  ),
                ),
              ],
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.receipt_long, color: Color(0xFFFF9F1C)),
                onPressed: () => _showAddExpenseDialog(context, record),
                tooltip: 'Add Expense',
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                padding: EdgeInsets.zero,
              ),
              IconButton(
                icon: const Icon(Icons.check_circle_outline, color: Color(0xFF00D68F)),
                onPressed: () => _showHarvestDialog(context, record),
                tooltip: 'Harvest',
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }
  
  void _showSoilPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1F38),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Soil Type',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              ...SoilType.values.map((soil) => ListTile(
                leading: const Icon(Icons.terrain, color: Color(0xFF8B4513)),
                title: Text(soil.displayName, style: const TextStyle(color: Colors.white)),
                subtitle: Text(soil.description, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11)),
                onTap: () {
                  context.read<CropProvider>().setSoilType(soil.name);
                  Navigator.pop(context);
                },
              )),
            ],
          ),
        );
      },
    );
  }
  
  void _showSeasonPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1F38),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Season',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              ...Season.values.map((season) => ListTile(
                leading: Icon(
                  season == Season.kharif ? Icons.water_drop :
                  season == Season.rabi ? Icons.ac_unit : Icons.wb_sunny,
                  color: const Color(0xFF00D68F),
                ),
                title: Text(season.displayName, style: const TextStyle(color: Colors.white)),
                trailing: season == SeasonExtension.getCurrentSeason() 
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00D68F),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text('Current', style: TextStyle(fontSize: 10, color: Colors.white)),
                      )
                    : null,
                onTap: () {
                  context.read<CropProvider>().setSeason(season.name);
                  Navigator.pop(context);
                },
              )),
            ],
          ),
        );
      },
    );
  }
  
  void _showFilterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F38),
        title: const Text('Clear Filters'),
        content: const Text('Reset soil and season filters?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<CropProvider>().setSoilType(null);
              context.read<CropProvider>().setSeason(null);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00D68F)),
            child: const Text('Clear', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
  
  void _showCropDetails(BuildContext context, Crop crop) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1F38),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(crop.icon ?? '🌱', style: const TextStyle(fontSize: 48)),
              const SizedBox(height: 8),
              Text(
                crop.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                crop.nameHi,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: 16),
              _buildDetailRow(Icons.calendar_today, 'Growth Period', '${crop.growthDays} days'),
              _buildDetailRow(Icons.thermostat, 'Temperature', '${crop.minTemp}°C - ${crop.maxTemp}°C'),
              _buildDetailRow(Icons.water_drop, 'Water Need', '${'💧' * crop.waterNeed}'),
              _buildDetailRow(Icons.terrain, 'Soil Type', crop.soilType.replaceAll(',', ', ')),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _showAddCropDialog(context, selectedCrop: crop);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00D68F),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Plant This Crop', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  
  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF00D68F), size: 20),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: Colors.white.withOpacity(0.6))),
          const Spacer(),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
  
  void _showAddCropDialog(BuildContext context, {Crop? selectedCrop}) {
    final fieldController = TextEditingController();
    Crop? selected = selectedCrop;
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: const Color(0xFF1A1F38),
          title: const Text('Add Crop Record'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Crop Selection
                DropdownButtonFormField<Crop>(
                  value: selected,
                  decoration: const InputDecoration(
                    labelText: 'Select Crop',
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                  dropdownColor: const Color(0xFF1A1F38),
                  items: Crop.defaultCrops.map((crop) => DropdownMenuItem(
                    value: crop,
                    child: Row(
                      children: [
                        Text(crop.icon ?? '🌱'),
                        const SizedBox(width: 8),
                        Text(crop.name, style: const TextStyle(color: Colors.white)),
                      ],
                    ),
                  )).toList(),
                  onChanged: (value) => setState(() => selected = value),
                ),
                const SizedBox(height: 16),
                // Field Name
                TextField(
                  controller: fieldController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Field/Plot Name',
                    labelStyle: TextStyle(color: Colors.white70),
                    hintText: 'e.g., North Field, Plot A',
                    hintStyle: TextStyle(color: Colors.white30),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (selected != null && fieldController.text.isNotEmpty) {
                  final provider = context.read<CropProvider>();
                  provider.addRecord(CropRecord(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    cropId: selected!.id,
                    cropName: selected!.name,
                    fieldName: fieldController.text,
                    soilType: provider.selectedSoilType ?? 'loamy',
                    season: selected!.season,
                    sowingDate: DateTime.now(),
                  ));
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00D68F)),
              child: const Text('Add', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showCropTimelineDialog(BuildContext context, CropRecord record, Crop crop) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1F38),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          expand: false,
          builder: (context, scrollController) {
            
            // Generate timeline milestones
            final List<Map<String, dynamic>> milestones = [
              {'day': 0, 'title': 'Sowing', 'icon': Icons.agriculture},
              {'day': 7, 'title': 'Germination', 'icon': Icons.eco_outlined},
              {'day': (crop.growthDays * 0.25).round(), 'title': 'Vegetative Growth / Weeding', 'icon': Icons.grass},
              {'day': (crop.growthDays * 0.50).round(), 'title': 'Flowering Stage', 'icon': Icons.local_florist},
              {'day': (crop.growthDays * 0.75).round(), 'title': 'Fruit/Grain Setting', 'icon': Icons.grain},
              {'day': crop.growthDays, 'title': 'Harvest Ready', 'icon': Icons.check_circle_outline},
            ];
            
            return Column(
              children: [
                Container(
                  margin: const EdgeInsets.all(16),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Text('${record.cropName} Timeline', style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
                Text('Day ${record.daysElapsed} of ${crop.growthDays}', style: const TextStyle(color: Color(0xFF00D68F))),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: milestones.length,
                    itemBuilder: (context, index) {
                      final milestone = milestones[index];
                      final isPast = record.daysElapsed >= milestone['day'];
                      final isCurrent = record.daysElapsed >= milestone['day'] && 
                                       (index == milestones.length - 1 || record.daysElapsed < milestones[index + 1]['day']);
                      
                      final color = isPast ? const Color(0xFF00D68F) : Colors.white24;
                      final txtColor = isCurrent ? const Color(0xFF00D68F) : (isPast ? Colors.white70 : Colors.white30);
                      
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(width: 24),
                          Column(
                            children: [
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isCurrent ? const Color(0xFF00D68F).withOpacity(0.3) : Colors.transparent,
                                  border: Border.all(color: color, width: 2),
                                ),
                                child: isPast && !isCurrent ? const Icon(Icons.check, size: 12, color: Color(0xFF00D68F)) : null,
                              ),
                              if (index < milestones.length - 1)
                                Container(
                                  width: 2,
                                  height: 40,
                                  color: color,
                                ),
                            ],
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(milestone['icon'], size: 16, color: txtColor),
                                    const SizedBox(width: 8),
                                    Text(
                                      milestone['title'],
                                      style: TextStyle(
                                        color: txtColor,
                                        fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  'Day ${milestone['day']}',
                                  style: TextStyle(
                                    color: txtColor.withOpacity(0.6),
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAddExpenseDialog(BuildContext context, CropRecord record) {
    final amountController = TextEditingController();
    final notesController = TextEditingController();
    String selectedCategory = 'Fertilizer';
    
    final categories = ['Seeds', 'Fertilizer', 'Pesticide', 'Labor', 'Irrigation', 'Fuel', 'Machinery', 'Other'];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1A1F38),
              title: const Text('Add Expense', style: TextStyle(color: Colors.white)),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('For ${record.cropName} (${record.fieldName})', 
                      style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13)),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: selectedCategory,
                      dropdownColor: const Color(0xFF1A1F38),
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        labelStyle: TextStyle(color: Colors.white70),
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white30)),
                      ),
                      style: const TextStyle(color: Colors.white),
                      items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => selectedCategory = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Amount (₹)',
                        labelStyle: TextStyle(color: Colors.white70),
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white30)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: notesController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: 'Notes (Optional)',
                        labelStyle: TextStyle(color: Colors.white70),
                        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white30)),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
                ),
                ElevatedButton(
                  onPressed: () {
                    final amount = double.tryParse(amountController.text);
                    if (amount != null && amount > 0) {
                      final item = ExpenseItem(
                        category: selectedCategory,
                        amount: amount,
                        date: DateTime.now(),
                        notes: notesController.text.isEmpty ? null : notesController.text,
                      );
                      context.read<CropProvider>().addExpense(record.id, item);
                      Navigator.pop(context);
                      
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Expense added successfully'),
                          backgroundColor: Color(0xFF00D68F),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00D68F)),
                  child: const Text('Save', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          }
        );
      },
    );
  }

  void _showHarvestDialog(BuildContext context, CropRecord record) {
    final yieldController = TextEditingController();
    final revenueController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F38),
        title: const Text('Mark as Harvested'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Harvesting ${record.cropName} from ${record.fieldName}'),
            const SizedBox(height: 16),
            TextField(
              controller: yieldController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Actual Yield (kg)',
                labelStyle: TextStyle(color: Colors.white70),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: revenueController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Revenue (₹)',
                labelStyle: TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final yield_ = double.tryParse(yieldController.text) ?? 0;
              final revenue = double.tryParse(revenueController.text) ?? 0;
              context.read<CropProvider>().markAsHarvested(record.id, yield_, revenue);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00D68F)),
            child: const Text('Harvest', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
