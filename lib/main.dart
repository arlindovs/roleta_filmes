import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/theme/app_theme.dart';
import 'data/services/tmdb_service.dart';
import 'data/services/hive_service.dart';
import 'presentation/providers/filter_provider.dart';
import 'presentation/providers/roulette_provider.dart';
import 'presentation/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Initialize localization
  await EasyLocalization.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppTheme.darkBackground,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('pt', 'BR'),
        Locale('en', 'US'),
        Locale('es', 'ES'),
      ],
      path: 'assets/translations',
      fallbackLocale: const Locale('pt', 'BR'),
      child: const RoletaFilmesApp(),
    ),
  );
}

class RoletaFilmesApp extends StatefulWidget {
  const RoletaFilmesApp({super.key});

  @override
  State<RoletaFilmesApp> createState() => _RoletaFilmesAppState();
}

class _RoletaFilmesAppState extends State<RoletaFilmesApp> {
  late TmdbService _tmdbService;
  late HiveService _hiveService;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initServices();
  }

  Future<void> _initServices() async {
    _tmdbService = TmdbService();
    _hiveService = HiveService();
    await _hiveService.init();

    // Set language from saved settings
    final savedLanguage = _hiveService.getLanguage();
    _tmdbService.setLanguage(savedLanguage);

    setState(() {
      _isInitialized = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const Scaffold(
          body: Center(
            child: CircularProgressIndicator(
              color: AppTheme.primaryColor,
            ),
          ),
        ),
      );
    }

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => FilterProvider(
            tmdbService: _tmdbService,
            hiveService: _hiveService,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => RouletteProvider(
            tmdbService: _tmdbService,
            hiveService: _hiveService,
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Roleta Filmes',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        localizationsDelegates: context.localizationDelegates,
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        home: const HomeScreen(),
      ),
    );
  }
}
