class MarketPrice {
  final String cropId;
  final String cropName;
  final String cropNameHi;
  final String icon;
  final int price; // modal price per quintal
  final int minPrice;
  final int maxPrice;
  final double changePercent;
  final String unit;
  final String mandi;
  final DateTime date;
  final String? variety;
  final String? grade;
  final String? state;
  final String? district;
  
  MarketPrice({
    required this.cropId,
    required this.cropName,
    required this.cropNameHi,
    required this.icon,
    required this.price,
    required this.minPrice,
    required this.maxPrice,
    required this.changePercent,
    required this.unit,
    required this.mandi,
    required this.date,
    this.variety,
    this.grade,
    this.state,
    this.district,
  });
  
  /// Parse from data.gov.in API response
  factory MarketPrice.fromApiJson(Map<String, dynamic> json) {
    final commodity = json['commodity'] ?? 'Unknown';
    final cropId = commodity.toString().toLowerCase().replaceAll(' ', '_');
    
    // Parse date (format: "26/02/2026")
    DateTime parsedDate;
    try {
      final parts = (json['arrival_date'] ?? '').toString().split('/');
      if (parts.length == 3) {
        parsedDate = DateTime(
          int.parse(parts[2]),
          int.parse(parts[1]),
          int.parse(parts[0]),
        );
      } else {
        parsedDate = DateTime.now();
      }
    } catch (_) {
      parsedDate = DateTime.now();
    }
    
    return MarketPrice(
      cropId: cropId,
      cropName: commodity.toString(),
      cropNameHi: _getHindiName(commodity.toString()),
      icon: _getIcon(commodity.toString()),
      price: (json['modal_price'] ?? 0).toInt(),
      minPrice: (json['min_price'] ?? 0).toInt(),
      maxPrice: (json['max_price'] ?? 0).toInt(),
      changePercent: 0.0, // API doesn't provide change data
      unit: 'per quintal',
      mandi: json['market'] ?? 'Unknown',
      date: parsedDate,
      variety: json['variety']?.toString(),
      grade: json['grade']?.toString(),
      state: json['state']?.toString(),
      district: json['district']?.toString(),
    );
  }
  
  /// Get emoji icon for common commodities
  static String _getIcon(String commodity) {
    final c = commodity.toLowerCase();
    if (c.contains('wheat')) return '🌾';
    if (c.contains('rice') || c.contains('paddy')) return '🌾';
    if (c.contains('cotton')) return '☁️';
    if (c.contains('maize') || c.contains('corn')) return '🌽';
    if (c.contains('groundnut') || c.contains('peanut')) return '🥜';
    if (c.contains('soyabean') || c.contains('soybean')) return '🫘';
    if (c.contains('onion')) return '🧅';
    if (c.contains('potato')) return '🥔';
    if (c.contains('tomato')) return '🍅';
    if (c.contains('garlic')) return '🧄';
    if (c.contains('mustard')) return '🌼';
    if (c.contains('gram') || c.contains('chana')) return '🫘';
    if (c.contains('sugarcane')) return '🎋';
    if (c.contains('banana')) return '🍌';
    if (c.contains('apple')) return '🍎';
    if (c.contains('grapes')) return '🍇';
    if (c.contains('mango')) return '🥭';
    if (c.contains('orange') || c.contains('mosambi')) return '🍊';
    if (c.contains('watermelon')) return '🍉';
    if (c.contains('lemon') || c.contains('lime')) return '🍋';
    if (c.contains('chilli') || c.contains('pepper')) return '🌶️';
    if (c.contains('brinjal') || c.contains('eggplant')) return '🍆';
    if (c.contains('cabbage')) return '🥬';
    if (c.contains('carrot')) return '🥕';
    if (c.contains('cauliflower')) return '🥦';
    if (c.contains('peas')) return '🟢';
    if (c.contains('cucumber')) return '🥒';
    if (c.contains('pumpkin')) return '🎃';
    if (c.contains('coconut')) return '🥥';
    if (c.contains('ginger')) return '🫚';
    if (c.contains('turmeric')) return '🟡';
    if (c.contains('coriander')) return '🌿';
    return '🌱';
  }
  
