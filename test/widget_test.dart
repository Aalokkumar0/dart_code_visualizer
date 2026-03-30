// This is a basic Flutter widget test for the Dart Code Visualizer

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dart_code_visualizer/main.dart';
import 'package:dart_code_visualizer/providers/visualization_provider.dart';

void main() {
  testWidgets('App loads successfully', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const DartCodeVisualizerApp());

    // Verify that the app title is displayed
    expect(find.text('Dart Code Visualizer'), findsOneWidget);
    
    // Verify that the code editor panel is present
    expect(find.byType(SingleChildScrollView), findsAtLeastNWidgets(1));
  });
  
  testWidgets('Visualization provider works', (WidgetTester tester) async {
    final provider = VisualizationProvider();
    
    // Test setting code
    const testCode = '''
void main() {
  print('Hello');
}''';
    
    await provider.setCode(testCode);
    expect(provider.code, equals(testCode));
    expect(provider.isParsed, isTrue);
    
    // Test execution
    await provider.execute();
    expect(provider.totalSteps, greaterThan(0));
  });
}
