/// Performance utilities for optimizing the app on low-end devices
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Performance optimization utilities for grandparents dialer
class PerformanceUtils {
  
  /// Debounce function for settings updates to prevent excessive writes
  static final Map<String, Timer?> _debounceTimers = {};
  
  static void debounce(String key, Duration duration, VoidCallback callback) {
    _debounceTimers[key]?.cancel();
    _debounceTimers[key] = Timer(duration, callback);
  }
  
  /// Memory-efficient widget builder that limits rebuilds
  static Widget buildOptimizedWidget({
    required Widget child,
    bool enableRepaintBoundary = true,
    bool enableAutomaticKeepAlive = false,
  }) {
    Widget widget = child;
    
    if (enableRepaintBoundary) {
      widget = RepaintBoundary(child: widget);
    }
    
    if (enableAutomaticKeepAlive) {
      widget = AutomaticKeepAliveClientMixin as Widget;
    }
    
    return widget;
  }
  
  /// Safe grid count that ensures good performance
  static int getSafeGridCount(int requestedCount) {
    // Limit grid count based on platform capabilities
    if (defaultTargetPlatform == TargetPlatform.android) {
      // Android low-end devices: max 4 columns
      return requestedCount.clamp(1, 4);
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      // iOS typically handles more columns better
      return requestedCount.clamp(1, 5);
    }
    return requestedCount.clamp(1, 3); // Conservative default
  }
  
  /// Safe text size that ensures readability and performance
  static double getSafeTextSize(double requestedSize) {
    // Ensure text size is within reasonable bounds
    return requestedSize.clamp(12.0, 30.0);
  }
  
  /// Check if device is likely low-end based on available metrics
  static bool isLowEndDevice() {
    // This is a simplified check - in a real app you might want to use
    // device_info_plus package for more detailed hardware information
    return defaultTargetPlatform == TargetPlatform.android;
  }
  
  /// Get optimized animation duration based on device capability
  static Duration getOptimizedAnimationDuration() {
    if (isLowEndDevice()) {
      return const Duration(milliseconds: 150); // Shorter animations
    }
    return const Duration(milliseconds: 300); // Standard animations
  }
  
  /// Memory cleanup utilities
  static void performMemoryCleanup() {
    // Clear any cached images if needed
    imageCache.clear();
    imageCache.clearLiveImages();
    
    // Clear debug timers
    _debounceTimers.forEach((key, timer) {
      timer?.cancel();
    });
    _debounceTimers.clear();
  }
}

/// Extension on BuildContext for performance utilities
extension PerformanceContext on BuildContext {
  /// Check if current theme is dark
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
  
  /// Get safe media query data to prevent rebuilds
  MediaQueryData get safeMediaQuery => MediaQuery.of(this);
  
  /// Get screen size category for responsive design
  ScreenSize get screenSize {
    final size = MediaQuery.of(this).size;
    if (size.width < 600) return ScreenSize.small;
    if (size.width < 900) return ScreenSize.medium;
    return ScreenSize.large;
  }
}

/// Screen size categories for responsive design
enum ScreenSize { small, medium, large }

/// Timer class for debouncing
class Timer {
  final Duration duration;
  final VoidCallback callback;
  bool _isActive = true;
  
  Timer(this.duration, this.callback) {
    Future.delayed(duration, () {
      if (_isActive) {
        callback();
      }
    });
  }
  
  void cancel() {
    _isActive = false;
  }
}
