import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstants {
  ApiConstants._();

  // CHANGE: GNews ka Base URL
  static const String baseUrl = "https://gnews.io/api/v4";

  // API Key .env file se load hogi (GNews key wahan save krain)
  static String apiKey = dotenv.get('API_KEY', fallback: "");

  // CHANGE: GNews Endpoints
  static const String topHeadlines = "/top-headlines";
  static const String everything = "/search"; // GNews mein '/search' use hota hai

  // Default Params
  static const String defaultCountry = "us";
  static const String defaultCategory = "general";
  static const String defaultLanguage = "en"; // GNews ke liye language filter behtar hai
}