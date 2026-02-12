import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

class Config {
  static String get baseUrl {
    if (kIsWeb) {
      // Navegador web
      return 'http://localhost:3000';
    } else if (Platform.isAndroid) {
      // Android Emulator
      return 'http://10.0.2.2:3000';
    } else if (Platform.isIOS) {
      // iOS Simulator
      return 'http://localhost:3000';
    } else {
      // Desktop o dispositivo físico (cambiar a tu IP)
      return 'http://localhost:3000';
    }
  }
}
