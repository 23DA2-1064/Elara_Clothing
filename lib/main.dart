import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'core/app_theme.dart';
import 'screens/welcome_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/checkout_screen.dart';
import 'core/deep_link_service.dart';

import 'screens/registration_screen.dart';

import 'core/settings_manager.dart';

import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:local_auth/local_auth.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await SettingsManager.init();

  await DeepLinkService.init();


  runApp(
    EasyLocalization(
      supportedLocales: const [
        Locale('en'),
        Locale('es'),
        Locale('si'),
        Locale('ta'),
        Locale('ar'),
      ],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<SettingsState>(
      stream: SettingsManager.settingsStream,
      initialData: SettingsManager.currentState,
      builder: (context, snapshot) {
        final settings = snapshot.data!;
        return MaterialApp(
          title: 'Elara Clothing',
          navigatorKey: DeepLinkService.navigatorKey,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: settings.themeMode,
          localizationsDelegates: context.localizationDelegates,
          supportedLocales: context.supportedLocales,
          locale: context.locale,
          home: const AuthWrapper(),
          routes: {
            '/login': (context) => const LoginScreen(),
            '/register': (context) => const RegistrationScreen(),
            '/home': (context) => const HomeScreen(),
            '/checkout': (context) => const CheckoutScreen(),
          },
        );
      },
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isAuthenticating = false;
  bool _authenticated = false;

  @override
  void initState() {
    super.initState();
    _checkBiometrics();
  }

  Future<void> _checkBiometrics() async {
    final user = FirebaseAuth.instance.currentUser;
    final settings = SettingsManager.currentState;

    if (user != null && settings.isBiometricsEnabled) {
      setState(() => _isAuthenticating = true);
      final LocalAuthentication auth = LocalAuthentication();
      try {
        final bool didAuthenticate = await auth.authenticate(
          localizedReason: 'Please authenticate to access Elara Clothing',
          options: const AuthenticationOptions(
            stickyAuth: true,
            biometricOnly: true,
          ),
        );
        setState(() {
          _authenticated = didAuthenticate;
          _isAuthenticating = false;
        });
      } catch (e) {
        setState(() => _isAuthenticating = false);
      }
    } else {
      setState(() => _authenticated = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting || _isAuthenticating) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF7B61FF)),
            ),
          );
        }

        if (snapshot.hasData) {
          final settings = SettingsManager.currentState;
          if (settings.isBiometricsEnabled && !_authenticated) {
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.lock_outline, size: 64, color: Color(0xFF7B61FF)),
                    const SizedBox(height: 24),
                    const Text(
                      'App Locked',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _checkBiometrics,
                      child: const Text('Unlock with Biometrics'),
                    ),
                  ],
                ),
              ),
            );
          }
          return const HomeScreen();
        }

        return const WelcomeScreen();
      },
    );
  }
}

