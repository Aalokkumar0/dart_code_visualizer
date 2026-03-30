import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/visualization_provider.dart';
import 'utils/theme_constants.dart';
import 'widgets/main_layout.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DartCodeVisualizerApp());
}

class DartCodeVisualizerApp extends StatelessWidget {
  const DartCodeVisualizerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => VisualizationProvider()),
      ],
      child: MaterialApp(
        title: 'Dart Code Visualizer',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const MainLayout(),
      ),
    );
  }
}
