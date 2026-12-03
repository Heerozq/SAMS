import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import 'dashboard/dashboard_screen.dart';
import 'crops/crops_screen.dart';
import 'weather/weather_screen.dart';
import 'market/market_screen.dart';
import 'community/community_screen.dart';
import 'chatbot/chatbot_screen.dart';
import 'settings/settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Consumer<AppProvider>(
      builder: (context, appProvider, _) {
        final screens = [
          const DashboardScreen(),
          const CropsScreen(),
          const WeatherScreen(),
          const MarketScreen(),
          const CommunityScreen(),
          const ChatbotScreen(),
          const SettingsScreen(),
        ];
        
        return Scaffold(
          body: IndexedStack(
            index: appProvider.selectedNavIndex,
            children: screens,
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1A1F38),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: BottomNavigationBar(
              currentIndex: appProvider.selectedNavIndex,
              onTap: (index) => appProvider.setNavIndex(index),
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.transparent,
              elevation: 0,
              selectedItemColor: const Color(0xFF00D68F),
              unselectedItemColor: Colors.white54,
              selectedFontSize: 9,
              unselectedFontSize: 8,
              iconSize: 20,
              items: [
                BottomNavigationBarItem(
                  icon: const Icon(Icons.dashboard_rounded),
                  label: l10n.dashboard,
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.grass_rounded),
                  label: l10n.crops,
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.cloud_rounded),
                  label: l10n.weather,
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.store_rounded),
                  label: l10n.market,
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.people_rounded),
                  label: 'Community',
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.smart_toy_rounded),
                  label: l10n.chatbot,
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.settings_rounded),
                  label: l10n.settings,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
