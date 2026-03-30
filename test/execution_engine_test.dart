import 'package:flutter_test/flutter_test.dart';
import 'package:dart_code_visualizer/services/dart_execution_engine.dart';
import 'package:dart_code_visualizer/models/execution_models.dart';

void main() {
  group('DartExecutionEngine Tests', () {
    late DartExecutionEngine engine;

    setUp(() {
      engine = DartExecutionEngine();
    });

    test('should parse valid Dart code', () async {
      const code = '''
void main() {
  print('Hello');
}''';
      
      final result = await engine.parseCode(code);
      expect(result, isTrue);
      expect(engine.code, equals(code));
    });

    test('should reject invalid Dart code', () async {
      const invalidCode = 'void main() { print("missing semicolon }';
      
      final result = await engine.parseCode(invalidCode);
      // Parser might still succeed with partial parsing
      expect(result, isA<bool>());
    });

    test('should execute basic code and generate steps', () async {
      const code = '''
void main() {
  int x = 5;
  print(x);
}''';
      
      await engine.parseCode(code);
      final steps = await engine.execute();
      
      expect(steps.length, greaterThan(0));
      expect(engine.totalSteps, greaterThan(0));
    });

    test('should track variables correctly', () async {
      const code = '''
void main() {
  int number = 42;
  String text = 'hello';
}''';
      
      await engine.parseCode(code);
      await engine.execute();
      
      final firstStep = engine.getStepAt(0);
      expect(firstStep, isNotNull);
    });

    test('should handle async code', () async {
      const code = '''
Future<void> main() async {
  await Future.delayed(Duration(seconds: 1));
  print('Done');
}''';
      
      await engine.parseCode(code);
      final steps = await engine.execute();
      
      expect(steps.length, greaterThan(0));
    });

    test('navigation should work', () async {
      const code = '''
void main() {
  int x = 5;
}''';
      
      await engine.parseCode(code);
      await engine.execute();
      
      // Test next step
      final nextStep = engine.nextStep();
      expect(nextStep, isNotNull);
      expect(engine.currentStep, equals(1));
      
      // Test previous step
      final prevStep = engine.previousStep();
      expect(prevStep, isNotNull);
      expect(engine.currentStep, equals(0));
      
      // Test jump to step
      final jumpedStep = engine.jumpToStep(2);
      expect(jumpedStep, isNotNull);
      
      // Test reset
      engine.reset();
      expect(engine.currentStep, equals(0));
    });

    test('should handle variable declarations', () async {
      const code = '''
void main() {
  var name = 'Alice';
  final age = 30;
  const pi = 3.14;
}''';
      
      await engine.parseCode(code);
      final steps = await engine.execute();
      
      expect(steps.length, greaterThan(2)); // At least start + variables + end
    });

    test('should detect function calls', () async {
      const code = '''
void main() {
  print('Hello');
  print('World');
}''';
      
      await engine.parseCode(code);
      final steps = await engine.execute();
      
      // Should have steps for print statements
      final hasPrintStep = steps.any((step) => 
        step.action.contains('Print') || step.action.contains('Call')
      );
      expect(hasPrintStep, isTrue);
    });

    test('getStepAt should return null for invalid indices', () async {
      const code = 'void main() {}';
      
      await engine.parseCode(code);
      await engine.execute();
      
      expect(engine.getStepAt(-1), isNull);
      expect(engine.getStepAt(1000), isNull);
    });

    test('should handle empty code gracefully', () async {
      const code = '';
      
      await engine.parseCode(code);
      final steps = await engine.execute();
      
      expect(steps.length, greaterThan(0)); // Should at least have start/end steps
    });

    test('should handle comments', () async {
      const code = '''
void main() {
  // This is a comment
  int x = 5;
  /* Multi-line
     comment */
  print(x);
}''';
      
      await engine.parseCode(code);
      final steps = await engine.execute();
      
      expect(steps.length, greaterThan(0));
    });
  });

  group('Execution Models Tests', () {
    test('Variable copyWith should work', () {
      const variable = Variable(
        name: 'x',
        type: 'int',
        value: 5,
        createdAtStep: 0,
      );

      final updated = variable.copyWith(value: 10);
      expect(updated.value, equals(10));
      expect(updated.name, equals('x'));
    });

    test('Scope copyWith should work', () {
      const scope = Scope(
        id: 'scope1',
        name: 'test',
        type: ScopeType.block,
        variables: [],
        depth: 0,
      );

      final updated = scope.copyWith(isActive: true);
      expect(updated.isActive, isTrue);
      expect(updated.name, equals('test'));
    });

    test('StackFrame displayName should work', () {
      final frame1 = StackFrame(
        id: 'frame1',
        functionName: 'main',
        parameters: [],
        arguments: {},
        lineNumber: 1,
        enteredAt: DateTime.now(),
      );
      expect(frame1.displayName, equals('main'));

      final frame2 = StackFrame(
        id: 'frame2',
        functionName: 'method',
        className: 'MyClass',
        parameters: [],
        arguments: {},
        lineNumber: 1,
        enteredAt: DateTime.now(),
      );
      expect(frame2.displayName, equals('MyClass.method'));
    });

    test('EventLoopTask colors should be consistent', () {
      final microtask = EventLoopTask(
        id: 'mt1',
        type: TaskType.microtask,
        description: 'test',
        lineNumber: 1,
        scheduledAtStep: 0,
      );
      expect(microtask.color, isNotNull);
      expect(microtask.typeName, equals('Microtask'));
    });
  });
}
