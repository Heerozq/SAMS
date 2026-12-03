import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:hive_flutter/hive_flutter.dart';

class AIService {
  // Pass via --dart-define=GEMINI_API_KEY=... or configure in app Settings
  static const String _defaultApiKey = String.fromEnvironment('GEMINI_API_KEY');
  
  static String get _apiKey {
    final box = Hive.box('settings');
    return box.get('geminiApiKey', defaultValue: _defaultApiKey);
  }
  
  static void setApiKey(String key) {
    final box = Hive.box('settings');
    box.put('geminiApiKey', key);
  }
  
  static String get currentApiKey => _apiKey;
  
  static bool get hasApiKey => _apiKey.isNotEmpty;

  // Farming context for better responses
  static const String _farmingContext = '''
You are an expert AI farming assistant for Indian farmers. You help with:
- Crop selection based on soil type, season, and climate
- Pest and disease identification and treatment
- Irrigation and water management
- Fertilizer recommendations
- Weather-based farming advice
- Government schemes and subsidies information
- Market prices and selling advice

Respond in a helpful, practical way. Use simple language. Include local crop names in Hindi when relevant.
Keep responses concise (2-3 paragraphs max) unless detailed information is specifically requested.
''';

  static Future<String> getResponse(String userMessage) async {
    if (!hasApiKey) {
      return _getFallbackResponse(userMessage);
    }
    
    // Try with retry for rate limiting
    for (int attempt = 0; attempt < 3; attempt++) {
      try {
        final model = GenerativeModel(
          model: 'gemini-2.5-flash',
          apiKey: _apiKey,
          generationConfig: GenerationConfig(
            temperature: 0.7,
            maxOutputTokens: 500,
          ),
        );
        
        final prompt = '$_farmingContext\n\nUser question: $userMessage';
        final content = [Content.text(prompt)];
        final response = await model.generateContent(content);
        
        if (response.text != null && response.text!.isNotEmpty) {
          return response.text!;
        }
        return _getFallbackResponse(userMessage);
        
      } on ServerException catch (e) {
        // Rate limited or server error
        if (e.message.contains('429') || e.message.contains('RESOURCE_EXHAUSTED')) {
          if (attempt < 2) {
            await Future.delayed(Duration(seconds: 4 + (attempt * 3)));
            continue;
          }
          return '⏳ **Rate Limited**\n\nToo many requests. Please wait 30 seconds and try again.\n\nMeanwhile, here\'s an offline answer:\n\n${_getFallbackResponse(userMessage)}';
        }
        if (attempt < 2) {
          await Future.delayed(const Duration(seconds: 2));
          continue;
        }
        return '⚠️ **Server Error**\n\n${e.message}\n\nOffline answer:\n\n${_getFallbackResponse(userMessage)}';
        
      } on InvalidApiKey {
        return '🔑 **Invalid API Key**\n\nYour Gemini API key is not valid. Please update it in Settings → AI Chatbot.\n\nOffline answer:\n\n${_getFallbackResponse(userMessage)}';
        
      } catch (e) {
        if (attempt < 2) {
          await Future.delayed(const Duration(seconds: 2));
          continue;
        }
        return '📡 **Connection Error**\n\nCouldn\'t reach the AI. Check your internet.\n\nOffline answer:\n\n${_getFallbackResponse(userMessage)}';
      }
    }
    return _getFallbackResponse(userMessage);
  }
  
