import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/app_theme.dart';
import 'features/main_screen.dart';
import 'services/database_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await dotenv.load(fileName: '.env');
  } catch (error) {
    debugPrint('Gagal memuat .env: $error');
  }

  final supabaseUrl = (dotenv.env['SUPABASE_URL'] ?? '').trim();
  final supabaseKey = (dotenv.env['SUPABASE_PUBLISHABLE_KEY'] ?? '').trim();
  final isConfigured = supabaseUrl.isNotEmpty &&
      !supabaseUrl.contains('YOUR-PROJECT-REF') &&
      supabaseKey.isNotEmpty;

  if (!isConfigured) {
    debugPrint('Supabase belum dikonfigurasi. Isi SUPABASE_URL di .env.');
  } else {
    try {
      await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);
      SupabaseService.markReady();
    } catch (error, stackTrace) {
      debugPrint('Supabase init gagal: $error\n$stackTrace');
    }
  }

  runApp(const MinumCekApp());
}

class MinumCekApp extends StatelessWidget {
  const MinumCekApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MinumCek',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const MainScreen(),
    );
  }
}
