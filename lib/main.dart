import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

// Import app files
import 'controllers/chat_controller.dart';
import 'controllers/theme_controller.dart';
import 'screens/chat_screen.dart';
import 'services/storage_service.dart';
import 'utils/app_themes.dart';

/// Main entry point of the SwiftChat AI application
void main() async {
  // Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred device orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Initialize local storage
  try {
    await StorageService.init();
  } catch (e) {
    debugPrint('Storage initialization failed: $e');
  }

  // Run the application
  runApp(const SwiftChatApp());
}

/// Main application widget with Material 3 design and GetX integration
class SwiftChatApp extends StatelessWidget {
  const SwiftChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      // App configuration
      title: 'SwiftChat AI',
      debugShowCheckedModeBanner: false,

      // Theme configuration
      theme: AppThemes.lightTheme,
      darkTheme: AppThemes.darkTheme,
      themeMode: ThemeMode.system,

      // Locale configuration
      locale: const Locale('en', 'US'),
      fallbackLocale: const Locale('en', 'US'),

      // Initial bindings
      initialBinding: AppBinding(),

      // Home screen
      home: const ChatScreen(),

      // GetX configuration
      defaultTransition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),

      // Disable logging for production
      enableLog: false,
    );
  }
}

/// Application binding for dependency injection
class AppBinding extends Bindings {
  @override
  void dependencies() {
    // Initialize controllers
    Get.put<ThemeController>(ThemeController(), permanent: true);
    Get.put<ChatController>(ChatController(), permanent: true);
  }
}

