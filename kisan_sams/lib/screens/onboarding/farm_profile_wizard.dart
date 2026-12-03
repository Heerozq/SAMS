import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../../models/crop.dart';
import '../../models/farm_profile.dart';
import '../../providers/app_provider.dart';
import '../../providers/farm_profile_provider.dart';
import '../../l10n/app_localizations.dart';
import '../home_screen.dart';

class FarmProfileWizard extends StatefulWidget {
  const FarmProfileWizard({super.key});

  @override
  State<FarmProfileWizard> createState() => _FarmProfileWizardState();
}

class _FarmProfileWizardState extends State<FarmProfileWizard> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  
  // Form controllers and state
  final _stateController = TextEditingController();
  final _districtController = TextEditingController();
  final _areaController = TextEditingController();
  final _budgetController = TextEditingController();
  
  bool _isDetectingLocation = false;
  
  SoilType? _selectedSoilType;
  IrrigationSource? _selectedIrrigation;
  WaterAvailability? _selectedWater;
  RiskAppetite? _selectedRisk;

  @override
  void initState() {
    super.initState();
    // Pre-fill if editing existing profile
    final currentProfile = context.read<FarmProfileProvider>().profile;
    _stateController.text = currentProfile.state ?? '';
    _districtController.text = currentProfile.district ?? '';
    _areaController.text = currentProfile.landAreaAcres?.toString() ?? '';
    _budgetController.text = currentProfile.budgetPerAcre?.toString() ?? '';
    _selectedSoilType = currentProfile.soilType;
    _selectedIrrigation = currentProfile.irrigationSource;
    _selectedWater = currentProfile.waterAvailability;
    _selectedRisk = currentProfile.riskAppetite;
  }

  @override
  void dispose() {
    _pageController.dispose();
    _stateController.dispose();
    _districtController.dispose();
    _areaController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 4) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _saveProfileAndFinish();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _detectLocation() async {
    setState(() => _isDetectingLocation = true);
    
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw Exception('Location services are disabled.');

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) throw Exception('Location permissions denied.');
      }
      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions permanently denied.');
      }

      final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.medium);
      final placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
      
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        setState(() {
          // Attempt to extract State
          if (place.administrativeArea != null && place.administrativeArea!.isNotEmpty) {
            _stateController.text = place.administrativeArea!;
          }
          // Attempt to extract District/City
          if (place.subAdministrativeArea != null && place.subAdministrativeArea!.isNotEmpty) {
            _districtController.text = place.subAdministrativeArea!;
          } else if (place.locality != null && place.locality!.isNotEmpty) {
            _districtController.text = place.locality!;
          }
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not detect location: ${e.toString().replaceAll('Exception: ', '')}', style: const TextStyle(color: Colors.white)), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isDetectingLocation = false);
    }
  }

  void _saveProfileAndFinish() {
    final newProfile = FarmProfile(
      state: _stateController.text.isNotEmpty ? _stateController.text : null,
      district: _districtController.text.isNotEmpty ? _districtController.text : null,
      soilType: _selectedSoilType,
      landAreaAcres: double.tryParse(_areaController.text),
      irrigationSource: _selectedIrrigation,
      waterAvailability: _selectedWater,
      budgetPerAcre: double.tryParse(_budgetController.text),
      riskAppetite: _selectedRisk,
    );
    
    context.read<FarmProfileProvider>().updateProfile(newProfile);
    
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  String _soilTypeName(SoilType type) {
    final l = AppLocalizations.of(context)!;
    switch (type) {
      case SoilType.clay: return l.clay;
      case SoilType.sandy: return l.sandy;
      case SoilType.loamy: return l.loamy;
      case SoilType.silt: return l.silt;
      case SoilType.peat: return l.peat;
      case SoilType.chalky: return l.chalky;
    }
  }

  String _irrigationName(IrrigationSource source) {
    final l = AppLocalizations.of(context)!;
    switch (source) {
      case IrrigationSource.well: return l.well;
      case IrrigationSource.borewell: return l.borewell;
      case IrrigationSource.canal: return l.canal;
      case IrrigationSource.rainFed: return l.rainFed;
      case IrrigationSource.drip: return l.dripIrrigation;
    }
  }

  String _waterName(WaterAvailability avail) {
    final l = AppLocalizations.of(context)!;
    switch (avail) {
      case WaterAvailability.scarce: return l.scarce;
      case WaterAvailability.limited: return l.limited;
      case WaterAvailability.adequate: return l.adequate;
      case WaterAvailability.abundant: return l.abundant;
    }
  }

  String _riskName(RiskAppetite risk) {
    final l = AppLocalizations.of(context)!;
    switch (risk) {
      case RiskAppetite.conservative: return l.conservative;
      case RiskAppetite.moderate: return l.moderate;
      case RiskAppetite.aggressive: return l.aggressive;
    }
  }

  Widget _buildStepIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 24,
          height: 8,
          decoration: BoxDecoration(
            color: _currentPage == index 
                ? const Color(0xFF00D68F) 
                : Colors.white24,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.farmProfileSetup),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: _buildStepIndicator(),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                children: [
                  _buildLanguageStep(),
                  _buildLocationStep(),
                  _buildLandStep(),
                  _buildWaterStep(),
                  _buildFinanceStep(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentPage > 0) ...[
                    OutlinedButton(
                      onPressed: _previousPage,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      child: Text(AppLocalizations.of(context)!.back),
                    ),
                  ] else ...[
                    const SizedBox.shrink(),
                  ],
                  ElevatedButton(
                    onPressed: _nextPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00D68F),
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    ),
                    child: Text(_currentPage == 4 ? AppLocalizations.of(context)!.finishSetup : AppLocalizations.of(context)!.next),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageStep() {
    final appProvider = context.watch<AppProvider>();
    final languages = [
      {'code': 'en', 'name': 'English', 'native': 'English', 'icon': '🇬🇧'},
      {'code': 'hi', 'name': 'Hindi', 'native': 'हिन्दी', 'icon': '🇮🇳'},
      {'code': 'gu', 'name': 'Gujarati', 'native': 'ગુજરાતી', 'icon': '🏛️'},
      {'code': 'mr', 'name': 'Marathi', 'native': 'मराठी', 'icon': '🏔️'},
    ];

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.translate, size: 48, color: Color(0xFF00D68F)),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.chooseLanguage,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.chooseLanguageDesc,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 32),
          ...languages.map((lang) {
            final isSelected = appProvider.locale.languageCode == lang['code'];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GestureDetector(
                onTap: () {
                  appProvider.setLocale(Locale(lang['code']!));
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF00D68F).withOpacity(0.15) : const Color(0xFF1A1F38),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF00D68F) : Colors.white24,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(lang['icon']!, style: const TextStyle(fontSize: 28)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              lang['native']!,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? const Color(0xFF00D68F) : Colors.white,
                              ),
                            ),
                            Text(
                              lang['name']!,
                              style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      if (isSelected)
                        const Icon(Icons.check_circle, color: Color(0xFF00D68F), size: 28),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildLocationStep() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.location_on, size: 48, color: Color(0xFF00D68F)),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.whereIsFarm,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.whereIsFarmDesc,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isDetectingLocation ? null : _detectLocation,
              icon: _isDetectingLocation 
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.blue))
                  : const Icon(Icons.my_location, size: 18),
              label: Text(_isDetectingLocation ? AppLocalizations.of(context)!.detecting : AppLocalizations.of(context)!.detectAutomatically),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E2B4D),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Expanded(child: Divider(color: Colors.white24)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text('OR', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
              ),
              const Expanded(child: Divider(color: Colors.white24)),
            ],
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _stateController,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.stateLabel,
              hintText: AppLocalizations.of(context)!.stateHint,
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.map),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _districtController,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.districtLabel,
              hintText: AppLocalizations.of(context)!.districtHint,
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.location_city),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLandStep() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.landscape, size: 48, color: Color(0xFF00D68F)),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.tellAboutLand,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.tellAboutLandDesc,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 32),
          TextField(
            controller: _areaController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.landAreaLabel,
              hintText: 'e.g., 5.5',
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.square_foot),
            ),
          ),
          const SizedBox(height: 24),
          Text(AppLocalizations.of(context)!.primarySoilType, style: const TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white24),
              borderRadius: BorderRadius.circular(4),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<SoilType>(
                isExpanded: true,
                value: _selectedSoilType,
                hint: Text(AppLocalizations.of(context)!.selectSoilType),
                items: SoilType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(_soilTypeName(type)),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _selectedSoilType = val),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaterStep() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.water_drop, size: 48, color: Color(0xFF00B4D8)),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.waterResources,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.waterResourcesDesc,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 32),
          Text(AppLocalizations.of(context)!.primaryIrrigation, style: const TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white24),
              borderRadius: BorderRadius.circular(4),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<IrrigationSource>(
                isExpanded: true,
                value: _selectedIrrigation,
                hint: Text(AppLocalizations.of(context)!.selectSource),
                items: IrrigationSource.values.map((source) {
                  return DropdownMenuItem(
                    value: source,
                    child: Text(_irrigationName(source)),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _selectedIrrigation = val),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(AppLocalizations.of(context)!.overallWater, style: const TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white24),
              borderRadius: BorderRadius.circular(4),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<WaterAvailability>(
                isExpanded: true,
                value: _selectedWater,
                hint: Text(AppLocalizations.of(context)!.selectAvailability),
                items: WaterAvailability.values.map((avail) {
                  return DropdownMenuItem(
                    value: avail,
                    child: Text(_waterName(avail)),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _selectedWater = val),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinanceStep() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.currency_rupee, size: 48, color: Color(0xFFFF9F1C)),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.investmentRisk,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.investmentRiskDesc,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 32),
          TextField(
            controller: _budgetController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.budgetLabel,
              hintText: 'e.g., 20000',
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.account_balance_wallet),
            ),
          ),
          const SizedBox(height: 24),
          Text(AppLocalizations.of(context)!.riskAppetite, style: const TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white24),
              borderRadius: BorderRadius.circular(4),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<RiskAppetite>(
                isExpanded: true,
                value: _selectedRisk,
                hint: Text(AppLocalizations.of(context)!.selectRiskLevel),
                items: RiskAppetite.values.map((risk) {
                  return DropdownMenuItem(
                    value: risk,
                    child: Text(_riskName(risk)),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _selectedRisk = val),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
