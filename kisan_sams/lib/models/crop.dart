class Crop {
  String id;
  String name;
  String nameHi; // Hindi name
  String season; // kharif, rabi, zaid
  int growthDays; // Days to harvest
  double minTemp;
  double maxTemp;
  int waterNeed; // 1-5 scale
  String soilType; // suitable soil types
  String? icon;
  
  Crop({
    required this.id,
    required this.name,
    required this.nameHi,
    required this.season,
    required this.growthDays,
    required this.minTemp,
    required this.maxTemp,
    required this.waterNeed,
    required this.soilType,
    this.icon,
  });
  
  // Pre-defined crops database
  static List<Crop> get defaultCrops => [
    // Kharif Crops (June-October)
    Crop(id: 'rice', name: 'Rice', nameHi: 'चावल', season: 'kharif', growthDays: 120, minTemp: 20, maxTemp: 35, waterNeed: 5, soilType: 'clay,loamy', icon: '🌾'),
    Crop(id: 'cotton', name: 'Cotton', nameHi: 'कपास', season: 'kharif', growthDays: 180, minTemp: 21, maxTemp: 35, waterNeed: 3, soilType: 'loamy,sandy', icon: '☁️'),
    Crop(id: 'maize', name: 'Maize', nameHi: 'मक्का', season: 'kharif', growthDays: 100, minTemp: 18, maxTemp: 32, waterNeed: 3, soilType: 'loamy', icon: '🌽'),
    Crop(id: 'soybean', name: 'Soybean', nameHi: 'सोयाबीन', season: 'kharif', growthDays: 100, minTemp: 20, maxTemp: 30, waterNeed: 3, soilType: 'loamy,clay', icon: '🫘'),
    Crop(id: 'groundnut', name: 'Groundnut', nameHi: 'मूंगफली', season: 'kharif', growthDays: 120, minTemp: 25, maxTemp: 35, waterNeed: 2, soilType: 'sandy,loamy', icon: '🥜'),
    Crop(id: 'sugarcane', name: 'Sugarcane', nameHi: 'गन्ना', season: 'kharif', growthDays: 365, minTemp: 20, maxTemp: 35, waterNeed: 5, soilType: 'loamy,clay', icon: '🎋'),
    Crop(id: 'bajra', name: 'Pearl Millet', nameHi: 'बाजरा', season: 'kharif', growthDays: 90, minTemp: 25, maxTemp: 35, waterNeed: 1, soilType: 'sandy,loamy', icon: '🌾'),
    Crop(id: 'jowar', name: 'Sorghum', nameHi: 'ज्वार', season: 'kharif', growthDays: 110, minTemp: 25, maxTemp: 35, waterNeed: 2, soilType: 'loamy,clay', icon: '🌾'),
    
    // Rabi Crops (October-March)
    Crop(id: 'wheat', name: 'Wheat', nameHi: 'गेहूं', season: 'rabi', growthDays: 130, minTemp: 10, maxTemp: 25, waterNeed: 3, soilType: 'loamy,clay', icon: '🌾'),
    Crop(id: 'mustard', name: 'Mustard', nameHi: 'सरसों', season: 'rabi', growthDays: 120, minTemp: 10, maxTemp: 25, waterNeed: 2, soilType: 'loamy', icon: '🌼'),
    Crop(id: 'gram', name: 'Chickpea', nameHi: 'चना', season: 'rabi', growthDays: 100, minTemp: 15, maxTemp: 25, waterNeed: 2, soilType: 'loamy,sandy', icon: '🫘'),
    Crop(id: 'barley', name: 'Barley', nameHi: 'जौ', season: 'rabi', growthDays: 100, minTemp: 8, maxTemp: 20, waterNeed: 2, soilType: 'loamy', icon: '🌾'),
    Crop(id: 'peas', name: 'Peas', nameHi: 'मटर', season: 'rabi', growthDays: 70, minTemp: 10, maxTemp: 20, waterNeed: 3, soilType: 'loamy', icon: '🟢'),
    Crop(id: 'potato', name: 'Potato', nameHi: 'आलू', season: 'rabi', growthDays: 100, minTemp: 15, maxTemp: 25, waterNeed: 4, soilType: 'sandy,loamy', icon: '🥔'),
    Crop(id: 'onion', name: 'Onion', nameHi: 'प्याज', season: 'rabi', growthDays: 150, minTemp: 13, maxTemp: 24, waterNeed: 3, soilType: 'loamy', icon: '🧅'),
    Crop(id: 'garlic', name: 'Garlic', nameHi: 'लहसुन', season: 'rabi', growthDays: 150, minTemp: 10, maxTemp: 22, waterNeed: 2, soilType: 'loamy,sandy', icon: '🧄'),
    
    // Zaid Crops (March-June)
    Crop(id: 'watermelon', name: 'Watermelon', nameHi: 'तरबूज', season: 'zaid', growthDays: 90, minTemp: 25, maxTemp: 40, waterNeed: 4, soilType: 'sandy,loamy', icon: '🍉'),
    Crop(id: 'muskmelon', name: 'Muskmelon', nameHi: 'खरबूजा', season: 'zaid', growthDays: 80, minTemp: 25, maxTemp: 40, waterNeed: 3, soilType: 'sandy,loamy', icon: '🍈'),
    Crop(id: 'cucumber', name: 'Cucumber', nameHi: 'खीरा', season: 'zaid', growthDays: 60, minTemp: 18, maxTemp: 35, waterNeed: 4, soilType: 'loamy', icon: '🥒'),
    Crop(id: 'bittergourd', name: 'Bitter Gourd', nameHi: 'करेला', season: 'zaid', growthDays: 60, minTemp: 25, maxTemp: 35, waterNeed: 3, soilType: 'loamy', icon: '🥒'),
    Crop(id: 'pumpkin', name: 'Pumpkin', nameHi: 'कद्दू', season: 'zaid', growthDays: 100, minTemp: 20, maxTemp: 35, waterNeed: 3, soilType: 'loamy', icon: '🎃'),
    Crop(id: 'moong', name: 'Green Gram', nameHi: 'मूंग', season: 'zaid', growthDays: 60, minTemp: 25, maxTemp: 35, waterNeed: 2, soilType: 'loamy,sandy', icon: '🫘'),
  ];
}

