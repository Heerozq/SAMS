import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/sensor_data.dart';

class AIService {
  // Pass via --dart-define=GEMINI_API_KEY=... or configure in connection settings
  static String _apiKey = const String.fromEnvironment('GEMINI_API_KEY');
  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  static void setApiKey(String key) {
    _apiKey = key;
  }

  static bool get hasApiKey => _apiKey.isNotEmpty;

  /// Build a system prompt that includes live sensor context
  static String _buildSystemPrompt(SensorData? sensorData) {
    String sensorContext = '';
    if (sensorData != null) {
      sensorContext = '''

Current Sensor Readings from the field:
- Temperature: ${sensorData.tempC.toStringAsFixed(1)}°C (${sensorData.tempF.toStringAsFixed(1)}°F)
- Humidity: ${sensorData.humidity.toStringAsFixed(1)}%
- Heat Index: ${sensorData.heatIndexC.toStringAsFixed(1)}°C
- Soil Moisture: ${sensorData.moisture}%
- Rain: ${sensorData.isRaining ? "Currently raining" : "No rain"}

Use these live readings to give specific, actionable advice. Reference the actual numbers.
''';
    }

    return '''You are SAMS AI — an expert agriculture assistant embedded in the Smart Agriculture Monitoring System.
You help Indian farmers with:
- Crop selection based on soil type, season, and climate
- Pest and disease identification and treatment
- Irrigation and water management based on real sensor data
- Fertilizer recommendations
- Weather-based farming advice
- Government schemes and subsidies information
$sensorContext
Respond in a helpful, practical way. Use simple language.
Include local crop names in Hindi when relevant.
Keep responses concise (2-3 short paragraphs) unless detailed info is requested.
Use emojis sparingly for readability.''';
  }

  /// Send a message and get a response from Gemini, with optional sensor context
  static Future<String> getResponse(
    String userMessage, {
    SensorData? sensorData,
    List<Map<String, String>>? conversationHistory,
  }) async {
    if (!hasApiKey) {
      return _getFallbackResponse(userMessage);
    }

    try {
      // Build contents array with conversation history
      final contents = <Map<String, dynamic>>[];

      // System instruction as the first user turn
      contents.add({
        'role': 'user',
        'parts': [
          {'text': _buildSystemPrompt(sensorData)},
        ],
      });
      contents.add({
        'role': 'model',
        'parts': [
          {
            'text':
                'Understood! I am SAMS AI, ready to help with agriculture advice using your live sensor data. How can I help?'
          },
        ],
      });

      // Add conversation history
      if (conversationHistory != null) {
        for (final msg in conversationHistory) {
          contents.add({
            'role': msg['role'],
            'parts': [
              {'text': msg['text']},
            ],
          });
        }
      }

      // Add current user message
      contents.add({
        'role': 'user',
        'parts': [
          {'text': userMessage},
        ],
      });

      final response = await http
          .post(
            Uri.parse('$_baseUrl?key=$_apiKey'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'contents': contents,
              'generationConfig': {
                'temperature': 0.7,
                'maxOutputTokens': 600,
              },
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final text = data['candidates']?[0]?['content']?['parts']?[0]
            ?['text'];
        return text ?? _getFallbackResponse(userMessage);
      } else {
        return 'API Error (${response.statusCode}). Using offline mode.\n\n${_getFallbackResponse(userMessage)}';
      }
    } catch (e) {
      return 'Connection error. Using offline mode.\n\n${_getFallbackResponse(userMessage)}';
    }
  }

  /// Keyword-based fallback when API is unavailable
  static String _getFallbackResponse(String question) {
    final q = question.toLowerCase();

    if (q.contains('water') ||
        q.contains('irrigation') ||
        q.contains('सिंचाई')) {
      return '''💧 **Irrigation Tips:**

• Water early morning (6-8 AM) or evening (5-7 PM)
• Check soil moisture — if dry 2 inches deep, water is needed
• Most crops need 1-2 inches water per week
• Use drip irrigation to save 30-50% water

Check the Dashboard for your live soil moisture reading!''';
    }

    if (q.contains('pest') ||
        q.contains('disease') ||
        q.contains('कीट') ||
        q.contains('रोग')) {
      return '''🐛 **Pest & Disease Management:**

**Organic Solutions:**
• Neem oil spray (5ml/liter water) — effective against most pests
• Garlic-chili spray for aphids and whiteflies
• Crop rotation prevents soil-borne diseases

**Warning Signs:**
• Yellow leaves → nutrient deficiency or overwatering
• Spots on leaves → fungal infection
• Wilting → root problems or underwatering''';
    }

    if (q.contains('fertilizer') ||
        q.contains('nutrient') ||
        q.contains('खाद')) {
      return '''🌱 **Fertilizer Recommendations:**

**NPK Basics:**
• N (Nitrogen) — leafy growth
• P (Phosphorus) — roots and flowers
• K (Potassium) — fruit and disease resistance

**Organic Options:**
• Vermicompost: 2-3 kg/sq meter
• Cow dung manure: 5 kg/sq meter (well decomposed)
• Green manure: Dhaincha, Sesbania''';
    }

    if (q.contains('weather') ||
        q.contains('rain') ||
        q.contains('मौसम') ||
        q.contains('बारिश')) {
      return '''🌤️ **Weather-Based Tips:**

**Before Rain:** Complete spraying 24h before, ensure drainage
**Hot Weather (>35°C):** Mulch plants, irrigate evenings only
**Cold/Frost:** Cover crops at night, irrigate evening before frost

Check your Dashboard for live rain and temperature data!''';
    }

    if (q.contains('crop') ||
        q.contains('plant') ||
        q.contains('फसल') ||
        q.contains('seed')) {
      return '''🌾 **Crop Selection Guide:**

*Kharif (Jun-Oct):* Rice, Cotton, Maize, Soybean, Groundnut
*Rabi (Oct-Mar):* Wheat, Mustard, Gram, Potato, Onion
*Zaid (Mar-Jun):* Watermelon, Cucumber, Moong, Vegetables

**By Soil Type:**
• Clay → Rice, Wheat, Cotton
• Sandy → Groundnut, Watermelon, Carrot
• Loamy → Most crops (ideal soil)''';
    }

    if (q.contains('soil') || q.contains('मिट्टी') || q.contains('moisture')) {
      return '''🏔️ **Soil Management:**

• **Clay** — Heavy, holds water, add gypsum
• **Sandy** — Light, drains fast, add organic matter
• **Loamy** — Ideal, balanced drainage

**Improve soil:** Add compost yearly, practice crop rotation.
Free soil testing available at Krishi Vigyan Kendra (KVK).''';
    }

    if (q.contains('scheme') ||
        q.contains('subsidy') ||
        q.contains('government') ||
        q.contains('योजना')) {
      return '''💰 **Government Schemes:**

• **PM Kisan:** ₹6,000/year → pmkisan.gov.in
• **Fasal Bima Yojana:** Crop insurance at 2% premium
• **Kisan Credit Card:** Loans up to ₹3 lakh at 4%
• **Soil Health Card:** Free soil testing & recommendations''';
    }

    return '''🌾 **SAMS AI Assistant**

I can help with:
• 💧 Irrigation & water management
• 🐛 Pest & disease control
• 🌱 Fertilizer recommendations
• 🌤️ Weather-based advice
• 🌾 Crop selection
• 💰 Government schemes

Try asking: "How much water does wheat need?" or "My soil moisture is low, what should I do?"

💡 Add your Gemini API key in Settings for AI-powered responses!''';
  }
}
