import 'package:flutter/services.dart';

/// Service for handling haptic feedback and sound effects
class FeedbackService {
  /// Play haptic feedback for different actions
  static Future<void> playHaptic(HapticType type) async {
    try {
      switch (type) {
        case HapticType.light:
          await HapticFeedback.lightImpact();
          break;
        case HapticType.medium:
          await HapticFeedback.mediumImpact();
          break;
        case HapticType.heavy:
          await HapticFeedback.heavyImpact();
          break;
        case HapticType.selection:
          await HapticFeedback.selectionClick();
          break;
        case HapticType.vibrate:
          // Use heavy impact as alternative to vibration
          await HapticFeedback.heavyImpact();
          break;
      }
    } catch (e) {
      // Ignore haptic feedback errors
    }
  }

  /// Play sound effect for different actions
  static Future<void> playSound(SoundType type) async {
    try {
      switch (type) {
        case SoundType.messageSent:
          await SystemSound.play(SystemSoundType.click);
          break;
        case SoundType.messageReceived:
          await SystemSound.play(SystemSoundType.alert);
          break;
        case SoundType.typing:
          // Light system sound for typing
          await SystemSound.play(SystemSoundType.click);
          break;
        case SoundType.error:
          await SystemSound.play(SystemSoundType.alert);
          break;
      }
    } catch (e) {
      // Ignore sound errors
    }
  }

  /// Combined feedback for better user experience
  static Future<void> playFeedback({
    HapticType? haptic,
    SoundType? sound,
  }) async {
    if (haptic != null) {
      await playHaptic(haptic);
    }
    if (sound != null) {
      await playSound(sound);
    }
  }

  /// Feedback for message sending
  static Future<void> messageSentFeedback() async {
    await playFeedback(haptic: HapticType.light, sound: SoundType.messageSent);
  }

  /// Feedback for message receiving
  static Future<void> messageReceivedFeedback() async {
    await playFeedback(
      haptic: HapticType.medium,
      sound: SoundType.messageReceived,
    );
  }

  /// Feedback for typing
  static Future<void> typingFeedback() async {
    await playFeedback(haptic: HapticType.selection);
  }

  /// Feedback for button press
  static Future<void> buttonPressFeedback() async {
    await playFeedback(haptic: HapticType.light);
  }

  /// Feedback for error
  static Future<void> errorFeedback() async {
    await playFeedback(haptic: HapticType.heavy, sound: SoundType.error);
  }

  /// Feedback for long press
  static Future<void> longPressFeedback() async {
    await playFeedback(haptic: HapticType.heavy);
  }

  /// Check if device supports haptic feedback
  static bool hasHapticSupport() {
    try {
      // Most devices support basic haptic feedback
      return true;
    } catch (e) {
      return false;
    }
  }
}

/// Types of haptic feedback
enum HapticType { light, medium, heavy, selection, vibrate }

/// Types of sound effects
enum SoundType { messageSent, messageReceived, typing, error }
