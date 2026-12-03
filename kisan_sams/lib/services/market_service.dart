import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/market_data.dart';

class MarketService {
  // data.gov.in - Free API for Indian Mandi Prices
  // Sample key (max 10 records). Register at data.gov.in for full access.
  static const String _apiKey = '579b464db66ec23bdd000001cdd3946e44ce4aad7209ff7b23ac571b';
  static const String _resourceId = '9ef84268-d588-465a-a308-a864a43d0070';
  static const String _baseUrl = 'https://api.data.gov.in/resource';
  
  /// Fetch live mandi prices filtered by state
  static Future<List<MarketPrice>> fetchPrices({
    String? state,
    String? commodity,
    String? market,
    int limit = 10,
    int offset = 0,
  }) async {
    try {
      final params = <String, String>{
        'api-key': _apiKey,
        'format': 'json',
        'limit': limit.toString(),
        'offset': offset.toString(),
      };
      
      if (state != null && state.isNotEmpty) {
        params['filters[state.keyword]'] = state;
      }
      if (commodity != null && commodity.isNotEmpty) {
        params['filters[commodity]'] = commodity;
      }
      if (market != null && market.isNotEmpty) {
        params['filters[market]'] = market;
      }
      
      final uri = Uri.parse('$_baseUrl/$_resourceId').replace(queryParameters: params);
      
      final response = await http.get(uri).timeout(
        const Duration(seconds: 15),
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final records = data['records'] as List<dynamic>? ?? [];
        
        return records.map((record) => MarketPrice.fromApiJson(record)).toList();
      }
    } catch (e) {
      // Return empty list on error — caller will fall back to demo data
    }
    return [];
  }
}