  /// Get Hindi name for common commodities
  static String _getHindiName(String commodity) {
    final map = {
      'Wheat': 'गेहूं',
      'Rice': 'चावल', 'Paddy(Dhan)': 'धान',
      'Cotton': 'कपास',
      'Maize': 'मक्का',
      'Groundnut': 'मूंगफली',
      'Soyabean': 'सोयाबीन',
      'Onion': 'प्याज',
      'Potato': 'आलू',
      'Tomato': 'टमाटर',
      'Garlic': 'लहसुन',
      'Mustard': 'सरसों',
      'Gram': 'चना', 'Bengal Gram(Gram)(Whole)': 'चना',
      'Sugarcane': 'गन्ना',
      'Banana': 'केला',
      'Apple': 'सेब',
      'Grapes': 'अंगूर',
      'Mango': 'आम',
      'Orange': 'संतरा',
      'Watermelon': 'तरबूज',
      'Lemon': 'नींबू',
      'Green Chilli': 'हरी मिर्च',
      'Brinjal': 'बैंगन',
      'Cabbage': 'पत्ता गोभी',
      'Carrot': 'गाजर',
      'Cauliflower': 'फूल गोभी',
      'Green Peas': 'हरी मटर',
      'Cucumber': 'खीरा',
      'Pumpkin': 'कद्दू',
      'Coconut': 'नारियल',
      'Ginger': 'अदरक',
      'Turmeric': 'हल्दी',
      'Coriander': 'धनिया',
      'Bitter gourd': 'करेला',
      'Bottle gourd': 'लौकी',
      'Seetapal': 'सीताफल',
      'Bajra(Pearl Millet/Cumbu)': 'बाजरा',
      'Jowar(Sorghum)': 'ज्वार',
      'Barley (Jau)': 'जौ',
      'Moong(Green Gram)(Whole)': 'मूंग',
    };
    
    // Try exact match first, then partial
    if (map.containsKey(commodity)) return map[commodity]!;
    for (final entry in map.entries) {
      if (commodity.toLowerCase().contains(entry.key.toLowerCase())) {
        return entry.value;
      }
    }
    return commodity;
  }
  
  // Demo prices (fallback when API is unavailable)
  static List<MarketPrice> getDemoPrices(String mandi) {
    final now = DateTime.now();
    
    final priceMultiplier = {
      'Gujarat': 1.0,
      'Maharashtra': 1.05,
      'Rajasthan': 0.97,
      'Madhya Pradesh': 0.92,
      'Uttar Pradesh': 0.95,
      'Punjab': 0.98,
      'Haryana': 1.0,
      'Karnataka': 1.02,
    }[mandi] ?? 1.0;
    
    return [
      MarketPrice(cropId: 'wheat', cropName: 'Wheat', cropNameHi: 'गेहूं', icon: '🌾', price: (2400 * priceMultiplier).round(), minPrice: (2200 * priceMultiplier).round(), maxPrice: (2600 * priceMultiplier).round(), changePercent: 2.5, unit: 'per quintal', mandi: mandi, date: now),
      MarketPrice(cropId: 'rice', cropName: 'Rice (Basmati)', cropNameHi: 'बासमती चावल', icon: '🌾', price: (3800 * priceMultiplier).round(), minPrice: (3500 * priceMultiplier).round(), maxPrice: (4200 * priceMultiplier).round(), changePercent: 1.8, unit: 'per quintal', mandi: mandi, date: now),
      MarketPrice(cropId: 'cotton', cropName: 'Cotton', cropNameHi: 'कपास', icon: '☁️', price: (6500 * priceMultiplier).round(), minPrice: (6000 * priceMultiplier).round(), maxPrice: (7000 * priceMultiplier).round(), changePercent: -1.2, unit: 'per quintal', mandi: mandi, date: now),
      MarketPrice(cropId: 'groundnut', cropName: 'Groundnut', cropNameHi: 'मूंगफली', icon: '🥜', price: (5200 * priceMultiplier).round(), minPrice: (4800 * priceMultiplier).round(), maxPrice: (5600 * priceMultiplier).round(), changePercent: 3.2, unit: 'per quintal', mandi: mandi, date: now),
      MarketPrice(cropId: 'onion', cropName: 'Onion', cropNameHi: 'प्याज', icon: '🧅', price: (1200 * priceMultiplier).round(), minPrice: (900 * priceMultiplier).round(), maxPrice: (1500 * priceMultiplier).round(), changePercent: 8.5, unit: 'per quintal', mandi: mandi, date: now),
      MarketPrice(cropId: 'potato', cropName: 'Potato', cropNameHi: 'आलू', icon: '🥔', price: (800 * priceMultiplier).round(), minPrice: (600 * priceMultiplier).round(), maxPrice: (1000 * priceMultiplier).round(), changePercent: -2.3, unit: 'per quintal', mandi: mandi, date: now),
      MarketPrice(cropId: 'tomato', cropName: 'Tomato', cropNameHi: 'टमाटर', icon: '🍅', price: (1500 * priceMultiplier).round(), minPrice: (1200 * priceMultiplier).round(), maxPrice: (1800 * priceMultiplier).round(), changePercent: 5.2, unit: 'per quintal', mandi: mandi, date: now),
    ];
  }
}
