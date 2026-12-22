import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = AppState();
  await appState.init();
  runApp(ParishuddhaGrandhamApp(appState: appState));
}

class ParishuddhaGrandhamApp extends StatelessWidget {
  final AppState appState;

  const ParishuddhaGrandhamApp({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return MaterialApp(
          title: 'పరిశుద్ధ గ్రంథము',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme(),
          darkTheme: AppTheme.darkTheme(),
          themeMode: appState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: HomeScreen(appState: appState),
        );
      },
    );
  }
}
