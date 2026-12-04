import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  SupabaseService._();

  static bool _initialized = false;
  static Object? _initializationError;

  static bool get isInitialized => _initialized;
  static Object? get initializationError => _initializationError;

  static Future<void> initialize() async {
    if (_initialized) return;

    const url = String.fromEnvironment('SUPABASE_URL');
    const publishableKey = String.fromEnvironment(
      'SUPABASE_PUBLISHABLE_KEY',
    );

    if (url.isEmpty || publishableKey.isEmpty) return;

    try {
      await Supabase.initialize(
        url: url,
        publishableKey: publishableKey,
      );
      _initialized = true;
    } catch (error) {
      _initializationError = error;
    }
  }

  static Future<List<Map<String, dynamic>>> testConnection() async {
    if (!_initialized) {
      throw StateError(
        'Supabase is not initialized. Start the app with '
        'SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY dart-defines.',
      );
    }

    final rows = await Supabase.instance.client
        .from('exercises')
        .select('id')
        .limit(1);

    return List<Map<String, dynamic>>.from(rows);
  }
}
