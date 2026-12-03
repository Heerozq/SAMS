import 'package:kisan_sams/models/crop.dart';

enum IrrigationSource {
  well,
  borewell,
  canal,
  rainFed,
  drip
}

extension IrrigationSourceExtension on IrrigationSource {
  String get displayName {
    switch (this) {
      case IrrigationSource.well: return 'Well';
      case IrrigationSource.borewell: return 'Borewell';
      case IrrigationSource.canal: return 'Canal';
      case IrrigationSource.rainFed: return 'Rain-fed';
      case IrrigationSource.drip: return 'Drip Irrigation';
    }
  }
}

enum WaterAvailability {
  scarce,
  limited,
  adequate,
  abundant
}

extension WaterAvailabilityExtension on WaterAvailability {
  String get displayName {
    switch (this) {
      case WaterAvailability.scarce: return 'Scarce';
      case WaterAvailability.limited: return 'Limited';
      case WaterAvailability.adequate: return 'Adequate';
      case WaterAvailability.abundant: return 'Abundant';
    }
  }
}

enum RiskAppetite {
  conservative,
  moderate,
  aggressive
}

extension RiskAppetiteExtension on RiskAppetite {
  String get displayName {
    switch (this) {
      case RiskAppetite.conservative: return 'Conservative (Low Risk)';
      case RiskAppetite.moderate: return 'Moderate';
      case RiskAppetite.aggressive: return 'Aggressive (High Risk)';
    }
  }
}

class FarmProfile {
  String? state;
  String? district;
  SoilType? soilType;
  double? landAreaAcres;
  IrrigationSource? irrigationSource;
  WaterAvailability? waterAvailability;
  double? budgetPerAcre;
  RiskAppetite? riskAppetite;

  FarmProfile({
    this.state,
    this.district,
    this.soilType,
    this.landAreaAcres,
    this.irrigationSource,
    this.waterAvailability,
    this.budgetPerAcre,
    this.riskAppetite,
  });

  bool get isComplete {
    return state != null && 
           district != null && 
           soilType != null && 
           landAreaAcres != null && 
           irrigationSource != null && 
           waterAvailability != null && 
           budgetPerAcre != null && 
           riskAppetite != null;
  }

  // Hive Serialization manually for now
  Map<String, dynamic> toJson() {
    return {
      'state': state,
      'district': district,
      'soilType': soilType?.name,
      'landAreaAcres': landAreaAcres,
      'irrigationSource': irrigationSource?.name,
      'waterAvailability': waterAvailability?.name,
      'budgetPerAcre': budgetPerAcre,
      'riskAppetite': riskAppetite?.name,
    };
  }

  factory FarmProfile.fromJson(Map<dynamic, dynamic> json) {
    return FarmProfile(
      state: json['state'],
      district: json['district'],
      soilType: json['soilType'] != null 
          ? SoilType.values.firstWhere((e) => e.name == json['soilType'], orElse: () => SoilType.loamy) 
          : null,
      landAreaAcres: json['landAreaAcres']?.toDouble(),
      irrigationSource: json['irrigationSource'] != null 
          ? IrrigationSource.values.firstWhere((e) => e.name == json['irrigationSource'], orElse: () => IrrigationSource.rainFed) 
          : null,
      waterAvailability: json['waterAvailability'] != null 
          ? WaterAvailability.values.firstWhere((e) => e.name == json['waterAvailability'], orElse: () => WaterAvailability.adequate) 
          : null,
      budgetPerAcre: json['budgetPerAcre']?.toDouble(),
      riskAppetite: json['riskAppetite'] != null 
          ? RiskAppetite.values.firstWhere((e) => e.name == json['riskAppetite'], orElse: () => RiskAppetite.moderate) 
          : null,
    );
  }
}
