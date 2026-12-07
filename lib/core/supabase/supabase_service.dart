import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  SupabaseService._();

  static bool _initialized = false;
  static Object? _initializationError;
  static Future<void>? _initialization;
  static Future<String>? _anonymousSignIn;

  static bool get isInitialized => _initialized;
  static Object? get initializationError => _initializationError;

  static Future<void> initialize() => _initialization ??= _initialize();

  static Future<void> _initialize() async {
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

  static Future<String> requireUserId() async {
    await initialize();
    if (!_initialized) {
      throw StateError('Supabase is unavailable. Check the app configuration.');
    }

    final auth = Supabase.instance.client.auth;
    final session = auth.currentSession;
    if (session != null) return session.user.id;

    return _anonymousSignIn ??= _signInAnonymously().whenComplete(() {
      _anonymousSignIn = null;
    });
  }

  static Future<String> _signInAnonymously() async {
    final result = await Supabase.instance.client.auth.signInAnonymously();
    final session = result.session;
    if (session == null) {
      throw StateError('Supabase did not return a guest session.');
    }
    return session.user.id;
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