  // Fallback responses when API is unavailable
  static String _getFallbackResponse(String question) {
    final q = question.toLowerCase();
    
    // Water/Irrigation questions
    if (q.contains('water') || q.contains('irrigation') || q.contains('सिंचाई')) {
      return '''💧 **Irrigation Tips:**

For optimal irrigation:
• Water early morning (6-8 AM) or evening (5-7 PM)
• Check soil moisture before watering - if dry 2 inches deep, water needed
• Most crops need 1-2 inches water per week
• Use drip irrigation to save 30-50% water

For your specific crop, consider the growth stage - seedlings need frequent light watering, mature plants need deep watering less often.''';
    }
    
    // Pest/Disease questions
    if (q.contains('pest') || q.contains('disease') || q.contains('कीट') || q.contains('रोग')) {
      return '''🐛 **Pest & Disease Management:**

**Organic Solutions:**
• Neem oil spray (5ml per liter water) - effective against most pests
• Garlic-chili spray for aphids and whiteflies
• Crop rotation prevents soil-borne diseases

**Warning Signs:**
• Yellow leaves = nutrient deficiency or overwatering
• Spots on leaves = fungal infection
• Wilting = root problems or underwatering

For serious infestations, consult your local Krishi Vigyan Kendra (KVK).''';
    }
    
    // Fertilizer questions
    if (q.contains('fertilizer') || q.contains('nutrient') || q.contains('खाद') || q.contains('उर्वरक')) {
      return '''🌱 **Fertilizer Recommendations:**

**NPK Basics:**
• N (Nitrogen) - for leafy growth
• P (Phosphorus) - for roots and flowers
• K (Potassium) - for fruit and disease resistance

**Application Tips:**
• Do a soil test first (free at KVK)
• Apply at root zone, not on leaves
• Water after applying granular fertilizers

**Organic Options:**
• Vermicompost: 2-3 kg per sq meter
• Cow dung manure: Well decomposed, 5 kg per sq meter
• Green manure: Dhaincha, Sesbania''';
    }
    
    // Weather questions
    if (q.contains('weather') || q.contains('rain') || q.contains('मौसम') || q.contains('बारिश')) {
      return '''🌤️ **Weather-Based Farming Tips:**

**Before Rain:**
• Complete pesticide spraying 24 hours before rain
• Ensure proper drainage in fields
• Cover harvested produce

**During Hot Weather (>35°C):**
• Mulch around plants to retain moisture
• Irrigate in evening only
• Provide shade for sensitive crops

**During Cold (Frost Risk):**
• Cover crops with plastic/straw at night
• Irrigate evening before expected frost
• Avoid pruning during cold spells

Check the weather widget in Dashboard for current conditions!''';
    }
    
    // Crop selection questions
    if (q.contains('crop') || q.contains('plant') || q.contains('फसल') || q.contains('उगाना')) {
      return '''🌾 **Crop Selection Guide:**

**Current Season Recommendations:**

*Kharif (Jun-Oct):* Rice, Cotton, Maize, Soybean, Groundnut
*Rabi (Oct-Mar):* Wheat, Mustard, Gram, Potato, Onion
*Zaid (Mar-Jun):* Watermelon, Cucumber, Moong, Vegetables

**Based on Soil Type:**
• Clay soil: Rice, Wheat, Cotton
• Sandy soil: Groundnut, Watermelon, Carrot
• Loamy soil: Most crops (ideal soil)

👉 Go to the Crops tab to select your soil type and see personalized recommendations!''';
    }
    
    // Soil questions
    if (q.contains('soil') || q.contains('मिट्टी')) {
      return '''🏔️ **Soil Management:**

**Soil Types:**
• **Clay** - Heavy, holds water, needs gypsum to improve
• **Sandy** - Light, drains fast, add organic matter
• **Loamy** - Ideal, balanced drainage and nutrients

**Improve Your Soil:**
• Add compost/vermicompost yearly
• Practice crop rotation
• Green manuring with Dhaincha
• Avoid burning crop residue

**Soil Testing:**
Free soil testing available at:
• Krishi Vigyan Kendra (KVK)
• Agricultural Universities
• Soil Testing Labs (₹50-100)''';
    }
    
    // Government schemes
    if (q.contains('scheme') || q.contains('subsidy') || q.contains('government') || q.contains('योजना') || q.contains('सरकार')) {
      return '''💰 **Government Schemes for Farmers:**

**PM Kisan Samman Nidhi:**
• ₹6,000/year in 3 installments
• Direct bank transfer
• Apply: pmkisan.gov.in

**Pradhan Mantri Fasal Bima Yojana:**
• Crop insurance at 2% premium
• Covers natural calamities
• Apply through bank or CSC

**Kisan Credit Card:**
• Low interest farm loans
• Up to ₹3 lakh at 4% interest
• Apply at any bank

**Soil Health Card:**
• Free soil testing
• Fertilizer recommendations
• Apply at local agriculture office''';
    }
    
    // Default response
    return '''🌾 **Kisan SAMS Assistant**

I can help you with:
• 💧 Irrigation and water management
• 🐛 Pest and disease control
• 🌱 Fertilizer recommendations
• 🌤️ Weather-based farming advice
• 🌾 Crop selection guidance
• 💰 Government schemes info

Ask me anything about farming! For example:
- "How much water does wheat need?"
- "How to control aphids organically?"
- "Which crops grow best in clay soil?"

I'm currently in offline mode. Please check your internet connection and try again.''';
  }
}
