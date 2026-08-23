import 'package:flutter/material.dart';
import 'utils/theme.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KoloPayApp());
}

class KoloPayApp extends StatelessWidget {
  const KoloPayApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KoloPay',
      theme: KoloTheme.theme,
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
