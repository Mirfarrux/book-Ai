import 'package:book_ai/core/app/di/injection_container.dart';
import 'package:book_ai/features/book/presentation/screens/book_summary_screen.dart';
import 'package:book_ai/features/book/presentation/screens/history_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:get/get_navigation/src/routes/get_route.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDI();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AI Book Summary',

      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: ThemeMode.system,
      getPages: [
        GetPage(name: "/history", page: () => HistoryScreen()),
        GetPage(name: "/summary", page: () => const SummaryScreen()),
      ],
      home: SummaryScreen(),
    );
  }
}
