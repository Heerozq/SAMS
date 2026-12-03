import 'package:flutter/foundation.dart';
import '../models/crop.dart';
import '../models/farm_profile.dart';
import '../models/crop_recommendation.dart';
import '../models/market_data.dart';
import '../models/weather_data.dart';

class RecommendationProvider extends ChangeNotifier {
  bool _isLoading = false;
  List<CropRecommendation> _recommendations = [];
  
  bool get isLoading => _isLoading;
  List<CropRecommendation> get recommendations => _recommendations;

  Future<void> generateRecommendations({
    required FarmProfile profile,
    required WeatherData? currentWeather,
    required List<MarketPrice> livePrices,
  }) async {
    if (!profile.isComplete) return;
    
    _isLoading = true;
    notifyListeners();
    
    // Simulate some thinking processing time
    await Future.delayed(const Duration(seconds: 1));
    
    final allCrops = Crop.defaultCrops;
    final List<CropRecommendation> results = [];
    
    final currentSeason = SeasonExtension.getCurrentSeason();
    
    for (final crop in allCrops) {
      int score = 0;
      int marketScore = 50;
      int weatherFit = 50;
      int soilFit = 0;
      int waterFit = 0;
      int costEfficiency = 50;
      
      final warnings = <String>[];
      
      // 1. Season Filter (Hard filter - if wrong season, skip or score very low)
      if (crop.season != currentSeason.name) {
        continue; // Don't recommend off-season crops for now
      }
      
      // 2. Soil Fit (0-100)
      if (profile.soilType != null && crop.soilType.contains(profile.soilType!.name)) {
        soilFit = 100;
        score += 30; // 30% weight
      } else {
        soilFit = 30;
        warnings.add("Sub-optimal soil type");
        score += 10;
      }
      
      // 3. Water Fit (0-100) based on crop waterNeed (1-5) and available water
      // crop.waterNeed: 1 (very low) to 5 (very high)
      int availableWaterScore = 3; // Default moderate
      switch (profile.waterAvailability) {
        case WaterAvailability.abundant: availableWaterScore = 5; break;
        case WaterAvailability.adequate: availableWaterScore = 4; break;
        case WaterAvailability.limited: availableWaterScore = 2; break;
        case WaterAvailability.scarce: availableWaterScore = 1; break;
        default: break;
      }
      
      if (crop.waterNeed <= availableWaterScore) {
        waterFit = 100;
        score += 25; // 25% weight
      } else {
        waterFit = 40;
        warnings.add("High water requirement");
        score += 10;
      }
      
      // 4. Budget & Cost Efficiency (0-100)
      // Estimate cost based on crop type (simplified logic)
      double estCostPerAcre = _getEstimatedCost(crop.id);
      if (profile.budgetPerAcre != null) {
        if (estCostPerAcre <= profile.budgetPerAcre!) {
          costEfficiency = 100;
          score += 15; // 15% weight
        } else {
          costEfficiency = 30;
          warnings.add("Exceeds target budget");
          score += 5;
        }
      } else {
        score += 15; // Neutral
      }
      
      // 5. Market Demand & Price (0-100)
      // Look for this crop in livePrices
      final marketData = livePrices.cast<MarketPrice?>().firstWhere(
        (p) => p?.cropId == crop.id,
        orElse: () => null,
      );
      
      double estRevenuePerAcre = _getEstimatedRevenue(crop.id, marketData?.price);
      
      if (marketData != null) {
        if (marketData.changePercent > 5) {
          marketScore = 90;
          score += 20; // 20% weight
        } else if (marketData.changePercent > 0) {
          marketScore = 70;
          score += 15;
        } else {
          marketScore = 40;
          warnings.add("Recent price drop");
          score += 10;
        }
      } else {
        score += 15; // Neutral if no live data
      }
      
      // 6. Weather Fit (0-100)
      if (currentWeather != null) {
        if (currentWeather.temperature >= crop.minTemp && currentWeather.temperature <= crop.maxTemp) {
          weatherFit = 100;
          score += 10; // 10% weight
        } else {
          weatherFit = 50;
          warnings.add("Current temp outside optimal bounds");
          score += 5;
        }
      } else {
        score += 10;
      }
      
      // Risk appetite adjustment
      if (profile.riskAppetite == RiskAppetite.conservative && marketScore < 50) {
        score -= 10; // Penalize risky crops for conservative farmers
      }
      
      String reason = _generateReason(crop.name, soilFit, waterFit, marketScore);
      
      results.add(
        CropRecommendation(
          crop: crop,
          score: ProfitabilityScore(
            totalScore: score.clamp(0, 100),
            marketScore: marketScore,
            weatherFit: weatherFit,
            soilFit: soilFit,
            waterFit: waterFit,
            costEfficiency: costEfficiency,
            estimatedRevenuePerAcre: estRevenuePerAcre,
            estimatedCostPerAcre: estCostPerAcre,
          ),
          recommendationReason: reason,
          warningLabels: warnings,
        )
      );
    }
    
    // Sort by highest score
    results.sort((a, b) => b.score.totalScore.compareTo(a.score.totalScore));
    
    _recommendations = results;
    _isLoading = false;
    notifyListeners();
  }
  
  String _generateReason(String cropName, int soilFit, int waterFit, int marketScore) {
    if (soilFit == 100 && waterFit == 100) {
      if (marketScore > 70) {
        return "Excellent match for your soil and water. High market demand right now.";
      }
      return "Perfect fit for your farm's physical conditions.";
    } else if (soilFit == 100) {
      return "Grows well in your soil type.";
    } else if (waterFit == 100) {
      return "Fits well within your water limits.";
    }
    return "A viable option for the current season.";
  }
  
  double _getEstimatedCost(String cropId) {
    // Highly simplified mock data per acre in INR
    final costs = {
      'rice': 25000.0,
      'wheat': 15000.0,
      'cotton': 30000.0,
      'sugarcane': 45000.0,
      'groundnut': 18000.0,
      'maize': 12000.0,
      'onion': 35000.0,
      'potato': 40000.0,
      'tomato': 30000.0,
    };
    return costs[cropId] ?? 20000.0; // Default fallback
  }
  
  double _getEstimatedRevenue(String cropId, int? livePriceQuintal) {
    // Estimated yield in quintals per acre
    final yields = {
      'rice': 20.0,
      'wheat': 15.0,
      'cotton': 10.0,
      'sugarcane': 350.0,
      'groundnut': 8.0,
      'maize': 25.0,
      'onion': 80.0,
      'potato': 100.0,
      'tomato': 120.0,
    };
    
    double defaultPrice = 2000.0;
    
    // Calculate est revenue: Yield * Price
    double cropYield = yields[cropId] ?? 15.0;
    double price = (livePriceQuintal?.toDouble()) ?? defaultPrice;
    
    // Sugarcane prices are usually per ton, not quintal in some APIs, 
    // but assuming everything is quintal here for simplicity.
    if (cropId == 'sugarcane') price = 300.0; // ₹300/quintal is standard FRP
    
    return cropYield * price;
  }
}
