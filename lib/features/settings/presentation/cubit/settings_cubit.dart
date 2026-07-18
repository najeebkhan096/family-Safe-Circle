import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:familysafecircle/core/theme/app_theme_controller.dart';

class SettingsCubit extends Cubit<ThemeMode> {
  SettingsCubit() : super(themeMode.value) {
    themeMode.addListener(_onThemeChanged);
  }

  void _onThemeChanged() => emit(themeMode.value);

  void setDarkMode(bool enabled) {
    themeMode.value = enabled ? ThemeMode.dark : ThemeMode.light;
  }

  @override
  Future<void> close() {
    themeMode.removeListener(_onThemeChanged);
    return super.close();
  }
}