enum SoilType {
  clay,
  sandy,
  loamy,
  silt,
  peat,
  chalky,
}

extension SoilTypeExtension on SoilType {
  String get displayName {
    switch (this) {
      case SoilType.clay: return 'Clay';
      case SoilType.sandy: return 'Sandy';
      case SoilType.loamy: return 'Loamy';
      case SoilType.silt: return 'Silt';
      case SoilType.peat: return 'Peat';
      case SoilType.chalky: return 'Chalky';
    }
  }
  
  String get displayNameHi {
    switch (this) {
      case SoilType.clay: return 'चिकनी मिट्टी';
      case SoilType.sandy: return 'बलुई मिट्टी';
      case SoilType.loamy: return 'दोमट मिट्टी';
      case SoilType.silt: return 'गाद मिट्टी';
      case SoilType.peat: return 'पीट मिट्टी';
      case SoilType.chalky: return 'चूना मिट्टी';
    }
  }
  
  String get description {
    switch (this) {
      case SoilType.clay: return 'Heavy, holds water well, slow drainage';
      case SoilType.sandy: return 'Light, drains quickly, low nutrients';
      case SoilType.loamy: return 'Ideal mix, good drainage and nutrients';
      case SoilType.silt: return 'Fine particles, holds moisture, fertile';
      case SoilType.peat: return 'High organic matter, acidic, retains water';
      case SoilType.chalky: return 'Alkaline, stony, free-draining';
    }
  }
}

enum Season {
  kharif,
  rabi,
  zaid,
}

extension SeasonExtension on Season {
  String get displayName {
    switch (this) {
      case Season.kharif: return 'Kharif (Jun-Oct)';
      case Season.rabi: return 'Rabi (Oct-Mar)';
      case Season.zaid: return 'Zaid (Mar-Jun)';
    }
  }
  
  String get displayNameHi {
    switch (this) {
      case Season.kharif: return 'खरीफ (जून-अक्टूबर)';
      case Season.rabi: return 'रबी (अक्टूबर-मार्च)';
      case Season.zaid: return 'जायद (मार्च-जून)';
    }
  }
  
  static Season getCurrentSeason() {
    final month = DateTime.now().month;
    if (month >= 6 && month <= 9) return Season.kharif;
    if (month >= 10 || month <= 3) return Season.rabi;
    return Season.zaid;
  }
}
