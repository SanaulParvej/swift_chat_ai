import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

// Import app files
import 'controllers/chat_controller.dart';
import 'controllers/theme_controller.dart';
import 'screens/chat_screen.dart';
import 'services/storage_service.dart';
import 'utils/app_themes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  await dotenv.load(fileName: ".env");

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  try {
    await StorageService.init();
  } catch (e) {
    debugPrint('Storage initialization failed: $e');
  }

  runApp(const SwiftChatApp());
}

class SwiftChatApp extends StatelessWidget {
  const SwiftChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'SwiftChat AI',
      debugShowCheckedModeBanner: false,

      theme: AppThemes.lightTheme,
      darkTheme: AppThemes.darkTheme,
      themeMode: ThemeMode.system,

      locale: const Locale('en', 'US'),
      fallbackLocale: const Locale('en', 'US'),

      initialBinding: AppBinding(),

      home: const ChatScreen(),

      defaultTransition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),

      enableLog: false,
    );
  }
}

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<ThemeController>(ThemeController(), permanent: true);
    Get.put<ChatController>(ChatController(), permanent: true);
  }
}

