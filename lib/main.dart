import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:feleife_app_project/core/theme/app_theme.dart';
import 'package:feleife_app_project/core/localization/app_localizations.dart';
import 'package:feleife_app_project/core/providers/language_provider.dart';
import 'package:feleife_app_project/core/providers/cart_provider.dart';
import 'package:feleife_app_project/core/providers/favorites_provider.dart';
import 'package:feleife_app_project/screens/splash/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
      ],
      child: const DeilifeApp(),
    ),
  );
}

class DeilifeApp extends StatelessWidget {
  const DeilifeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        return MaterialApp(
          title: 'Deileife',
          debugShowCheckedModeBanner: false,
          // Localization
          locale: languageProvider.locale,
          supportedLocales: const [
            Locale('en'), // English
            Locale('ar'), // Arabic
          ],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          localeResolutionCallback: (locale, supportedLocales) {
            // Check if the current device locale is supported
            if (locale != null) {
              for (var supportedLocale in supportedLocales) {
                if (supportedLocale.languageCode == locale.languageCode) {
                  return supportedLocale;
                }
              }
            }
            // Default to English
            return supportedLocales.first;
          },
          theme: AppTheme.lightTheme,
          home: const SplashScreen(),
        );
      },
    );
  }
}