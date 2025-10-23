import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_router.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load env vars
  try {
    await dotenv.load(fileName: 'assets/env/.env');
  } catch (_) {
    // If .env is missing, continue; app will assert later if keys are empty
  }

  final supabaseUrl = dotenv.env['SUPABASE_URL'] ?? '';
  final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';

  assert(
    supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty,
    'Please set SUPABASE_URL and SUPABASE_ANON_KEY in assets/env/.env',
  );

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );

  runApp(const MapsLoginApp());
}

class MapsLoginApp extends StatefulWidget {
  const MapsLoginApp({super.key});

  @override
  State<MapsLoginApp> createState() => _MapsLoginAppState();
}

class _MapsLoginAppState extends State<MapsLoginApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = createRouter();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'maps_login',
      theme: AppTheme.light,
      routerConfig: _router,
    );
  }
}

