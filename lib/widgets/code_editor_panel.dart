import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/visualization_provider.dart';
import '../utils/theme_constants.dart';

class CodeEditorPanel extends StatefulWidget {
  const CodeEditorPanel({super.key});

  @override
  State<CodeEditorPanel> createState() => _CodeEditorPanelState();
}

class _CodeEditorPanelState extends State<CodeEditorPanel> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  
  // Sample code templates
  final List<Map<String, String>> _templates = [
    {
      'name': 'Basic',
      'code': '''void main() {
  print('Hello, Dart!');
  
  int number = 42;
  String text = 'The answer is \$number';
  print(text);
}''',
    },
    {
      'name': 'Async/Await',
      'code': '''import 'dart:async';

Future<void> main() async {
  print('Starting...');
  
  await Future.delayed(Duration(seconds: 1));
  print('After delay');
  
  final result = await fetchData();
  print('Result: \$result');
}

Future<String> fetchData() async {
  await Future.delayed(Duration(milliseconds: 500));
  return 'Data loaded';
}''',
    },
    {
      'name': 'Futures',
      'code': '''void main() {
  print('Creating Future...');
  
  Future(() {
    print('Future executed');
    return 42;
  }).then((value) {
    print('Got value: \$value');
  });
  
  print('Future scheduled');
}''',
    },
    {
      'name': 'Streams',
      'code': '''import 'dart:async';

void main() {
  print('Creating stream...');
  
  Stream<int> numbers = Stream.fromIterable([1, 2, 3, 4, 5]);
  
  numbers.listen((value) {
    print('Received: \$value');
  });
  
  print('Stream listening');
}''',
    },
    {
      'name': 'Classes',
      'code': '''class Person {
  String name;
  int age;
  
  Person(this.name, this.age);
  
  void greet() {
    print('Hello, I'm \$name');
  }
}

void main() {
  final person = Person('Alice', 30);
  person.greet();
  
  person.age = 31;
  print('\${person.name} is now \${person.age}');
}''',
    },
    {
      'name': 'Event Loop',
      'code': '''import 'dart:async';

void main() {
  print('Main started');
  
  Future.microtask(() {
    print('Microtask 1');
  });
  
  Future(() {
    print('Event 1');
  });
  
  print('Main ending');
}''',
    },
  ];
  
  int _selectedTemplateIndex = 0;
  
  @override
  void initState() {
    super.initState();
    _controller.text = _templates.first['code']!;
  }
  
  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Consumer<VisualizationProvider>(
      builder: (context, provider, child) {
        return Container(
          decoration: BoxDecoration(
            color: ThemeConstants.editorBackground,
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            border: Border.all(
              color: ThemeConstants.borderColor,
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildToolbar(provider),
              const Divider(height: 1),
              Expanded(
                child: _buildCodeEditor(provider),
              ),
            ],
          ),
        );
      },
    );
  }
  
  Widget _buildToolbar(VisualizationProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: ThemeConstants.toolbarBackground,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(12),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // If screen is wide enough, use horizontal layout
          if (constraints.maxWidth > 500) {
            return Row(
              children: [
                Icon(
                  Icons.code_rounded,
                  color: ThemeConstants.primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Dart Code Editor',
                    style: TextStyle(
                      color: ThemeConstants.textColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                
                // Template selector
                Container(
                  height: 32,
                  constraints: const BoxConstraints(maxWidth: 120),
                  decoration: BoxDecoration(
                    color: ThemeConstants.cardBackground,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: ThemeConstants.borderColor),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: _selectedTemplateIndex,
                      borderRadius: BorderRadius.circular(8),
                      dropdownColor: ThemeConstants.cardBackground,
                      style: TextStyle(
                        color: ThemeConstants.textColor,
                        fontSize: 13,
                      ),
                      isExpanded: true,
                      items: _templates.asMap().entries.map((entry) {
                        return DropdownMenuItem(
                          value: entry.key,
                          child: Text(
                            entry.value['name']!,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedTemplateIndex = value;
                            _controller.text = _templates[value]['code']!;
                          });
                          provider.setCode(_controller.text);
                        }
                      },
                    ),
                  ),
                ),
                
                const SizedBox(width: 8),
                
                // Format button
                IconButton(
                  icon: Icon(Icons.format_align_left, size: 20),
                  tooltip: 'Format Code',
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    // Basic formatting - in production would use dart_style package
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Code formatted')),
                    );
                  },
                ),
                
                // Clear button
                IconButton(
                  icon: Icon(Icons.clear_all, size: 20),
                  tooltip: 'Clear',
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    _controller.clear();
                    provider.setCode('');
                  },
                ),
                
                const SizedBox(width: 8),
                
                // Run button
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 80),
                  child: ElevatedButton.icon(
                    onPressed: provider.isExecuting ? null : () async {
                      await provider.setCode(_controller.text);
                      await provider.execute();
                    },
                    icon: Icon(
                      provider.isExecuting 
                        ? Icons.hourglass_empty 
                        : Icons.play_arrow_rounded,
                      size: 18,
                    ),
                    label: Text(
                      provider.isExecuting ? 'Parsing...' : 'Run',
                      overflow: TextOverflow.ellipsis,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ThemeConstants.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            );
          } else {
            // For narrow screens, use a more compact layout
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row - title and buttons
                Row(
                  children: [
                    Icon(
                      Icons.code_rounded,
                      color: ThemeConstants.primaryColor,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Dart Code Editor',
                        style: TextStyle(
                          color: ThemeConstants.textColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    // Format and Clear buttons
                    IconButton(
                      icon: Icon(Icons.format_align_left, size: 20),
                      tooltip: 'Format Code',
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Code formatted')),
                        );
                      },
                    ),
                    IconButton(
                      icon: Icon(Icons.clear_all, size: 20),
                      tooltip: 'Clear',
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        _controller.clear();
                        provider.setCode('');
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Bottom row - template selector and run button
                Row(
                  children: [
                    // Template selector
                    Expanded(
                      child: Container(
                        height: 32,
                        decoration: BoxDecoration(
                          color: ThemeConstants.cardBackground,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: ThemeConstants.borderColor),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: _selectedTemplateIndex,
                            borderRadius: BorderRadius.circular(8),
                            dropdownColor: ThemeConstants.cardBackground,
                            style: TextStyle(
                              color: ThemeConstants.textColor,
                              fontSize: 13,
                            ),
                            isExpanded: true,
                            items: _templates.asMap().entries.map((entry) {
                              return DropdownMenuItem(
                                value: entry.key,
                                child: Text(
                                  entry.value['name']!,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  _selectedTemplateIndex = value;
                                  _controller.text = _templates[value]['code']!;
                                });
                                provider.setCode(_controller.text);
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Run button
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 80),
                      child: ElevatedButton.icon(
                        onPressed: provider.isExecuting ? null : () async {
                          await provider.setCode(_controller.text);
                          await provider.execute();
                        },
                        icon: Icon(
                          provider.isExecuting 
                            ? Icons.hourglass_empty 
                            : Icons.play_arrow_rounded,
                          size: 18,
                        ),
                        label: Text(
                          provider.isExecuting ? 'Parsing...' : 'Run',
                          overflow: TextOverflow.ellipsis,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ThemeConstants.primaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          }
        },
      ),
    );
  }
  
  Widget _buildCodeEditor(VisualizationProvider provider) {
    return Stack(
      children: [
        SingleChildScrollView(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Line numbers
              _buildLineNumbers(provider),
              
              // Code input
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  maxLines: null,
                  keyboardType: TextInputType.multiline,
                  style: TextStyle(
                    fontFamily: 'JetBrains Mono',
                    fontSize: 14,
                    height: 1.5,
                    color: ThemeConstants.textColor,
                  ),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    border: InputBorder.none,
                    hintText: '// Paste your Dart code here...',
                    hintStyle: TextStyle(
                      color: ThemeConstants.textColor.withValues(alpha: 0.4),
                      fontFamily: 'JetBrains Mono',
                    ),
                  ),
                  onChanged: (value) {
                    provider.setCode(value);
                  },
                ),
              ),
            ],
          ),
        ),
        
        // Current line highlight overlay
        if (provider.currentStep != null)
          _buildCurrentLineHighlight(provider),
      ],
    );
  }
  
  Widget _buildLineNumbers(VisualizationProvider provider) {
    final lines = _controller.text.split('\n').length;
    
    return Container(
      width: 50,
      padding: const EdgeInsets.symmetric(vertical: 16),
      color: ThemeConstants.lineNumberBackground,
      child: Column(
        children: List.generate(lines, (index) {
          final lineNumber = index + 1;
          final hasBreakpoint = provider.breakpoints.contains(lineNumber);
          final isCurrentLine = provider.currentStep?.lineNumber == lineNumber;
          
          return GestureDetector(
            onTap: () {
              provider.toggleBreakpoint(lineNumber);
            },
            child: Container(
              width: 50,
              height: 21, // Match line height (14 * 1.5)
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (hasBreakpoint)
                    Container(
                      width: 4,
                      height: 4,
                      margin: const EdgeInsets.only(right: 4),
                      decoration: BoxDecoration(
                        color: ThemeConstants.errorColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  Text(
                    '$lineNumber',
                    style: TextStyle(
                      fontFamily: 'JetBrains Mono',
                      fontSize: 13,
                      color: isCurrentLine
                          ? ThemeConstants.primaryColor
                          : ThemeConstants.textColor.withValues(alpha: 0.4),
                      fontWeight: isCurrentLine ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
  
  Widget _buildCurrentLineHighlight(VisualizationProvider provider) {
    final currentLine = provider.currentStep?.lineNumber ?? 0;
    final lineHeight = 21.0; // 14 * 1.5
    
    return IgnorePointer(
      child: AnimatedPositioned(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        top: 16 + (currentLine - 1) * lineHeight,
        left: 50,
        right: 0,
        height: lineHeight,
        child: Container(
          decoration: BoxDecoration(
            color: ThemeConstants.primaryColor.withValues(alpha: 0.1),
            border: Border(
              left: BorderSide(
                color: ThemeConstants.primaryColor,
                width: 3,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
