import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/price_alert.dart';
import '../models/market_data.dart';
import '../models/system_alert.dart';
import '../services/notification_service.dart';
import '../widgets/alert_banner.dart';

class MarketProvider extends ChangeNotifier {
  final Box _settingsBox = Hive.box('settings');
  List<PriceAlert> _alerts = [];
  
  List<PriceAlert> get alerts => _alerts;
  
  MarketProvider() {
    _loadAlerts();
  }
  
  void _loadAlerts() {
    final alertsJson = _settingsBox.get('price_alerts', defaultValue: <dynamic>[]);
    _alerts = (alertsJson as List).map((json) => PriceAlert.fromJson(json as Map)).toList();
    notifyListeners();
  }
  
  void _saveAlerts() {
    final alertsJson = _alerts.map((a) => a.toJson()).toList();
    _settingsBox.put('price_alerts', alertsJson);
    notifyListeners();
  }
  
  void addAlert(PriceAlert alert) {
    _alerts.insert(0, alert);
    _saveAlerts();
  }
  
  void deleteAlert(String id) {
    _alerts.removeWhere((a) => a.id == id);
    _saveAlerts();
  }
  
  void toggleAlert(String id, bool isActive) {
    final index = _alerts.indexWhere((a) => a.id == id);
    if (index != -1) {
      _alerts[index].isActive = isActive;
      _saveAlerts();
    }
  }

  /// Check current fetched prices against user's active price alerts.
  void checkPriceAlerts(List<MarketPrice> currentPrices) {
    for (final alert in _alerts.where((a) => a.isActive)) {
      final matches = currentPrices.where(
        (p) => p.cropName.toLowerCase() == alert.cropName.toLowerCase() &&
               p.mandi.toLowerCase() == alert.market.toLowerCase(),
      );

      if (matches.isEmpty) continue;
      final match = matches.first;

      bool triggered = false;
      if (alert.isAbove && match.price >= alert.targetPrice) {
        triggered = true;
      } else if (!alert.isAbove && match.price <= alert.targetPrice) {
        triggered = true;
      }

      if (triggered) {
        toggleAlert(alert.id, false);
        
        final direction = alert.isAbove ? 'risen above' : 'dropped below';
        final sysAlert = SystemAlert(
          id: 'price_alert_${alert.id}',
          title: '🎯 Price Alert: ${match.cropName}',
          message: '${match.cropName} in ${match.mandi} has $direction ₹${alert.targetPrice}. Current: ₹${match.price}/quintal.',
          type: AlertType.warning,
          timestamp: DateTime.now(),
        );
        NotificationService().showIoTAlert(sysAlert);
      }
    }
  }
}
