import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'screens/dashboard_screen.dart';
import 'providers/sensor_provider.dart';

void main() {
  runApp(const SAMSApp());
}

class SAMSApp extends StatelessWidget {
  const SAMSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SensorProvider(),
      child: MaterialApp(
        title: 'SAMS - Smart Agriculture',
        debugShowCheckedModeBanner: false,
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
          ),
          textTheme: GoogleFonts.poppinsTextTheme(
            ThemeData.dark().textTheme,
          ),
          cardTheme: const CardThemeData(
            color: Color(0xFF1A1F38),
            elevation: 8,
          ),
        ),
        home: const DashboardScreen(),
      ),
    );
  }
}
