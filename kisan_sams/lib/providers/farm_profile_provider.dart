import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/farm_profile.dart';

class FarmProfileProvider extends ChangeNotifier {
  final Box _profileBox = Hive.box('farm_profile');
  
  FarmProfile _profile = FarmProfile();
  
  FarmProfile get profile => _profile;
  bool get hasCompletedProfile => _profileBox.get('isCompleted', defaultValue: false);
  
  FarmProfileProvider() {
    _loadProfile();
  }
  
  void _loadProfile() {
    final Map<dynamic, dynamic>? data = _profileBox.get('data');
    if (data != null) {
      _profile = FarmProfile.fromJson(data);
    }
  }
  
  void updateProfile(FarmProfile newProfile) {
    _profile = newProfile;
    _profileBox.put('data', _profile.toJson());
    
    // Check if essential fields are complete to mark setup done
    if (_profile.isComplete) {
      _profileBox.put('isCompleted', true);
    }
    
    notifyListeners();
  }
}
