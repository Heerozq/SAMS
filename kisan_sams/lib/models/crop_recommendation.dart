import 'crop.dart';

class ProfitabilityScore {
  final int totalScore; // 0-100
  final int marketScore;
  final int weatherFit;
  final int soilFit;
  final int waterFit;
  final int costEfficiency;
  
  final double estimatedRevenuePerAcre;
  final double estimatedCostPerAcre;
  
  ProfitabilityScore({
    required this.totalScore,
    required this.marketScore,
    required this.weatherFit,
    required this.soilFit,
    required this.waterFit,
    required this.costEfficiency,
    required this.estimatedRevenuePerAcre,
    required this.estimatedCostPerAcre,
  });

  double get estimatedProfitPerAcre => estimatedRevenuePerAcre - estimatedCostPerAcre;
}

class CropRecommendation {
  final Crop crop;
  final ProfitabilityScore score;
  final String recommendationReason;
  final List<String> warningLabels; // e.g., ["High Water Needs", "Price Dropping"]

  CropRecommendation({
    required this.crop,
    required this.score,
    required this.recommendationReason,
    this.warningLabels = const [],
  });
}
