import 'package:flutter_dotenv/flutter_dotenv.dart';

class Config {
  static String get var1 => dotenv.get('VAR1');
}
