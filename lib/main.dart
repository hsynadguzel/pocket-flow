import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/database/database_service.dart';
import 'core/theme/app_theme.dart';
import 'features/layout/presentation/pages/main_layout.dart';
import 'features/layout/presentation/pages/onboarding_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('tr_TR', null);
  
  // Initialize Database Service & load data
  final dbService = DatabaseService();
  await dbService.loadData();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final dbService = DatabaseService();

    return ListenableBuilder(
      listenable: dbService,
      builder: (context, child) {
        return MaterialApp(
          title: 'Pocket Flow',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: dbService.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: dbService.username == null ? const OnboardingPage() : const MainLayout(),
        );
      },
    );
  }
}
