import 'package:flutter/material.dart';

/// App-wide theme selection, shared by the app shell and settings UI.
final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.system);
