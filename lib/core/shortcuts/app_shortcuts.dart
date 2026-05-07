import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Intents
class RefreshIntent extends Intent { const RefreshIntent(); }
class NavigateHomeIntent extends Intent { const NavigateHomeIntent(); }
class OpenSearchIntent extends Intent { const OpenSearchIntent(); }
class ToggleThemeIntent extends Intent { const ToggleThemeIntent(); }
class SaveCityIntent extends Intent { const SaveCityIntent(); }

class AppShortcuts {
  static final Map<LogicalKeySet, Intent> shortcuts = {
    LogicalKeySet(LogicalKeyboardKey.meta, LogicalKeyboardKey.keyR): const RefreshIntent(),
    LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.keyR): const RefreshIntent(),

    LogicalKeySet(LogicalKeyboardKey.meta, LogicalKeyboardKey.digit1): const NavigateHomeIntent(),
    LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.digit1): const NavigateHomeIntent(),

    LogicalKeySet(LogicalKeyboardKey.meta, LogicalKeyboardKey.keyF): const OpenSearchIntent(),
    LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.keyF): const OpenSearchIntent(),

    LogicalKeySet(LogicalKeyboardKey.meta, LogicalKeyboardKey.keyT): const ToggleThemeIntent(),
    LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.keyT): const ToggleThemeIntent(),

    LogicalKeySet(LogicalKeyboardKey.meta, LogicalKeyboardKey.keyS): const SaveCityIntent(),
    LogicalKeySet(LogicalKeyboardKey.control, LogicalKeyboardKey.keyS): const SaveCityIntent(),
  };
}
