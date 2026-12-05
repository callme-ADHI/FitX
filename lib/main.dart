import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/router.dart';
import 'app/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: FitxApp()));
}

class FitxApp extends ConsumerWidget {
  const FitxApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: 'FitX',
      debugShowCheckedModeBanner: false,
      theme: FitxTheme.dark(),
      routerConfig: router,
    );
  }
}
