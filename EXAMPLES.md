# Example Code Snippets for Dart Code Visualizer

Try these code examples in the visualizer to see different Dart concepts in action!

## 1. Basic Variables and Types

See how variables are declared and stored in memory.

```dart
void main() {
  int age = 25;
  String name = 'Alice';
  double height = 1.75;
  bool isStudent = true;
  
  print('Name: $name');
  print('Age: $age');
  print('Height: $height');
  print('Student: $isStudent');
}
```

**What you'll see:**
- Variables being created in the Variables panel
- Type indicators (orange for numbers, green for strings, blue for booleans)
- Print statements showing output
- Call stack with main() function

---

## 2. Event Loop Fundamentals

Understand the order of execution with Futures and microtasks.

```dart
import 'dart:async';

void main() {
  print('Main started');
  
  Future.microtask(() {
    print('Microtask 1');
  });
  
  Future(() {
    print('Future 1');
  });
  
  print('Main ending');
}
```

**What you'll see:**
- Synchronous code executes first (Main started, Main ending)
- Microtasks execute before regular events
- Event loop queue visualization
- Clear demonstration of Dart's event loop priority

---

## 3. Async/Await Pattern

Visualize asynchronous operations step by step.

```dart
Future<void> main() async {
  print('Starting...');
  
  await Future.delayed(Duration(seconds: 1));
  print('After delay');
  
  final result = await fetchData();
  print('Result: $result');
  
  print('Done!');
}

Future<String> fetchData() async {
  print('Fetching data...');
  await Future.delayed(Duration(milliseconds: 500));
  return 'Data loaded';
}
```

**What you'll see:**
- Await pauses execution
- Function calls added to call stack
- Microtasks scheduled for delayed futures
- Step-through async flow

---

## 4. Class and Object Creation

See how objects are created on the heap.

```dart
class Person {
  String name;
  int age;
  
  Person(this.name, this.age);
  
  void greet() {
    print('Hello, I\'m $name');
  }
  
  void haveBirthday() {
    age = age + 1;
    print('$name is now $age years old');
  }
}

void main() {
  final person = Person('Alice', 30);
  person.greet();
  
  person.haveBirthday();
  person.haveBirthday();
  
  print('Final age: ${person.age}');
}
```

**What you'll see:**
- Objects created on the heap
- Properties displayed in Memory view
- Method calls in call stack
- Variable mutations tracked

---

## 5. Complex Event Loop

Advanced example showing multiple task types.

```dart
import 'dart:async';

void main() {
  print('A - Start');
  
  Timer(Duration(milliseconds: 100), () {
    print('B - Timer');
  });
  
  Future.microtask(() {
    print('C - Microtask 1');
  });
  
  Future(() {
    print('D - Future 1');
  }).then((_) {
    print('E - Then 1');
  });
  
  Future.microtask(() {
    print('F - Microtask 2');
  });
  
  print('G - End');
}
```

**What you'll see:**
- Execution order: A → G → C → F → D → E → B
- Different task types color-coded
- Queue management in real-time
- Timer vs Future vs Microtask priorities

---

## 6. Stream Processing

Visualize stream events over time.

```dart
import 'dart:async';

void main() {
  print('Creating stream...');
  
  Stream<int> numbers = Stream.fromIterable([1, 2, 3, 4, 5]);
  
  numbers.listen((value) {
    print('Received: $value');
  });
  
  print('Stream listening');
}
```

**What you'll see:**
- Stream creation
- Event scheduling for each value
- Callback execution for each emission
- Asynchronous event processing

---

## 7. Nested Function Calls

Deep call stack visualization.

```dart
void main() {
  print('Main starting');
  
  final result = calculate(5, 3);
  print('Result: $result');
  
  print('Main ending');
}

int calculate(int a, int b) {
  print('Calculating...');
  final sum = add(a, b);
  final product = multiply(a, b);
  return sum + product;
}

int add(int a, int b) {
  print('Adding $a + $b');
  return a + b;
}

int multiply(int a, int b) {
  print('Multiplying $a × $b');
  return a * b;
}
```

**What you'll see:**
- Call stack growing and shrinking
- Parameters passed between functions
- Return values propagating up
- Stack frame details

---

## 8. Variable Scope and Closures

Understanding scope levels.

```dart
var globalVar = 'I am global';

void main() {
  var localVar = 'I am local';
  
  void innerFunction() {
    var innerVar = 'I am inner';
    print(globalVar);
    print(localVar);
    print(innerVar);
  }
  
  innerFunction();
  print(localVar);
}
```

**What you'll see:**
- Global scope variables
- Local scope variables
- Closure capturing outer variables
- Scope depth visualization

---

## Tips for Best Experience

1. **Start Simple**: Begin with basic examples to understand the visualization
2. **Use Learning Mode**: Enable it for detailed explanations
3. **Set Breakpoints**: Click line numbers to pause at key points
4. **Adjust Speed**: Slow down for complex code, speed up for simple code
5. **Watch Variables**: Keep an eye on the Variables panel during execution
6. **Compare Queues**: Notice microtask vs event queue differences
7. **Step Carefully**: Use step into/over/out to explore function calls

---

## Creating Your Own Examples

You can paste any valid Dart code and see it visualized! Try:

- Code from your Flutter projects
- Algorithm implementations
- Design pattern examples
- Interview coding challenges
- Homework assignments

The visualizer will parse and step through your code, showing you exactly what's happening at each stage of execution.

Happy learning! 🎯
