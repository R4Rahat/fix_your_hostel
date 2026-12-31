// import 'package:client/screens/home.dart';
import 'package:client/features/auth/presentation/auth_wrapper.dart';
import 'package:client/core/theme/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

//seed colors

// final kDarkColorScheme = ColorScheme.fromSeed(
//   brightness: Brightness.dark,
//   seedColor:AppColors.bgDark,
// );

void main() {
  runApp(const ProviderScope(child : MyApp()) );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      darkTheme: buildDarkTheme(),
      theme: buildLightTheme(),
      themeMode: ThemeMode.dark,
      title: 'Fix hostel',
      home: AuthWrapper(),
    );
  }
}
