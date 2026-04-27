import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  static String get baseUrl =>
      dotenv.env['BASE_URL'] ?? 'https://newsapi.org/v2';

  static String get apiKey => dotenv.env['API_KEY'] ?? '';

  static int get pageSize => int.tryParse(dotenv.env['PAGE_SIZE'] ?? '') ?? 20;
}
