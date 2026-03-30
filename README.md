# Dart Code Visualizer 🎯

A beautiful, production-ready interactive visualization tool for understanding Dart execution flow, event loop behavior, and asynchronous programming concepts.

![Dart Version](https://img.shields.io/badge/Dart-3.11+-blue)
![Flutter Version](https://img.shields.io/badge/Flutter-3.41+-blue)
![Platform](https://img.shields.io/badge/Platform-Web%20%7C%20Desktop-lightgrey)

## ✨ Features

### Core Visualization
- **Step-by-Step Execution**: Watch your Dart code execute line by line with detailed animations
- **Call Stack Visualization**: Real-time tracking of function calls and returns
- **Event Loop Display**: Visual representation of microtask and event queues
- **Memory Heap View**: See objects being created and managed in heap memory
- **Variable Inspector**: Track variable values and state changes over time

### Debugger Controls
- **Play/Pause**: Control execution flow at your own pace
- **Step Through**: Navigate forward and backward through execution steps
- **Step Into/Over/Out**: Advanced debugging controls (simulated)
- **Breakpoints**: Set breakpoints by clicking on line numbers
- **Speed Control**: Adjust playback speed from 0.5x to 2x
- **Timeline Slider**: Scrub through execution history with time-travel debugging

### Learning Mode
- **Inline Explanations**: Understand what's happening at each step
- **Concept Hints**: Click to get detailed explanations of Dart concepts
- **Scope Highlighting**: See which scope is active during execution
- **Type Information**: Visual indicators for different data types

### Code Editor
- **Syntax Highlighting**: Beautiful code highlighting with dark theme
- **Line Numbers**: Easy navigation with line number gutter
- **Code Templates**: Pre-loaded examples for common patterns
- **Format & Clear**: Built-in code formatting tools

### Export & Sharing
- **Shareable Links**: Generate URLs with code and execution state
- **GIF Export**: Create animated GIFs of execution (planned)
- **Video Recording**: Record execution as MP4 video (planned)
- **JSON Export**: Download execution data for analysis

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.41 or higher
- Dart SDK 3.11 or higher
- A modern web browser (Chrome, Firefox, Edge, Safari)

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd dart_code_visualizer
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the application:
```bash
# For web
flutter run -d chrome

# For desktop
flutter run -d linux   # or macos/windows
```

4. Build for production:
```bash
# Web build
flutter build web --release

# The built files will be in build/web/
```

## 📖 Usage

### Basic Execution
1. Select a code template from the dropdown or paste your own Dart code
2. Click the **Run** button to start execution
3. Use the playback controls to navigate through steps
4. Observe the call stack, event loop, and memory panels

### Setting Breakpoints
- Click on any line number in the code editor to toggle a breakpoint
- Red dots indicate active breakpoints
- Execution will pause at breakpoints during playback

### Learning Mode
- Toggle Learning Mode in the right panel or debugger controls
- Click on concepts to see detailed explanations
- Hover over variables to see type information

### Example Code Patterns

#### Basic Variables
```dart
void main() {
  int number = 42;
  String text = 'The answer is $number';
  print(text);
}
```

#### Async/Await
```dart
Future<void> main() async {
  print('Starting...');
  await Future.delayed(Duration(seconds: 1));
  print('After delay');
  
  final result = await fetchData();
  print('Result: $result');
}

Future<String> fetchData() async {
  await Future.delayed(Duration(milliseconds: 500));
  return 'Data loaded';
}
```

#### Futures and Microtasks
```dart
void main() {
  print('Main started');
  
  Future.microtask(() {
    print('Microtask 1');
  });
  
  Future(() {
    print('Event 1');
  });
  
  print('Main ending');
}
```

## 🏗️ Architecture

### Project Structure
```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   └── execution_models.dart # Execution state, variables, etc.
├── providers/                # State management
│   └── visualization_provider.dart
├── services/                 # Business logic
│   └── dart_execution_engine.dart
├── widgets/                  # UI components
│   ├── main_layout.dart
│   ├── code_editor_panel.dart
│   ├── visualization_panel.dart
│   ├── debugger_controls.dart
│   ├── call_stack_widget.dart
│   ├── event_loop_widget.dart
│   ├── memory_view_widget.dart
│   └── variables_panel.dart
└── utils/                    # Utilities and constants
    └── theme_constants.dart
```

### Key Components

#### DartExecutionEngine
Simulates Dart code execution by parsing code and generating step-by-step visualization data. It tracks:
- Variable declarations and modifications
- Function calls and returns
- Event loop task scheduling
- Heap object creation

#### VisualizationProvider
Manages application state using Provider pattern:
- Code input and parsing status
- Current execution step
- Playback state and speed
- Panel visibility
- Learning mode toggle

#### Visualization Widgets
Each widget displays a specific aspect of execution:
- **CallStackWidget**: Shows active function calls
- **EventLoopWidget**: Displays microtask and event queues
- **MemoryViewWidget**: Visualizes heap objects
- **VariablesPanel**: Lists all variables in scope

## 🎨 Design System

### Color Palette
- **Primary**: Indigo (#6366F1)
- **Secondary**: Purple (#8B5CF6)
- **Accent**: Cyan (#06B6D4)
- **Success**: Emerald (#10B981)
- **Warning**: Amber (#F59E0B)
- **Error**: Red (#EF4444)

### Dark Theme
The application uses a carefully crafted dark theme optimized for long coding sessions:
- Deep blue-gray backgrounds
- High contrast text
- Subtle gradients and borders
- Smooth animations

## 🔮 Future Enhancements

### Planned Features
- [ ] Full AST-based execution tracing
- [ ] Stream visualization timeline
- [ ] Isolate message passing visualization
- [ ] Performance profiling integration
- [ ] Custom theme support
- [ ] Plugin system for extensions
- [ ] Collaborative debugging
- [ ] Integration with Dart DevTools

### Export Improvements
- [ ] Actual GIF generation (currently placeholder)
- [ ] Video recording with audio narration
- [ ] PDF report generation
- [ ] Interactive HTML export

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Dart team for the analyzer package
- The open-source community for various packages used

## 📧 Contact

For questions or feedback, please open an issue on the repository.

---

Built with ❤️ using Flutter & Dart
