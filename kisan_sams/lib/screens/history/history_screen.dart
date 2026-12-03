import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/crop_provider.dart';
import '../../providers/farm_profile_provider.dart';
import '../../models/crop.dart';
import '../../services/pdf_export_service.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.history),
        actions: [
          Consumer2<CropProvider, FarmProfileProvider>(
            builder: (context, cropProvider, profileProvider, _) {
              if (cropProvider.records.isEmpty) return const SizedBox.shrink();
              return IconButton(
                icon: const Icon(Icons.picture_as_pdf, color: Color(0xFF00D68F)),
                onPressed: () async {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Generating Farm Report...')),
                  );
                  try {
                    await PdfExportService.generateAndPrintFarmReport(
                      profile: profileProvider.profile,
                      records: cropProvider.records,
                      totalRevenue: cropProvider.totalRevenue,
                      totalExpenses: cropProvider.totalExpenses,
                    );
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to generate PDF: \$e'), backgroundColor: Colors.red),
                      );
                    }
                  }
                },
                tooltip: 'Export Report',
              );
            },
          ),
        ],
      ),
      body: Consumer<CropProvider>(
        builder: (context, cropProvider, _) {
          final allRecords = cropProvider.records;
          
          if (allRecords.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history_rounded,
                    size: 80,
                    color: Colors.white.withOpacity(0.3),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No Crop History',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white.withOpacity(0.5),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add crops in the Crops tab to start tracking',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
                ],
              ),
            );
          }
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Statistics Cards
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Total Crops',
                        allRecords.length.toString(),
                        Icons.grass,
                        const Color(0xFF00D68F),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'Harvested',
                        cropProvider.harvestedRecords.length.toString(),
                        Icons.check_circle,
                        const Color(0xFF00B4D8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Expenses',
                        '₹${_formatNumber(cropProvider.totalExpenses)}',
                        Icons.money_off,
                        const Color(0xFFFF6B6B),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        'Revenue',
                        '₹${_formatNumber(cropProvider.totalRevenue)}',
                        Icons.attach_money,
                        const Color(0xFF00D68F),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                // Profit/Loss Summary
                if (cropProvider.harvestedRecords.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: cropProvider.totalProfit >= 0
                            ? [const Color(0xFF00D68F).withOpacity(0.2), const Color(0xFF00B4D8).withOpacity(0.1)]
                            : [const Color(0xFFFF6B6B).withOpacity(0.2), const Color(0xFFFF9F1C).withOpacity(0.1)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          cropProvider.totalProfit >= 0 ? Icons.trending_up : Icons.trending_down,
                          color: cropProvider.totalProfit >= 0 ? const Color(0xFF00D68F) : const Color(0xFFFF6B6B),
                          size: 40,
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cropProvider.totalProfit >= 0 ? 'Total Profit' : 'Total Loss',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              '₹${_formatNumber(cropProvider.totalProfit.abs())}',
                              style: TextStyle(
                                color: cropProvider.totalProfit >= 0 ? const Color(0xFF00D68F) : const Color(0xFFFF6B6B),
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                
                const SizedBox(height: 24),
                
                // History List
                const Text(
                  'Crop Records',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                
                ...allRecords.map((record) {
                  final crop = Crop.defaultCrops.firstWhere(
                    (c) => c.id == record.cropId,
                    orElse: () => Crop.defaultCrops.first,
                  );
                  
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1F38),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: record.isHarvested
                            ? const Color(0xFF00D68F).withOpacity(0.3)
                            : const Color(0xFF00B4D8).withOpacity(0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(crop.icon ?? '🌱', style: const TextStyle(fontSize: 28)),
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
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    record.fieldName,
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.6),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: record.isHarvested
                                    ? const Color(0xFF00D68F).withOpacity(0.2)
                                    : const Color(0xFF00B4D8).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                record.isHarvested ? 'Harvested' : 'Active',
                                style: TextStyle(
                                  color: record.isHarvested
                                      ? const Color(0xFF00D68F)
                                      : const Color(0xFF00B4D8),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _buildInfoChip(Icons.calendar_today, 'Sown: ${_formatDate(record.sowingDate)}'),
                            const SizedBox(width: 8),
                            if (record.harvestDate != null)
                              _buildInfoChip(Icons.check_circle, 'Harvested: ${_formatDate(record.harvestDate!)}'),
                          ],
                        ),
                        if (record.isHarvested) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              if (record.actualYield != null)
                                _buildInfoChip(Icons.scale, 'Yield: ${record.actualYield}kg'),
                              const SizedBox(width: 8),
                              if (record.revenue != null)
                                _buildInfoChip(Icons.attach_money, '₹${_formatNumber(record.revenue!)}'),
                            ],
                          ),
                        ],
                        if (record.totalExpenses > 0) ...[
                          const SizedBox(height: 12),
                          const Divider(color: Colors.white24, height: 1),
                          const SizedBox(height: 8),
                          Text(
                            'Expenses: ₹${_formatNumber(record.totalExpenses)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          ...record.expenseItems.map((item) => Padding(
                            padding: const EdgeInsets.only(bottom: 2),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '• ${item.category}${item.notes != null ? ' (${item.notes})' : ''}',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.7),
                                      fontSize: 11,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  '-₹${item.amount.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    color: Color(0xFFFF6B6B),
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          )),
                        ],
                      ],
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 11,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white.withOpacity(0.6)),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
  
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
  
  String _formatNumber(double number) {
    if (number >= 100000) {
      return '${(number / 100000).toStringAsFixed(1)}L';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toStringAsFixed(0);
  }
}
