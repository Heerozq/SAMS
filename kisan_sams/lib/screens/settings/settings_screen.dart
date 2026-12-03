import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/app_provider.dart';
import '../../providers/sensor_provider.dart';
import '../../services/ai_service.dart';
import '../onboarding/farm_profile_wizard.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Language Selection
          _buildSectionTitle(l10n.selectLanguage),
          const SizedBox(height: 8),
          Consumer<AppProvider>(
            builder: (context, appProvider, _) {
              return Column(
                children: [
                  _buildLanguageOption(
                    context,
                    'English',
                    const Locale('en'),
                    appProvider,
                  ),
                  _buildLanguageOption(
                    context,
                    'हिन्दी (Hindi)',
                    const Locale('hi'),
                    appProvider,
                  ),
                  _buildLanguageOption(
                    context,
                    'ગુજરાતી (Gujarati)',
                    const Locale('gu'),
                    appProvider,
                  ),
                  _buildLanguageOption(
                    context,
                    'मराठी (Marathi)',
                    const Locale('mr'),
                    appProvider,
                  ),
                ],
              );
            },
          ),
          
          // Farm Profile Configuration
          _buildSectionTitle('Farm Profile'),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1A1F38),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              leading: const Icon(Icons.landscape, color: Color(0xFF00D68F)),
              title: const Text('Farm Profile Setup', style: TextStyle(fontWeight: FontWeight.w500)),
              subtitle: Text('Reconfigure your location, soil type, and resources', 
                style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white38),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const FarmProfileWizard()),
                );
              },
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Sensor Connection
          _buildSectionTitle('Sensor Connection'),
          const SizedBox(height: 8),
          Consumer<SensorProvider>(
            builder: (context, sensorProvider, _) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1F38),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          sensorProvider.isConnected 
                              ? Icons.wifi 
                              : Icons.wifi_off,
                          color: sensorProvider.isConnected
                              ? const Color(0xFF00D68F)
                              : Colors.red,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          sensorProvider.isConnected
                              ? 'Connected'
                              : 'Disconnected',
                          style: TextStyle(
                            color: sensorProvider.isConnected
                                ? const Color(0xFF00D68F)
                                : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'NodeMCU IP: ${sensorProvider.nodeMcuIp}:${sensorProvider.port}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 12,
                      ),
                    ),
                    if (!sensorProvider.isConnected && 
                        sensorProvider.lastError.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'Error: ${sensorProvider.lastError}',
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _showConnectionDialog(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00D68F),
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Change Connection'),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          
          const SizedBox(height: 24),
          
          // AI Chatbot API Key
          _buildSectionTitle('AI Chatbot (Gemini)'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1F38),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      AIService.hasApiKey ? Icons.key : Icons.key_off,
                      color: AIService.hasApiKey
                          ? const Color(0xFF00D68F)
                          : Colors.orange,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      AIService.hasApiKey ? 'API Key Set' : 'No API Key',
                      style: TextStyle(
                        color: AIService.hasApiKey
                            ? const Color(0xFF00D68F)
                            : Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                if (AIService.hasApiKey) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Key: ${AIService.currentApiKey.substring(0, 10)}...',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 12,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _showApiKeyDialog(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00D68F),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Change API Key'),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // About
          _buildSectionTitle('About'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1F38),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kisan SAMS',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Smart Agriculture Monitoring System',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Version 1.0.0',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: Colors.white70,
      ),
    );
  }
  
  Widget _buildLanguageOption(
    BuildContext context,
    String label,
    Locale locale,
    AppProvider appProvider,
  ) {
    final isSelected = appProvider.locale.languageCode == locale.languageCode;
    
    return GestureDetector(
      onTap: () => appProvider.setLocale(locale),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF00D68F).withOpacity(0.15)
              : const Color(0xFF1A1F38),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF00D68F)
                : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? const Color(0xFF00D68F) : Colors.white,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            const Spacer(),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Color(0xFF00D68F),
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
  
  void _showConnectionDialog(BuildContext context) {
    final sensorProvider = context.read<SensorProvider>();
    final ipController = TextEditingController(text: sensorProvider.nodeMcuIp);
    final portController = TextEditingController(
      text: sensorProvider.port.toString(),
    );
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            backgroundColor: const Color(0xFF1A1F38),
            title: const Row(
              children: [
                Icon(Icons.wifi, color: Color(0xFF00D68F)),
                SizedBox(width: 8),
                Text('NodeMCU Connection'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: ipController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'IP Address',
                    labelStyle: const TextStyle(color: Colors.white70),
                    hintText: 'e.g., 192.168.1.100',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                    prefixIcon: const Icon(Icons.router, color: Colors.white54),
                    filled: true,
                    fillColor: const Color(0xFF0A0E21),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: portController,
                  style: const TextStyle(color: Colors.white),
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Port',
                    labelStyle: const TextStyle(color: Colors.white70),
                    hintText: 'Default: 80',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                    prefixIcon: const Icon(Icons.numbers, color: Colors.white54),
                    filled: true,
                    fillColor: const Color(0xFF0A0E21),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A0E21),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFF00B4D8).withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, 
                        color: Color(0xFF00B4D8), 
                        size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Find IP in Arduino Serial Monitor after uploading firmware',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  final ip = ipController.text.trim();
                  final port = int.tryParse(portController.text.trim()) ?? 80;
                  sensorProvider.updateConnection(ip, port);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Connecting to $ip:$port...'),
                      backgroundColor: const Color(0xFF00D68F),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00D68F),
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.save, size: 18),
                label: const Text('Save & Connect'),
              ),
            ],
          );
        },
      ),
    );
  }
  
  void _showApiKeyDialog(BuildContext context) {
    final keyController = TextEditingController(text: AIService.currentApiKey);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F38),
        title: const Row(
          children: [
            Icon(Icons.smart_toy_rounded, color: Color(0xFF00D68F)),
            SizedBox(width: 8),
            Text('Gemini API Key'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: keyController,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                labelText: 'API Key',
                labelStyle: const TextStyle(color: Colors.white70),
                hintText: 'AIzaSy...',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                prefixIcon: const Icon(Icons.key, color: Colors.white54),
                filled: true,
                fillColor: const Color(0xFF0A0E21),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF0A0E21),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFF00B4D8).withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Color(0xFF00B4D8), size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Get a free key from aistudio.google.com',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              final key = keyController.text.trim();
              if (key.isNotEmpty) {
                AIService.setApiKey(key);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('API Key saved! Chatbot is now live.'),
                    backgroundColor: Color(0xFF00D68F),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00D68F),
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.save, size: 18),
            label: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
