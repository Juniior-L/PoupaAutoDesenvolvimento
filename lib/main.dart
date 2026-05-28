import 'package:atividade_prova/core/themes/theme.dart';
import 'package:atividade_prova/l10n/app_localizations.dart';
import 'package:atividade_prova/ui/pages/new_refuel_page.dart';
import 'package:atividade_prova/ui/pages/new_vehicle_page.dart';
import 'package:atividade_prova/ui/pages/refuel_page.dart';
import 'package:atividade_prova/ui/pages/vehicle_page.dart';
import 'package:atividade_prova/ui/widgets/auth_wrapper.dart';
import 'package:atividade_prova/viewmodels/auth_viewmodel.dart';
import 'package:atividade_prova/viewmodels/refuel_viewmodel.dart';
import 'package:atividade_prova/viewmodels/vehicle_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'ui/pages/login_page.dart';
import 'ui/pages/signup_page.dart';
import 'ui/pages/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  static void setLocale(BuildContext context, Locale newLocale) {
    _MyAppState? state = context.findAncestorStateOfType<_MyAppState>();
    state?.setLocale(newLocale);
  }

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale _locale = const Locale('en'); // idioma padrão

  void setLocale(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => RefuelViewmodel()),
        ChangeNotifierProvider(create: (_) => VehicleViewmodel()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Poupa Auto',
        theme: AppTheme.lightTheme,
        locale: _locale, // ← agora o idioma troca!
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('en'),
          Locale('pt'),
        ],
        home: const AuthWrapper(),
        routes: {
          '/login': (_) => const LoginPage(),
          '/signup': (_) => const SignupPage(),
          '/home': (_) => const HomePage(),
          '/newVehicle': (_) => const NewVehiclePage(),
          '/newRefuel': (_) => const NewRefuelPage(),
          '/authWrapper': (_) => const AuthWrapper(),
          '/vehicleList': (_) => const VehicleListPage(),
          '/refuelList': (_) => const RefuelListPage(),
        },
      ),
    );
  }
}
