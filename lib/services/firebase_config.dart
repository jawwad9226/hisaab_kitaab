import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

class FirebaseConfig {
  static final FirebaseConfig _instance = FirebaseConfig._internal();

  factory FirebaseConfig() {
    return _instance;
  }

  FirebaseConfig._internal();

  static final FirebaseAnalytics analytics = FirebaseAnalytics.instance;

  /// Initialize Firebase for the application
  /// This should be called in main() before running the app
  static Future<void> initialize() async {
    try {
      // Check if Firebase is available (web may not have it configured)
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }

      // Set up Crashlytics in production
      if (!kDebugMode) {
        // In production, automatically catch and report errors
        FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
      }

      // Enable Firebase Analytics collection in production only
      await analytics.setAnalyticsCollectionEnabled(!kDebugMode);

      print('[Firebase] Initialization completed successfully');
    } catch (e) {
      print('[Firebase] Initialization skipped or failed (dev mode): $e');
      // Don't rethrow - allow app to continue without Firebase in dev mode
    }
  }

  /// Log a custom event for analytics
  static Future<void> logEvent({
    required String name,
    Map<String, dynamic>? parameters,
  }) async {
    try {
      await analytics.logEvent(
        name: name,
        parameters: parameters?.cast<String, Object>(),
      );
    } catch (e) {
      print('[Analytics] Event logging failed: $e');
    }
  }

  /// Log user sign in
  static Future<void> logSignIn(String userId) async {
    try {
      await analytics.setUserId(id: userId);
      await logEvent(name: 'user_signin');
    } catch (e) {
      print('[Analytics] Sign in logging failed: $e');
    }
  }

  /// Log user sign out
  static Future<void> logSignOut() async {
    try {
      await analytics.setUserId(id: null);
      await logEvent(name: 'user_signout');
    } catch (e) {
      print('[Analytics] Sign out logging failed: $e');
    }
  }

  /// Log transaction created
  static Future<void> logTransactionCreated({
    required String type, // 'credit' or 'payment'
    required double amount,
  }) async {
    try {
      await logEvent(
        name: 'transaction_created',
        parameters: {
          'type': type,
          'amount': amount,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
    } catch (e) {
      print('[Analytics] Transaction logging failed: $e');
    }
  }

  /// Log party created
  static Future<void> logPartyCreated(String category) async {
    try {
      await logEvent(
        name: 'party_created',
        parameters: {
          'category': category,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
    } catch (e) {
      print('[Analytics] Party logging failed: $e');
    }
  }

  /// Log sync completed
  static Future<void> logSyncCompleted({
    required int recordCount,
    required bool success,
    String? errorMessage,
  }) async {
    try {
      await logEvent(
        name: 'sync_completed',
        parameters: {
          'record_count': recordCount,
          'success': success,
          'error': errorMessage,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
    } catch (e) {
      print('[Analytics] Sync logging failed: $e');
    }
  }

  /// Log app screen view
  static Future<void> logScreenView(String screenName) async {
    try {
      await analytics.logScreenView(screenName: screenName);
    } catch (e) {
      print('[Analytics] Screen view logging failed: $e');
    }
  }

  /// Record an exception to Crashlytics
  static Future<void> recordException(
    dynamic exception, {
    StackTrace? stackTrace,
    String? reason,
  }) async {
    try {
      await FirebaseCrashlytics.instance.recordError(
        exception,
        stackTrace,
        reason: reason,
      );
    } catch (e) {
      print('[Crashlytics] Exception recording failed: $e');
    }
  }

  /// Set custom Crashlytics keys for debugging
  static void setCrashlyticsKey(String key, String value) {
    try {
      FirebaseCrashlytics.instance.setCustomKey(key, value);
    } catch (e) {
      print('[Crashlytics] Set key failed: $e');
    }
  }

  /// Get Firebase Analytics instance
  static FirebaseAnalytics getAnalytics() {
    return analytics;
  }

  /// Check if Firebase is initialized
  static bool isInitialized() {
    try {
      Firebase.apps;
      return true;
    } catch (e) {
      return false;
    }
  }
}
