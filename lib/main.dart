import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/services/service_locator.dart';
import 'core/theme/app_theme.dart';
import 'features/calculator/presentation/providers/calc_provider.dart';
import 'features/splash/presentation/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Enable edge-to-edge system chrome for modern immersive UI
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  // Support Portrait & Landscape orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Initialize GetIt singletons (Hive storage, TTS, Export services)
  await setupServiceLocator();

  runApp(const VoxCalcApp());
}

/// Root application widget bootstrapping state management and dynamic themes.
class VoxCalcApp extends StatelessWidget {
  const VoxCalcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CalcProvider>(
      create: (_) => CalcProvider(),
      child: Consumer<CalcProvider>(
        builder: (context, provider, _) {
          final activeThemeName = provider.activeTheme;

          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: AppTheme.getSystemOverlayStyle(activeThemeName),
            child: MaterialApp(
              title: 'VoxCalc',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.getThemeData(activeThemeName),
              darkTheme: AppTheme.getThemeData(activeThemeName),
              themeMode: activeThemeName == "light_aurora"
                  ? ThemeMode.light
                  : ThemeMode.dark,
              home: const SplashScreen(),
            ),
          );
        },
      ),
    );
  }
}
