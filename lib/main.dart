import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';
import 'controllers/theme_controller.dart';
import 'pages/onboarding_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: SupabaseConfig.supabaseUrl,
    anonKey: SupabaseConfig.supabaseAnonKey,
  );

  final themeController = ThemeController();
  await themeController.loadTheme();

  runApp(
    ChangeNotifierProvider(
      create: (_) => themeController,
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeController>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Shopping Cell",
      themeMode: theme.isDarkMode ? ThemeMode.dark : ThemeMode.light,

      theme: ThemeData(
        brightness: Brightness.light,
        useMaterial3: true,
        fontFamily: "NotoSans",
        fontFamilyFallback: const ["NotoEmoji", "NotoSymbols"],
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF5B4B8A)),
      ),

      darkTheme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        fontFamily: "NotoSans",
        fontFamilyFallback: const ["NotoEmoji", "NotoSymbols"],
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5B4B8A),
          brightness: Brightness.dark,
        ),
      ),

      home: const OnboardingPage(),
    );
  }
}
