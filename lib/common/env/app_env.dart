import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Supabase 등 민감하지 않은 **키 이름**만 코드에 두고, 값은
/// `--dart-define` 또는 번들 `assets/env/app.env` / dotenv에서 읽습니다.
abstract final class AppEnv {
  static String get supabaseUrl => _pick(
        const String.fromEnvironment('SUPABASE_URL'),
        () => dotenv.maybeGet('SUPABASE_URL'),
      );

  static String get supabaseAnonKey => _pick(
        const String.fromEnvironment('SUPABASE_ANON_KEY'),
        () => dotenv.maybeGet('SUPABASE_ANON_KEY'),
      );

  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  static String _pick(
    String fromDefine,
    String? Function() fromDotenv,
  ) {
    if (fromDefine.isNotEmpty) return fromDefine;
    final v = fromDotenv();
    if (v != null && v.isNotEmpty) return v;
    return '';
  }
}
