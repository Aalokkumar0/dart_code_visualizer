import 'package:flutter/foundation.dart';
import '../models/execution_models.dart';
import '../services/dart_execution_engine.dart';

enum PlaybackState { stopped, playing, paused }

class VisualizationProvider extends ChangeNotifier {
  final DartExecutionEngine _engine = DartExecutionEngine();
  
  String _code = '';
  bool _isParsed = false;
  bool _isExecuting = false;
  PlaybackState _playbackState = PlaybackState.stopped;
  double _playbackSpeed = 1.0;
  int _currentStepIndex = 0;
  
  // Learning mode
  bool _learningModeEnabled = false;
  String? _selectedConcept;
  
  // Breakpoints
  final Set<int> _breakpoints = {};
  
  // Visible panels
  bool _showCallStack = true;
  bool _showEventLoop = true;
  bool _showMemory = true;
  bool _showVariables = true;
  bool _showTimeline = true;
  
  String get code => _code;
  bool get isParsed => _isParsed;
  bool get isExecuting => _isExecuting;
  PlaybackState get playbackState => _playbackState;
  double get playbackSpeed => _playbackSpeed;
  int get currentStepIndex => _currentStepIndex;
  int get totalSteps => _engine.steps.length;
  bool get learningModeEnabled => _learningModeEnabled;
  String? get selectedConcept => _selectedConcept;
  Set<int> get breakpoints => _breakpoints;
  bool get showCallStack => _showCallStack;
  bool get showEventLoop => _showEventLoop;
  bool get showMemory => _showMemory;
  bool get showVariables => _showVariables;
  bool get showTimeline => _showTimeline;
  
  ExecutionStep? get currentStep {
    if (_engine.steps.isEmpty) return null;
    return _engine.getStepAt(_currentStepIndex);
  }
  
  List<ExecutionStep> get steps => _engine.steps;
  
  /// Set the code to visualize
  Future<void> setCode(String code) async {
    _code = code;
    _isParsed = false;
    _isExecuting = false;
    _playbackState = PlaybackState.stopped;
    _currentStepIndex = 0;
    notifyListeners();
    
    _isParsed = await _engine.parseCode(code);
    notifyListeners();
  }
  
  /// Execute the code and generate visualization steps
  Future<void> execute() async {
    if (!_isParsed) return;
    
    _isExecuting = true;
    _playbackState = PlaybackState.stopped;
    _currentStepIndex = 0;
    notifyListeners();
    
    await _engine.execute();
    
    _isExecuting = false;
    _playbackState = PlaybackState.paused;
    notifyListeners();
  }
  
  /// Navigation controls
  void nextStep() {
    if (_currentStepIndex < _engine.steps.length - 1) {
      _currentStepIndex++;
      _checkBreakpoint();
      notifyListeners();
    } else {
      stop();
    }
  }
  
  void previousStep() {
    if (_currentStepIndex > 0) {
      _currentStepIndex--;
      notifyListeners();
    }
  }
  
  void jumpToStep(int step) {
    if (step >= 0 && step < _engine.steps.length) {
      _currentStepIndex = step;
      notifyListeners();
    }
  }
  
  void goToStart() {
    _currentStepIndex = 0;
    notifyListeners();
  }
  
  void goToEnd() {
    _currentStepIndex = _engine.steps.length - 1;
    notifyListeners();
  }
  
  /// Playback controls
  void play() {
    if (_engine.steps.isEmpty) return;
    _playbackState = PlaybackState.playing;
    notifyListeners();
    
    // Auto-advance through steps
    _autoAdvance();
  }
  
  void pause() {
    _playbackState = PlaybackState.paused;
    notifyListeners();
  }
  
  void stop() {
    _playbackState = PlaybackState.stopped;
    _currentStepIndex = 0;
    notifyListeners();
  }
  
  void replay() {
    _currentStepIndex = 0;
    _playbackState = PlaybackState.paused;
    notifyListeners();
  }
  
  void _autoAdvance() async {
    while (_playbackState == PlaybackState.playing && 
           _currentStepIndex < _engine.steps.length - 1) {
      await Future.delayed(_getPlaybackDelay());
      if (_playbackState == PlaybackState.playing) {
        nextStep();
      }
    }
    
    if (_playbackState == PlaybackState.playing) {
      _playbackState = PlaybackState.paused;
      notifyListeners();
    }
  }
  
  Duration _getPlaybackDelay() {
    final baseDelay = Duration(milliseconds: 1000);
    return Duration(milliseconds: (baseDelay.inMilliseconds / _playbackSpeed).round());
  }
  
  void setPlaybackSpeed(double speed) {
    _playbackSpeed = speed.clamp(0.25, 4.0);
    notifyListeners();
  }
  
  /// Breakpoint controls
  void toggleBreakpoint(int lineNumber) {
    if (_breakpoints.contains(lineNumber)) {
      _breakpoints.remove(lineNumber);
    } else {
      _breakpoints.add(lineNumber);
    }
    notifyListeners();
  }
  
  void clearAllBreakpoints() {
    _breakpoints.clear();
    notifyListeners();
  }
  
  void _checkBreakpoint() {
    final currentLine = currentStep?.lineNumber ?? 0;
    if (_breakpoints.contains(currentLine) && _playbackState == PlaybackState.playing) {
      pause();
    }
  }
  
  /// Learning mode
  void toggleLearningMode() {
    _learningModeEnabled = !_learningModeEnabled;
    notifyListeners();
  }
  
  void selectConcept(String concept) {
    _selectedConcept = concept;
    notifyListeners();
  }
  
  void clearSelectedConcept() {
    _selectedConcept = null;
    notifyListeners();
  }
  
  /// Panel visibility
  void togglePanel(String panel) {
    switch (panel) {
      case 'callstack':
        _showCallStack = !_showCallStack;
        break;
      case 'eventloop':
        _showEventLoop = !_showEventLoop;
        break;
      case 'memory':
        _showMemory = !_showMemory;
        break;
      case 'variables':
        _showVariables = !_showVariables;
        break;
      case 'timeline':
        _showTimeline = !_showTimeline;
        break;
    }
    notifyListeners();
  }
  
  /// Step into (would require more detailed AST traversal)
  void stepInto() {
    nextStep();
    // In full implementation, this would dive deeper into function calls
  }
  
  /// Step over (execute current line without entering functions)
  void stepOver() {
    nextStep();
    // In full implementation, this would skip over function internals
  }
  
  /// Step out (complete current function and return)
  void stepOut() {
    // In full implementation, this would jump to end of current function
    nextStep();
  }
  
  /// Export functionality helpers
  String getExecutionSummary() {
    final summary = StringBuffer();
    summary.writeln('Dart Code Visualization Summary');
    summary.writeln('=' * 40);
    summary.writeln('Total Steps: ${_engine.steps.length}');
    summary.writeln('Code Length: ${_code.length} characters');
    summary.writeln('');
    
    for (var step in _engine.steps) {
      summary.writeln('Step ${step.stepNumber}: ${step.action}');
      summary.writeln('  Line: ${step.lineNumber}');
      summary.writeln('  ${step.explanation}');
      summary.writeln('');
    }
    
    return summary.toString();
  }
  
  Map<String, dynamic> exportToJson() {
    return {
      'code': _code,
      'totalSteps': _engine.steps.length,
      'steps': _engine.steps.map((step) => {
        'stepNumber': step.stepNumber,
        'lineNumber': step.lineNumber,
        'code': step.code,
        'action': step.action,
        'explanation': step.explanation,
        'status': step.status.toString(),
      }).toList(),
      'timestamp': DateTime.now().toIso8601String(),
    };
  }
}
