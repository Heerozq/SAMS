import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/crop.dart';
import '../models/crop_record.dart';

class CropProvider extends ChangeNotifier {
  final Box _cropsBox = Hive.box('crops');
  
  List<CropRecord> _records = [];
  String? _selectedSoilType;
  String? _selectedSeason;
  
  List<CropRecord> get records => _records;
  List<CropRecord> get activeRecords => _records.where((r) => r.isActive).toList();
  List<CropRecord> get harvestedRecords => _records.where((r) => r.isHarvested).toList();
  
  String? get selectedSoilType => _selectedSoilType;
  String? get selectedSeason => _selectedSeason;
  
  CropProvider() {
    _loadRecords();
  }
  
  void _loadRecords() {
    final recordsJson = _cropsBox.get('records', defaultValue: <dynamic>[]);
    _records = (recordsJson as List).map((json) {
      return CropRecord(
        id: json['id'] ?? '',
        cropId: json['cropId'] ?? '',
        cropName: json['cropName'] ?? '',
        fieldName: json['fieldName'] ?? '',
        soilType: json['soilType'] ?? '',
        season: json['season'] ?? '',
        sowingDate: DateTime.tryParse(json['sowingDate'] ?? '') ?? DateTime.now(),
        harvestDate: json['harvestDate'] != null ? DateTime.tryParse(json['harvestDate']) : null,
        expectedYield: json['expectedYield']?.toDouble(),
        actualYield: json['actualYield']?.toDouble(),
        expenses: json['expenses']?.toDouble(),
        expenseItems: (json['expenseItems'] as List<dynamic>?)
            ?.map((e) => ExpenseItem.fromJson(e as Map))
            .toList(),
        revenue: json['revenue']?.toDouble(),
        notes: json['notes'],
        status: json['status'] ?? 'active',
      );
    }).toList();
    
    _selectedSoilType = _cropsBox.get('selectedSoilType');
    _selectedSeason = _cropsBox.get('selectedSeason');
    notifyListeners();
  }
  
  void _saveRecords() {
    final recordsJson = _records.map((r) => {
      'id': r.id,
      'cropId': r.cropId,
      'cropName': r.cropName,
      'fieldName': r.fieldName,
      'soilType': r.soilType,
      'season': r.season,
      'sowingDate': r.sowingDate.toIso8601String(),
      'harvestDate': r.harvestDate?.toIso8601String(),
      'expectedYield': r.expectedYield,
      'actualYield': r.actualYield,
      'expenses': r.legacyExpenses,
      'expenseItems': r.expenseItems.map((e) => e.toJson()).toList(),
      'revenue': r.revenue,
      'notes': r.notes,
      'status': r.status,
    }).toList();
    _cropsBox.put('records', recordsJson);
  }
  
  void setSoilType(String? type) {
    _selectedSoilType = type;
    _cropsBox.put('selectedSoilType', type);
    notifyListeners();
  }
  
  void setSeason(String? season) {
    _selectedSeason = season;
    _cropsBox.put('selectedSeason', season);
    notifyListeners();
  }
  
  void addRecord(CropRecord record) {
    _records.insert(0, record);
    _saveRecords();
    notifyListeners();
  }
  
  void updateRecord(CropRecord record) {
    final index = _records.indexWhere((r) => r.id == record.id);
    if (index != -1) {
      _records[index] = record;
      _saveRecords();
      notifyListeners();
    }
  }
  
  void deleteRecord(String id) {
    _records.removeWhere((r) => r.id == id);
    _saveRecords();
    notifyListeners();
  }
  
  void markAsHarvested(String id, double actualYield, double revenue) {
    final index = _records.indexWhere((r) => r.id == id);
    if (index != -1) {
      _records[index] = CropRecord(
        id: _records[index].id,
        cropId: _records[index].cropId,
        cropName: _records[index].cropName,
        fieldName: _records[index].fieldName,
        soilType: _records[index].soilType,
        season: _records[index].season,
        sowingDate: _records[index].sowingDate,
        harvestDate: DateTime.now(),
        expectedYield: _records[index].expectedYield,
        actualYield: actualYield,
        expenses: _records[index].legacyExpenses,
        expenseItems: _records[index].expenseItems,
        revenue: revenue,
        notes: _records[index].notes,
        status: 'harvested',
      );
      _saveRecords();
      notifyListeners();
    }
  }
  
  void addExpense(String cropRecordId, ExpenseItem expense) {
    final index = _records.indexWhere((r) => r.id == cropRecordId);
    if (index != -1) {
      _records[index].expenseItems.add(expense);
      _saveRecords();
      notifyListeners();
    }
  }
  
  // Get recommended crops based on soil type and season
  List<Crop> getRecommendedCrops() {
    return Crop.defaultCrops.where((crop) {
      bool matchesSoil = _selectedSoilType == null || 
          crop.soilType.contains(_selectedSoilType!.toLowerCase());
      bool matchesSeason = _selectedSeason == null || 
          crop.season == _selectedSeason;
      return matchesSoil && matchesSeason;
    }).toList();
  }
  
  // Statistics
  double get totalExpenses => _records.fold(0, (sum, r) => sum + r.totalExpenses);
  double get totalRevenue => _records.fold(0, (sum, r) => sum + (r.revenue ?? 0));
  double get totalProfit => totalRevenue - totalExpenses;
  int get totalActiveCrops => activeRecords.length;
}
