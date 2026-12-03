import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'l10n/app_localizations.dart';

import 'providers/app_provider.dart';
import 'providers/sensor_provider.dart';
import 'providers/weather_provider.dart';
import 'providers/crop_provider.dart';
import 'providers/farm_profile_provider.dart';
import 'providers/recommendation_provider.dart';
import 'providers/market_provider.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding/farm_profile_wizard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('settings');
  await Hive.openBox('crops');
  await Hive.openBox('history');
  await Hive.openBox('farm_profile'); // New box for profile data
  
  runApp(const KisanSAMSApp());
}

class KisanSAMSApp extends StatelessWidget {
  const KisanSAMSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()),
        ChangeNotifierProvider(create: (_) => SensorProvider()),
        ChangeNotifierProvider(create: (_) => WeatherProvider()),
        ChangeNotifierProvider(create: (_) => CropProvider()),
        ChangeNotifierProvider(create: (_) => FarmProfileProvider()),
        ChangeNotifierProvider(create: (_) => RecommendationProvider()),
        ChangeNotifierProvider(create: (_) => MarketProvider()),
      ],
      child: Consumer<AppProvider>(
        builder: (context, appProvider, _) {
          return MaterialApp(
            title: 'Kisan SAMS',
            debugShowCheckedModeBanner: false,
            
            // Localization
            locale: appProvider.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en'),
              Locale('hi'),
              Locale('gu'),
              Locale('mr'),
            ],
            
            // Theme
            theme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.dark,
              scaffoldBackgroundColor: const Color(0xFF0A0E21),
              primaryColor: const Color(0xFF00D68F),
              colorScheme: const ColorScheme.dark(
                primary: Color(0xFF00D68F),
                secondary: Color(0xFF00B4D8),
                surface: Color(0xFF1A1F38),
                background: Color(0xFF0A0E21),
                tertiary: Color(0xFFFF9F1C),
                error: Color(0xFFFF6B6B),
              ),
              textTheme: GoogleFonts.poppinsTextTheme(
                ThemeData.dark().textTheme,
              ),
              cardTheme: const CardThemeData(
                color: Color(0xFF1A1F38),
                elevation: 4,
              ),
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFF0A0E21),
                elevation: 0,
              ),
              bottomNavigationBarTheme: const BottomNavigationBarThemeData(
                backgroundColor: Color(0xFF1A1F38),
                selectedItemColor: Color(0xFF00D68F),
                unselectedItemColor: Colors.white54,
              ),
            ),
            home: Consumer<FarmProfileProvider>(
              builder: (context, profileProvider, _) {
                return profileProvider.hasCompletedProfile 
                    ? const HomeScreen() 
                    : const FarmProfileWizard();
              },
            ),
          );
        },
      ),
    );
  }
}
