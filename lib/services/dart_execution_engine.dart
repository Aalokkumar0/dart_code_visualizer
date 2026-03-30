import 'package:analyzer/dart/analysis/utilities.dart';
import '../models/execution_models.dart';

/// Simulates Dart code execution step-by-step for visualization
class DartExecutionEngine {
  String _code = '';
  List<String> _lines = [];
  final List<ExecutionStep> _steps = [];
  int _currentStep = 0;

  // Execution state
  final Map<String, Variable> _variables = {};
  final List<StackFrame> _callStack = [];
  final Map<String, HeapObject> _heap = {};
  final List<EventLoopTask> _microtaskQueue = [];
  final List<EventLoopTask> _eventQueue = [];
  final List<Scope> _scopes = [];
  IsolateInfo? _currentIsolate;

  int _stepCounter = 0;
  int _heapCounter = 0;
  int _scopeCounter = 0;

  String get code => _code;
  List<ExecutionStep> get steps => List.unmodifiable(_steps);
  int get currentStep => _currentStep;
  int get totalSteps => _steps.length;

  /// Parse and prepare code for execution visualization
  Future<bool> parseCode(String code) async {
    _code = code;
    _lines = code.split('\n');
    _steps.clear();
    _stepCounter = 0;

    try {
      parseString(content: code);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Execute code step-by-step and generate visualization data
  Future<List<ExecutionStep>> execute() async {
    _steps.clear();
    _variables.clear();
    _callStack.clear();
    _heap.clear();
    _microtaskQueue.clear();
    _eventQueue.clear();
    _scopes.clear();
    _stepCounter = 0;
    _heapCounter = 0;
    _scopeCounter = 0;

    // Create global scope
    _createScope('global', ScopeType.global);

    // Create main isolate
    _currentIsolate = IsolateInfo(
      id: 'isolate_main',
      name: 'main',
      isMain: true,
      currentStep: 0,
    );

    try {
      await _simulateExecution();

      _addStep(
        lineNumber: maxLineNumber(),
        action: 'Execution Complete',
        explanation:
            'The program has finished executing. All synchronous code has run, '
            'and all pending microtasks and events have been processed. '
            'The Dart isolate is now idle.',
      );
    } catch (e) {
      _addError(e.toString());
    }

    return List.unmodifiable(_steps);
  }

  /// Simulate execution by analyzing code patterns
  Future<void> _simulateExecution() async {
    final isAsync = _code.contains('async');
    final hasFutures = _code.contains('Future');
    final hasStreams = _code.contains('Stream');
    final hasClasses = _code.contains('class ');
    final hasAwait = _code.contains('await');

    _addStep(
      lineNumber: 1,
      action: 'Start Execution',
      explanation:
          'The Dart VM initializes a new isolate — an independent unit of execution with its own memory heap, event loop, and call stack. '
          'Isolates do not share memory with each other. The main isolate begins loading your program.',
    );

    // Enter main function
    final mainLine = _findLineContaining('void main') ??
        _findLineContaining('Future<void> main') ??
        1;
    _pushStackFrame('main', lineNumber: mainLine);
    _createScope('main', ScopeType.function);

    _addStep(
      lineNumber: mainLine,
      action: 'Enter main()',
      explanation:
          'Entering the main() function — the mandatory entry point of every Dart program. '
          'A new stack frame is pushed onto the call stack to track this function\'s local variables, parameters, and return address. '
          '${isAsync ? "The `async` keyword means this function returns a Future<void> and can use `await` inside." : "This is a synchronous main function that executes line by line."}',
    );

    // Process lines intelligently
    bool insideClass = false;
    bool insideFunction = false;
    String? currentFunctionName;
    int braceDepth = 0;

    for (int i = 0; i < _lines.length; i++) {
      final lineNum = i + 1;
      final line = _lines[i].trim();

      if (line.isEmpty || line == '{' || line == '}') {
        if (line == '{') braceDepth++;
        if (line == '}') {
          braceDepth--;
          if (braceDepth == 1 && insideFunction) {
            // Exiting a helper function
            if (currentFunctionName != null && _callStack.length > 1) {
              _addStep(
                lineNumber: lineNum,
                action: 'Return',
                explanation:
                    'Returning from function `$currentFunctionName`. '
                    'The stack frame is popped off the call stack, and control returns to the caller. '
                    'Any local variables inside this function are now out of scope and eligible for garbage collection.',
              );
              _popStackFrame();
            }
            insideFunction = false;
            currentFunctionName = null;
          }
          if (braceDepth == 0) insideClass = false;
        }
        continue;
      }

      if (line.startsWith('//')) continue;
      if (line.startsWith('import')) continue;

      // Class declaration
      if (line.startsWith('class ')) {
        final className = line.split(' ')[1].split('{').first.trim();
        insideClass = true;
        braceDepth++;
        _createHeapObject('class $className (blueprint)', {
          'type': 'Class',
          'name': className,
        });
        _addStep(
          lineNumber: lineNum,
          action: 'Define Class',
          explanation:
              'Defining class `$className`. In Dart, a class is a blueprint for creating objects. '
              'The class definition is loaded into memory but no instances are created yet. '
              'Classes can contain fields (data), constructors (initialization), and methods (behavior).',
        );
        continue;
      }

      // Constructor or method definition inside class
      if (insideClass && line.contains('(') && !line.contains('=') &&
          !line.contains('return') && !line.contains('print') &&
          !line.contains('await') && !line.startsWith('final') &&
          !line.startsWith('var') && !line.startsWith('int') &&
          !line.startsWith('String') && !line.startsWith('double') &&
          !line.startsWith('bool')) {
        continue;
      }

      // Function definition (top-level helper, not main)
      if ((line.startsWith('Future') || line.startsWith('void') ||
              line.startsWith('String') || line.startsWith('int') ||
              line.startsWith('dynamic')) &&
          line.contains('(') &&
          line.contains(')') &&
          !line.contains('=>') &&
          !line.startsWith('void main') &&
          !line.startsWith('Future<void> main')) {
        final fnMatch = RegExp(r'\b(\w+)\s*\(').firstMatch(line);
        final fnName = fnMatch?.group(1) ?? 'function';
        insideFunction = true;
        currentFunctionName = fnName;
        braceDepth++;
        continue;
      }

      // Variable declaration
      if (_isVariableDeclaration(line)) {
        final varInfo = _parseVariableDeclaration(line);
        final name = varInfo['name'] as String;
        final type = varInfo['type'] as String;
        final value = varInfo['value'] as String;

        _createVariable(name, type, value);

        // If it's an object type, also put it in the heap
        if (type == 'var' || (type[0] == type[0].toUpperCase() && type != 'String' && type != 'bool')) {
          _createHeapObject(type, {'name': name, 'value': value});
        }

        _addStep(
          lineNumber: lineNum,
          action: 'Declare Variable',
          explanation:
              'Declaring variable `$name` of type `$type`. '
              '${_getVariableExplanation(type, value)} '
              'In Dart, all variables are null-safe by default unless declared with `?`. '
              '${type == 'final' ? '`final` variables can only be set once — they are single-assignment references.' : ''}'
              '${type == 'const' ? '`const` is a compile-time constant — its value must be known at build time.' : ''}',
        );
        continue;
      }

      // Assignment (not declaration)
      if (line.contains('=') && !line.contains('==') &&
          !line.contains('=>') && !_isVariableDeclaration(line) &&
          !line.startsWith('//')) {
        final parts = line.split('=');
        if (parts.length >= 2) {
          final varName = parts.first
              .trim()
              .replaceAll('final ', '')
              .replaceAll('var ', '');
          final value = parts.skip(1).join('=').trim().replaceAll(';', '');

          if (_variables.containsKey(varName)) {
            final oldVal = _variables[varName]!.value;
            _updateVariable(varName, value);
            _addStep(
              lineNumber: lineNum,
              action: 'Assignment',
              explanation:
                  'Reassigning variable `$varName`. '
                  'The old value `$oldVal` is discarded and replaced with `$value`. '
                  'In Dart, the assignment operator `=` evaluates the right-hand side first, '
                  'then stores the result in the left-hand variable. '
                  'The old value may be garbage collected if nothing else references it.',
            );
          }
        }
        continue;
      }

      // Print statement
      if (line.contains('print(')) {
        final contentMatch = RegExp(r'print\((.+)\)').firstMatch(line);
        final content = contentMatch?.group(1) ?? '...';
        _addStep(
          lineNumber: lineNum,
          action: 'Print Output',
          explanation:
              'Calling `print($content)` writes a string to the standard output stream (stdout). '
              'In Flutter apps, this appears in the debug console. '
              'Under the hood, `print()` calls `toString()` on the argument and appends a newline character. '
              'String interpolation (`\$variable`) is evaluated before passing to print.',
        );
        continue;
      }

      // Future.microtask
      if (line.contains('Future.microtask')) {
        _microtaskQueue.add(EventLoopTask(
          id: 'microtask_$_stepCounter',
          type: TaskType.microtask,
          description: 'Microtask callback',
          lineNumber: lineNum,
          scheduledAtStep: _stepCounter,
          sourceFunction: _callStack.isNotEmpty ? _callStack.last.functionName : 'main',
        ));
        _addStep(
          lineNumber: lineNum,
          action: 'Schedule Microtask',
          explanation:
              '`Future.microtask()` schedules a callback in the microtask queue — the highest-priority queue in Dart\'s event loop. '
              'Microtasks always run before any event queue tasks. '
              'They are processed immediately after the current synchronous code finishes, '
              'before the event loop picks up the next event.',
        );
        continue;
      }

      // Future.delayed or Future()
      if (line.contains('Future.delayed') || line.contains('Future(')) {
        final isDelayed = line.contains('Future.delayed');
        Duration delay = Duration.zero;
        if (isDelayed) {
          final msMatch = RegExp(r'(\d+)').firstMatch(line);
          final ms = int.tryParse(msMatch?.group(1) ?? '0') ?? 0;
          delay = Duration(milliseconds: ms);
        }

        _eventQueue.add(EventLoopTask(
          id: 'event_$_stepCounter',
          type: TaskType.event,
          description: isDelayed ? 'Future.delayed callback' : 'Future callback',
          lineNumber: lineNum,
          scheduledAtStep: _stepCounter,
          delay: delay,
          sourceFunction: _callStack.isNotEmpty ? _callStack.last.functionName : 'main',
        ));

        _addStep(
          lineNumber: lineNum,
          action: 'Schedule Future',
          explanation:
              '${isDelayed ? "Future.delayed(Duration(...)) schedules a callback after a minimum delay." : "Future(...) schedules a callback in the event queue."} '
              'Unlike microtasks, the event queue is lower priority — it is processed only when the microtask queue is empty. '
              'The Dart event loop processes tasks in this order: '
              '1) Synchronous code → 2) Microtasks → 3) Event queue. '
              '${isDelayed ? "The delay is a *minimum* wait time — the actual execution may be later if the isolate is busy." : ""}',
        );
        continue;
      }

      // then() chain
      if (line.contains('.then(')) {
        _addStep(
          lineNumber: lineNum,
          action: 'Register .then() Callback',
          explanation:
              '`.then()` registers a callback to be invoked when the Future completes successfully. '
              'This callback is placed in the microtask queue once the Future resolves. '
              'You can chain multiple `.then()` calls — each receives the previous result. '
              'If an error occurs, use `.catchError()` to handle it.',
        );
        continue;
      }

      // Await expression
      if (line.contains('await ')) {
        final awaitedExpr = line.replaceAll('await ', '').trim().replaceAll(';', '');
        _addStep(
          lineNumber: lineNum,
          action: 'Await',
          explanation:
              '`await $awaitedExpr` — suspending execution of the current async function until the Future completes. '
              'This does NOT block the thread! Instead, the current function yields control back to the event loop. '
              'Other microtasks and events can run while waiting. '
              'When the awaited Future resolves, execution resumes from this exact line with the resolved value. '
              'This is the key difference between async Dart and blocking code in other languages.',
        );
        continue;
      }

      // Stream operations
      if (line.contains('Stream.') || line.contains('.listen(')) {
        if (line.contains('.listen(')) {
          _eventQueue.add(EventLoopTask(
            id: 'stream_$_stepCounter',
            type: TaskType.stream,
            description: 'Stream event listener',
            lineNumber: lineNum,
            scheduledAtStep: _stepCounter,
            sourceFunction: _callStack.isNotEmpty ? _callStack.last.functionName : null,
          ));
          _addStep(
            lineNumber: lineNum,
            action: 'Listen to Stream',
            explanation:
                '`.listen()` subscribes to the Stream and registers a callback for each data event. '
                'Streams are asynchronous sequences of data — like a pipe that delivers values over time. '
                'Each event from the stream triggers your callback and is processed through the event queue. '
                'Streams can be single-subscription (most common) or broadcast (multiple listeners).',
          );
        } else {
          _addStep(
            lineNumber: lineNum,
            action: 'Create Stream',
            explanation:
                'Creating a Stream — an asynchronous sequence of data values. '
                'Streams are the backbone of reactive programming in Dart. '
                '`Stream.fromIterable()` converts a synchronous list into an asynchronous stream. '
                'Streams can emit values, errors, and a done event when complete.',
          );
        }
        continue;
      }

      // Object instantiation (e.g., Person('Alice', 30))
      if (line.contains('= ') && _hasCapitalLetter(line) && line.contains('(')) {
        final className = _extractClassName(line);
        if (className.isNotEmpty && className != 'Future' &&
            className != 'Stream' && className != 'Duration') {
          final varName = line.split('=').first.trim()
              .replaceAll('final ', '').replaceAll('var ', '').trim()
              .split(' ').last;
          final heapId = _createHeapObjectReturningId(className, {
            'type': 'instance',
            'class': className,
          });
          _createVariable(varName, className, '@$heapId (heap ref)');
          _addStep(
            lineNumber: lineNum,
            action: 'Create Object',
            explanation:
                'Calling the `$className()` constructor to create a new instance. '
                'The object is allocated on the heap — Dart\'s managed memory region. '
                'A reference (memory address) is stored in the variable `$varName` on the stack. '
                'The actual data lives on the heap; the variable only holds a pointer to it. '
                'Dart\'s garbage collector will automatically free this memory when no references remain.',
          );
          continue;
        }
      }

      // Method call on object (e.g., person.greet())
      if (line.contains('.') && line.contains('(') && line.contains(')') &&
          !line.contains('print') && !line.contains('Future') &&
          !line.contains('Stream') && !line.contains('=')) {
        final dotMatch = RegExp(r'(\w+)\.(\w+)\s*\(').firstMatch(line);
        if (dotMatch != null) {
          final objName = dotMatch.group(1)!;
          final methodName = dotMatch.group(2)!;
          _pushStackFrame(methodName, lineNumber: lineNum,
              arguments: {'receiver': objName});
          _addStep(
            lineNumber: lineNum,
            action: 'Call Method',
            explanation:
                'Calling method `$methodName` on object `$objName`. '
                'A new stack frame is pushed for this method call, '
                'containing the method\'s own local variables and the implicit `this` reference. '
                'When the method returns, the frame is popped and execution resumes here.',
          );
          _popStackFrame();
          continue;
        }
      }

      // Regular function call
      if (line.contains('(') && line.contains(')') &&
          !line.contains('print') && !line.contains('Future') &&
          !line.contains('Stream') && !line.contains('=')) {
        final methodName = _extractMethodName(line);
        if (methodName.isNotEmpty && methodName != 'print' &&
            methodName != 'await' && methodName != 'main') {
          _pushStackFrame(methodName, lineNumber: lineNum);
          _addStep(
            lineNumber: lineNum,
            action: 'Call Method',
            explanation:
                'Calling function `$methodName()`. '
                'A new frame is pushed onto the call stack. '
                'The call stack tracks the current execution path — if an error occurs, '
                'the stack trace shows every frame from main() down to the error location. '
                'Deep recursion can overflow the stack, causing a StackOverflowError.',
          );
          _popStackFrame();
          continue;
        }
      }

      // Return statement
      if (line.startsWith('return')) {
        final returnVal = line.replaceAll('return', '').trim().replaceAll(';', '');
        _addStep(
          lineNumber: lineNum,
          action: 'Return',
          explanation:
              'Returning${returnVal.isNotEmpty ? " `$returnVal`" : ""} from the current function. '
              'The stack frame is popped from the call stack, releasing all local variables. '
              'The return value (if any) is passed back to the caller. '
              '${isAsync ? "In an async function, the returned value is automatically wrapped in a Future." : ""}',
        );
        continue;
      }
    }

    // --- Post-sync: Process microtasks ---
    if (_microtaskQueue.isNotEmpty) {
      final microtaskCount = _microtaskQueue.length;
      _addStep(
        lineNumber: maxLineNumber(),
        action: 'Process Microtasks',
        explanation:
            'Synchronous code has finished. The event loop now drains the microtask queue ($microtaskCount task${microtaskCount > 1 ? "s" : ""}). '
            'Microtasks have highest priority and MUST all complete before any event queue tasks run. '
            'This guarantees consistent ordering for Promise-like resolutions. '
            'Never schedule an infinite chain of microtasks — it will starve the event queue!',
      );

      final tasks = List.from(_microtaskQueue);
      for (final task in tasks) {
        _microtaskQueue.removeWhere((t) => t.id == task.id);
        _addStep(
          lineNumber: task.lineNumber,
          action: 'Execute Microtask',
          explanation:
              'Executing microtask: "${task.description}". '
              'This callback was scheduled earlier via Future.microtask() or as a .then() continuation. '
              'After this microtask, the event loop checks for more microtasks before moving to events.',
        );
      }
    }

    // --- Post-microtasks: Process events ---
    if (_eventQueue.isNotEmpty) {
      final eventCount = _eventQueue.length;
      _addStep(
        lineNumber: maxLineNumber(),
        action: 'Process Events',
        explanation:
            'Microtask queue is empty. Processing event queue ($eventCount event${eventCount > 1 ? "s" : ""}). '
            'Events include: timer callbacks, I/O completions, UI input events, and stream data. '
            'The event loop picks ONE event at a time, runs it to completion, then checks for new microtasks before the next event.',
      );

      final events = List.from(_eventQueue);
      for (final event in events) {
        _eventQueue.removeWhere((e) => e.id == event.id);
        _addStep(
          lineNumber: event.lineNumber,
          action: 'Execute Event',
          explanation:
              'Executing event: "${event.description}"${event.delay > Duration.zero ? " (scheduled after ${event.delay.inMilliseconds}ms delay)" : ""}. '
              'After this event callback completes, the event loop checks the microtask queue again before picking the next event.',
        );
      }
    }

    // Exiting main
    _addStep(
      lineNumber: maxLineNumber(),
      action: 'Exit main()',
      explanation:
          'The main() function has returned. Its stack frame is popped from the call stack. '
          '${hasStreams ? "Active stream subscriptions may keep the isolate alive even after main() returns." : ""}' 
          '${hasClasses ? " Objects allocated on the heap are now eligible for garbage collection if unreferenced." : ""}',
    );
    _popStackFrame();
  }

  String _getVariableExplanation(String type, String value) {
    switch (type) {
      case 'int':
        return 'Integers in Dart are arbitrary-precision on the VM, meaning no overflow by default. '
            '`int` is a fixed-size 64-bit integer on the web.';
      case 'double':
        return '`double` is a 64-bit IEEE 754 floating-point number. '
            'Be careful with equality comparisons on doubles due to floating-point precision.';
      case 'String':
        return '`String` in Dart is immutable — operations like concatenation create new strings. '
            'Use StringBuffer for efficient string building in loops.';
      case 'bool':
        return '`bool` can only be `true` or `false`. '
            'Dart does NOT support truthy/falsy values — only literal booleans are accepted in conditions.';
      case 'var':
        return '`var` lets Dart infer the type from the initial value. '
            'Once inferred, the type is fixed — `var` is NOT the same as JavaScript\'s dynamic `var`.';
      case 'final':
        return '`final` is a runtime constant — its value is set once and cannot be changed. '
            'The value can be determined at runtime (unlike `const`).';
      case 'const':
        return '`const` is a compile-time constant — the value must be deterministic at compile time. '
            '`const` objects are canonicalized, so identical `const` expressions share the same instance.';
      case 'dynamic':
        return '`dynamic` disables Dart\'s type checking for this variable. '
            'Use sparingly — it sacrifices compile-time safety for flexibility.';
      default:
        return 'This is an instance reference stored on the stack, pointing to an object on the heap.';
    }
  }

  bool _isVariableDeclaration(String line) {
    return line.startsWith('var ') ||
        line.startsWith('int ') ||
        line.startsWith('String ') ||
        line.startsWith('double ') ||
        line.startsWith('bool ') ||
        line.startsWith('final ') ||
        line.startsWith('const ') ||
        line.startsWith('dynamic ') ||
        line.startsWith('List ') ||
        line.startsWith('Map ') ||
        line.startsWith('Set ');
  }

  Map<String, String> _parseVariableDeclaration(String line) {
    line = line.replaceAll(';', '');
    final parts = line.split('=');
    final declPart = parts.first.trim();
    final valuePart =
        parts.length > 1 ? parts.skip(1).join('=').trim() : 'undefined';

    final tokens = declPart.split(' ').where((t) => t.isNotEmpty).toList();
    String type, name;

    if (tokens.length >= 2) {
      type = tokens.first;
      name = tokens.last;
    } else {
      type = 'dynamic';
      name = tokens.first;
    }

    return {'type': type, 'name': name, 'value': valuePart};
  }

  String _extractMethodName(String line) {
    final match = RegExp(r'(\w+)\s*\(').firstMatch(line);
    return match?.group(1) ?? '';
  }

  String _extractClassName(String line) {
    final match = RegExp(r'([A-Z]\w*)\s*\(').firstMatch(line);
    return match?.group(1) ?? '';
  }

  bool _hasCapitalLetter(String line) {
    return line.contains(RegExp(r'[A-Z]'));
  }

  int? _findLineContaining(String pattern) {
    for (int i = 0; i < _lines.length; i++) {
      if (_lines[i].contains(pattern)) {
        return i + 1;
      }
    }
    return null;
  }

  int maxLineNumber() => _lines.length;

  void _addStep({
    required int lineNumber,
    required String action,
    required String explanation,
    ExecutionStatus status = ExecutionStatus.stepped,
    String? error,
  }) {
    _stepCounter++;

    final lineIndex = (lineNumber - 1).clamp(0, _lines.length - 1);
    final codeLine = lineIndex >= 0 && lineIndex < _lines.length
        ? _lines[lineIndex].trim()
        : '';

    _steps.add(ExecutionStep(
      stepNumber: _stepCounter,
      lineNumber: lineNumber,
      code: codeLine,
      action: action,
      explanation: explanation,
      scopes: List.unmodifiable(_scopes),
      callStack: List.unmodifiable(_callStack),
      heap: Map.unmodifiable(_heap),
      microtaskQueue: List.unmodifiable(_microtaskQueue),
      eventQueue: List.unmodifiable(_eventQueue),
      isolate: _currentIsolate!,
      status: status,
      error: error,
      allVariables: Map.unmodifiable(_variables),
      variableChanges: [],
    ));
  }

  void _addError(String error) {
    _steps.add(ExecutionStep(
      stepNumber: ++_stepCounter,
      lineNumber: 1,
      code: '',
      action: 'Error',
      explanation: error,
      scopes: List.unmodifiable(_scopes),
      callStack: List.unmodifiable(_callStack),
      heap: Map.unmodifiable(_heap),
      microtaskQueue: List.unmodifiable(_microtaskQueue),
      eventQueue: List.unmodifiable(_eventQueue),
      isolate: _currentIsolate!,
      status: ExecutionStatus.error,
      error: error,
      allVariables: Map.unmodifiable(_variables),
      variableChanges: [],
    ));
  }

  String _createHeapId() => 'obj_${_heapCounter++}';

  String _createHeapObjectReturningId(
      String type, Map<String, dynamic> properties) {
    final id = _createHeapId();
    _heap[id] = HeapObject(
      id: id,
      type: type,
      properties: properties,
      createdAtStep: _stepCounter,
      size: properties.toString().length * 4,
    );
    return id;
  }

  void _createScope(String name, ScopeType type, {String? parentId}) {
    _scopeCounter++;
    final depth = parentId != null
        ? (_scopes.isNotEmpty ? _scopes.last.depth + 1 : 1)
        : 0;

    final scope = Scope(
      id: 'scope_${name}_$_scopeCounter',
      name: name,
      type: type,
      variables: [],
      parentId: parentId,
      depth: depth,
      isActive: true,
    );

    _scopes.add(scope);
  }

  void _createVariable(String name, String type, dynamic value,
      {String? scopeId}) {
    _variables[name] = Variable(
      name: name,
      type: type,
      value: value,
      scopeId: scopeId ?? (_scopes.isNotEmpty ? _scopes.last.id : null),
      createdAtStep: _stepCounter,
      isMutable: type != 'final' && type != 'const',
    );
  }

  void _updateVariable(String name, dynamic newValue) {
    if (_variables.containsKey(name)) {
      final oldVar = _variables[name]!;
      _variables[name] = oldVar.copyWith(
        value: newValue,
        modifiedAtStep: _stepCounter,
      );
    }
  }

  void _createHeapObject(String type, Map<String, dynamic> properties) {
    _createHeapObjectReturningId(type, properties);
  }

  void _pushStackFrame(String functionName,
      {List<String>? parameters,
      Map<String, dynamic>? arguments,
      int lineNumber = 1}) {
    final frameId = 'frame_${functionName}_$_stepCounter';
    _callStack.add(StackFrame(
      id: frameId,
      functionName: functionName,
      parameters: parameters ?? [],
      arguments: arguments ?? {},
      lineNumber: lineNumber,
      enteredAt: DateTime.now(),
    ));
  }

  void _popStackFrame() {
    if (_callStack.isNotEmpty) {
      _callStack.removeLast();
    }
  }

  /// Get execution state at a specific step
  ExecutionStep? getStepAt(int step) {
    if (step < 0 || step >= _steps.length) return null;
    return _steps[step];
  }

  /// Get current execution state
  ExecutionStep? getCurrentStep() {
    if (_steps.isEmpty) return null;
    return _steps[_currentStep];
  }

  /// Navigate to next step
  ExecutionStep? nextStep() {
    if (_currentStep < _steps.length - 1) {
      _currentStep++;
      return _steps[_currentStep];
    }
    return null;
  }

  /// Navigate to previous step
  ExecutionStep? previousStep() {
    if (_currentStep > 0) {
      _currentStep--;
      return _steps[_currentStep];
    }
    return null;
  }

  /// Reset to beginning
  void reset() {
    _currentStep = 0;
  }

  /// Jump to specific step
  ExecutionStep? jumpToStep(int step) {
    if (step < 0 || step >= _steps.length) return null;
    _currentStep = step;
    return _steps[step];
  }
}
