import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/checkin_screen.dart';

void main() {
  runApp(const GateFlowApp());
}

class GateFlowApp extends StatelessWidget {
  const GateFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GateFlow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF0F172A),
        fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
      ),
      home: const CheckinScreen(),
    );
  }
}