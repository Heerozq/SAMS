class ExpenseItem {
  final String category;
  final double amount;
  final DateTime date;
  final String? notes;

  ExpenseItem({
    required this.category,
    required this.amount,
    required this.date,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
    'category': category,
    'amount': amount,
    'date': date.toIso8601String(),
    'notes': notes,
  };

  factory ExpenseItem.fromJson(Map<dynamic, dynamic> json) {
    return ExpenseItem(
      category: json['category'] ?? 'Other',
      amount: json['amount']?.toDouble() ?? 0.0,
      date: json['date'] != null ? DateTime.tryParse(json['date']) ?? DateTime.now() : DateTime.now(),
      notes: json['notes'],
    );
  }
}

class CropRecord {
  String id;
  String cropId; // Reference to Crop
  String cropName;
  String fieldName; // e.g., "North Field", "Plot A"
  String soilType;
  String season;
  DateTime sowingDate;
  DateTime? harvestDate;
  double? expectedYield; // in kg
  double? actualYield;
  double? legacyExpenses; // Keep for backward compatibility
  List<ExpenseItem> expenseItems; // New detailed expenses
  double? revenue;
  String? notes;
  String status; // active, harvested, failed
  
  CropRecord({
    required this.id,
    required this.cropId,
    required this.cropName,
    required this.fieldName,
    required this.soilType,
    required this.season,
    required this.sowingDate,
    this.harvestDate,
    this.expectedYield,
    this.actualYield,
    double? expenses, // Maps to legacy if provided
    List<ExpenseItem>? expenseItems,
    this.revenue,
    this.notes,
    this.status = 'active',
  }) : legacyExpenses = expenses, 
       expenseItems = expenseItems ?? [];
  
  double get totalExpenses {
    final sumItems = expenseItems.fold(0.0, (sum, item) => sum + item.amount);
    return sumItems > 0 ? sumItems : (legacyExpenses ?? 0.0);
  }
  
  double get profit => (revenue ?? 0) - totalExpenses;
  
  int get daysElapsed => DateTime.now().difference(sowingDate).inDays;
  
  bool get isActive => status == 'active';
  bool get isHarvested => status == 'harvested';
}
