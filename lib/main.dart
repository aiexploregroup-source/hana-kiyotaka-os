import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';

import 'screens/onboarding_screen.dart';
import 'screens/root_shell.dart';
import 'state/app_state.dart';
import 'theme/hana_theme.dart';
import 'widgets/window_frame.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final state = await AppState.load();

  // Give the desktop build a proper window instead of a tiny default one.
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.windows) {
    try {
      await windowManager.ensureInitialized();
      final view = WidgetsBinding.instance.platformDispatcher.views.first;
      final screen = view.physicalSize / view.devicePixelRatio;
      final windowSize = Size(
        (screen.width - 80).clamp(920.0, 1320.0).toDouble(),
        (screen.height - 80).clamp(620.0, 840.0).toDouble(),
      );
      final options = WindowOptions(
        size: windowSize,
        minimumSize: const Size(920, 620),
        center: true,
        backgroundColor: Color(0xFF07070B),
        skipTaskbar: false,
        titleBarStyle: TitleBarStyle.hidden,
        windowButtonVisibility: false,
      );
      await windowManager.waitUntilReadyToShow(options, () async {
        await windowManager.setTitle('Hana Kiyotaka Study OS');
        await windowManager.setMinimumSize(const Size(920, 620));
        await windowManager.center();
        await windowManager.show();
        await windowManager.focus();
      });
    } catch (_) {
      // Window management is a nicety; the app still runs without it.
    }
  }

  runApp(
    ChangeNotifierProvider<AppState>.value(
      value: state,
      child: const HanaApp(),
    ),
  );
}

class HanaApp extends StatelessWidget {
  const HanaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        final accent = accentFromId(state.settings.accent);
        return MaterialApp(
          title: 'Hana Kiyotaka Study OS',
          debugShowCheckedModeBanner: false,
          theme: hanaTheme(Brightness.light, accent),
          darkTheme: hanaTheme(Brightness.dark, accent),
          themeMode: state.settings.mode,
          home: state.onboarded ? const RootShell() : const OnboardingScreen(),
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(textScaler: TextScaler.noScaling),
              child: DesktopWindowFrame(child: child ?? const SizedBox.shrink()),
            );
          },
        );
      },
    );
  }
}
