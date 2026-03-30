import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/execution_models.dart';
import '../providers/visualization_provider.dart';
import '../utils/theme_constants.dart';
import 'call_stack_widget.dart';
import 'event_loop_widget.dart';
import 'memory_view_widget.dart';
import 'variables_panel.dart';

class VisualizationPanel extends StatelessWidget {
  const VisualizationPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<VisualizationProvider>(
      builder: (context, provider, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Execution info header
              _buildExecutionHeader(provider),
              
              const SizedBox(height: 16),
              
              // Main visualization grid
              if (provider.currentStep != null) ...[
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth > 600) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Left column - Call Stack & Event Loop
                          Expanded(
                            flex: 2,
                            child: Column(
                              children: [
                                if (provider.showCallStack) ...[
                                  CallStackWidget(callStack: provider.currentStep!.callStack),
                                  const SizedBox(height: 16),
                                ],
                                if (provider.showEventLoop)
                                  EventLoopWidget(
                                    microtaskQueue: provider.currentStep!.microtaskQueue,
                                    eventQueue: provider.currentStep!.eventQueue,
                                  ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(width: 16),
                          
                          // Right column - Memory & Variables
                          Expanded(
                            flex: 1,
                            child: Column(
                              children: [
                                if (provider.showMemory) ...[
                                  MemoryViewWidget(heap: provider.currentStep!.heap),
                                  const SizedBox(height: 16),
                                ],
                                if (provider.showVariables)
                                  VariablesPanel(variables: provider.currentStep!.allVariables),
                              ],
                            ),
                          ),
                        ],
                      );
                    } else {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Top part - Call Stack & Event Loop
                          if (provider.showCallStack) ...[
                            CallStackWidget(callStack: provider.currentStep!.callStack),
                            const SizedBox(height: 16),
                          ],
                          if (provider.showEventLoop) ...[
                            EventLoopWidget(
                              microtaskQueue: provider.currentStep!.microtaskQueue,
                              eventQueue: provider.currentStep!.eventQueue,
                            ),
                            const SizedBox(height: 16),
                          ],
                          
                          // Bottom part - Memory & Variables
                          if (provider.showMemory) ...[
                            MemoryViewWidget(heap: provider.currentStep!.heap),
                            const SizedBox(height: 16),
                          ],
                          if (provider.showVariables)
                            VariablesPanel(variables: provider.currentStep!.allVariables),
                        ],
                      );
                    }
                  },
                ),
                
                const SizedBox(height: 16),
                
                // Explanation box
                _buildExplanationBox(provider),
              ] else ...[
                // Empty state
                _buildEmptyState(),
              ],
            ],
          ),
        );
      },
    );
  }
  
  Widget _buildExecutionHeader(VisualizationProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ThemeConstants.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ThemeConstants.borderColor),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // If screen is wide enough, use horizontal layout
          if (constraints.maxWidth > 300) {
            return Row(
              children: [
                Icon(
                  provider.currentStep != null 
                    ? Icons.info_outline 
                    : Icons.play_circle_outline,
                  color: provider.currentStep != null 
                    ? ThemeConstants.primaryColor 
                    : ThemeConstants.textColor.withValues(alpha: 0.5),
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        provider.currentStep != null 
                          ? 'Step ${provider.currentStepIndex + 1} / ${provider.totalSteps}'
                          : 'Ready to Execute',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: ThemeConstants.textColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        provider.currentStep?.action ?? 'Load code and click Run to start',
                        style: TextStyle(
                          fontSize: 13,
                          color: ThemeConstants.textColor.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Status badge
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 120),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getStatusColor(provider).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _getStatusColor(provider)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _getStatusColor(provider),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _getStatusText(provider),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _getStatusColor(provider),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          } else {
            // For narrow screens, stack elements vertically
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      provider.currentStep != null 
                        ? Icons.info_outline 
                        : Icons.play_circle_outline,
                      color: provider.currentStep != null 
                        ? ThemeConstants.primaryColor 
                        : ThemeConstants.textColor.withValues(alpha: 0.5),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        provider.currentStep != null 
                          ? 'Step ${provider.currentStepIndex + 1}/${provider.totalSteps}'
                          : 'Ready',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: ThemeConstants.textColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    // Status badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getStatusColor(provider).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _getStatusColor(provider)),
                      ),
                      child: Text(
                        _getStatusText(provider),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: _getStatusColor(provider),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  provider.currentStep?.action ?? 'Load code and click Run',
                  style: TextStyle(
                    fontSize: 12,
                    color: ThemeConstants.textColor.withValues(alpha: 0.7),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            );
          }
        },
      ),
    );
  }
  
  Color _getStatusColor(VisualizationProvider provider) {
    if (provider.isExecuting) return ThemeConstants.warningColor;
    switch (provider.currentStep?.status) {
      case ExecutionStatus.error:
        return ThemeConstants.errorColor;
      case ExecutionStatus.completed:
        return ThemeConstants.successColor;
      default:
        return ThemeConstants.primaryColor;
    }
  }
  
  String _getStatusText(VisualizationProvider provider) {
    if (provider.isExecuting) return 'Running';
    switch (provider.currentStep?.status) {
      case ExecutionStatus.error:
        return 'Error';
      case ExecutionStatus.completed:
        return 'Complete';
      default:
        return 'Paused';
    }
  }
  
  Widget _buildExplanationBox(VisualizationProvider provider) {
    final step = provider.currentStep;
    if (step == null) return const SizedBox.shrink();
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ThemeConstants.primaryColor.withValues(alpha: 0.1),
            ThemeConstants.secondaryColor.withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ThemeConstants.primaryColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lightbulb_outline,
                    color: ThemeConstants.primaryColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'What\'s Happening',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: ThemeConstants.textColor,
                    ),
                  ),
                ],
              ),
              if (provider.learningModeEnabled)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: ThemeConstants.primaryColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Learning Mode',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            step.explanation,
            style: TextStyle(
              fontSize: 14,
              height: 1.6,
              color: ThemeConstants.textColor.withValues(alpha: 0.9),
            ),
          ),
          
          if (provider.learningModeEnabled && step.action.isNotEmpty) ...[
            const SizedBox(height: 16),
            Divider(color: ThemeConstants.borderColor),
            const SizedBox(height: 12),
            
            Text(
              'Concept: ${step.action}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: ThemeConstants.primaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _getConceptExplanation(step.action),
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: ThemeConstants.textColor.withValues(alpha: 0.8),
              ),
            ),
          ],
        ],
      ),
    );
  }
  
  String _getConceptExplanation(String concept) {
    final explanations = {
      'Enter main()': 'The main() function is the entry point of every Dart program. Execution always starts here.',
      'Declare Variable': 'Variables store data that can be used later. Dart is type-safe, meaning each variable has a specific type.',
      'Assignment': 'The assignment operator (=) stores a value in a variable. The right side is evaluated first, then stored.',
      'Call Method': 'When you call a method, a new frame is added to the call stack. After execution, it\'s removed.',
      'Await': 'Async/await allows writing asynchronous code that looks synchronous. The event loop continues processing other tasks.',
      'Schedule Future': 'Futures represent values that will be available later. They\'re added to the microtask queue.',
      'Print Output': 'print() writes to the standard output (console). In Flutter, this appears in the debug console.',
      'Create Object': 'Objects are created on the heap. Variables hold references to these objects, not the objects themselves.',
      'Return': 'The return statement exits a function, optionally providing a value to the caller.',
    };
    
    return explanations[concept] ?? 'This is a fundamental Dart programming concept.';
  }
  
  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: ThemeConstants.cardBackground.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ThemeConstants.borderColor,
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.animation,
            size: 64,
            color: ThemeConstants.textColor.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 24),
          Text(
            'No Execution Data',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: ThemeConstants.textColor.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Paste your Dart code and click Run to see the visualization',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: ThemeConstants.textColor.withValues(alpha: 0.4),
            ),
          ),
        ],
      ),
    );
  }
}
