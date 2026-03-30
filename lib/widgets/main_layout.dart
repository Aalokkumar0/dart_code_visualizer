import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/visualization_provider.dart';
import '../utils/theme_constants.dart';
import 'code_editor_panel.dart';
import 'visualization_panel.dart';
import 'debugger_controls.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> with SingleTickerProviderStateMixin {
  bool _isLeftPanelCollapsed = false;
  bool _isRightPanelCollapsed = false;
  
  final double _minPanelWidth = 200.0;
  final double _maxPanelWidth = 800.0;
  late double _leftPanelWidth;
  late double _rightPanelWidth;
  
  @override
  void initState() {
    super.initState();
    _leftPanelWidth = _minPanelWidth;
    _rightPanelWidth = _minPanelWidth;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<VisualizationProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          backgroundColor: ThemeConstants.background,
          body: Column(
            children: [
              // App header
              _buildAppHeader(provider),
              
              // Main content area
              Expanded(
                child: Row(
                  children: [
                    // Left panel - Code Editor
                    AnimatedContainer(
                      duration: ThemeConstants.fastAnimation,
                      width: _isLeftPanelCollapsed ? 60 : _leftPanelWidth,
                      decoration: BoxDecoration(
                        border: Border(
                          right: BorderSide(
                            color: ThemeConstants.borderColor,
                            width: 1,
                          ),
                        ),
                      ),
                      child: _isLeftPanelCollapsed
                          ? _buildCollapsedPanelButton(
                              icon: Icons.code_rounded,
                              label: 'Code',
                              onTap: () => setState(() => _isLeftPanelCollapsed = false),
                            )
                          : _buildResizablePanel(
                              child: const CodeEditorPanel(),
                              onResize: (width) => setState(() => _leftPanelWidth = width),
                              minWidth: _minPanelWidth,
                              maxWidth: _maxPanelWidth,
                              canCollapse: true,
                              onCollapse: () => setState(() => _isLeftPanelCollapsed = true),
                            ),
                    ),
                    
                    // Center panel - Visualization
                    Expanded(
                      child: Column(
                        children: [
                          // Visualization area
                          Expanded(
                            child: Container(
                              color: ThemeConstants.background,
                              child: const VisualizationPanel(),
                            ),
                          ),
                          
                          // Debugger controls at bottom
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: ThemeConstants.background,
                              border: Border(
                                top: BorderSide(color: ThemeConstants.borderColor),
                              ),
                            ),
                            child: const DebuggerControls(),
                          ),
                        ],
                      ),
                    ),
                    
                    // Right panel - Inspector & Settings
                    AnimatedContainer(
                      duration: ThemeConstants.fastAnimation,
                      width: _isRightPanelCollapsed ? 60 : _rightPanelWidth,
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: ThemeConstants.borderColor,
                            width: 1,
                          ),
                        ),
                      ),
                      child: _isRightPanelCollapsed
                          ? _buildCollapsedPanelButton(
                              icon: Icons.bug_report,
                              label: 'Inspector',
                              onTap: () => setState(() => _isRightPanelCollapsed = false),
                            )
                          : _buildResizablePanel(
                              child: _buildRightPanel(provider),
                              onResize: (width) => setState(() => _rightPanelWidth = width),
                              minWidth: _minPanelWidth,
                              maxWidth: 500,
                              canCollapse: true,
                              onCollapse: () => setState(() => _isRightPanelCollapsed = true),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  
  Widget _buildAppHeader(VisualizationProvider provider) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ThemeConstants.toolbarBackground,
            ThemeConstants.toolbarBackground.withValues(alpha: 0.95),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border(
          bottom: BorderSide(
            color: ThemeConstants.borderColor,
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Logo and title
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: ThemeConstants.primaryGradient,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: ThemeConstants.primaryColor.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              Icons.animation_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Dart Code Visualizer',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: ThemeConstants.textColor,
                    letterSpacing: 0.5,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Interactive Execution Visualization',
                  style: TextStyle(
                    fontSize: 11,
                    color: ThemeConstants.textColor.withValues(alpha: 0.6),
                    height: 1.2,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          
          // Quick actions
          _buildHeaderAction(
            icon: Icons.info_outline,
            label: 'About',
            onTap: () => _showAboutDialog(context),
          ),
          
          const SizedBox(width: 8),
          
          _buildHeaderAction(
            icon: Icons.settings_outlined,
            label: 'Settings',
            onTap: () => _showSettingsSheet(context, provider),
          ),
          
          const SizedBox(width: 8),
          
          _buildHeaderAction(
            icon: Icons.help_outline,
            label: 'Help',
            onTap: () => _showHelpDialog(context),
          ),
        ],
      ),
    );
  }
  
  Widget _buildHeaderAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: ThemeConstants.borderColor,
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: ThemeConstants.primaryColor,
                size: 20,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: ThemeConstants.textColor.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildCollapsedPanelButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Center(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  ThemeConstants.cardBackground,
                  ThemeConstants.cardBackground.withValues(alpha: 0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: ThemeConstants.borderColor,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(2, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  color: ThemeConstants.primaryColor,
                  size: 24,
                ),
                const SizedBox(height: 8),
                RotatedBox(
                  quarterTurns: 1,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: ThemeConstants.textColor.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildResizablePanel({
    required Widget child,
    required Function(double) onResize,
    required double minWidth,
    required double maxWidth,
    required bool canCollapse,
    required VoidCallback onCollapse,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return MouseRegion(
          cursor: SystemMouseCursors.resizeLeftRight,
          child: GestureDetector(
            onHorizontalDragUpdate: (details) {
              final newWidth = constraints.maxWidth - details.delta.dx;
              if (newWidth >= minWidth && newWidth <= maxWidth) {
                onResize(newWidth);
              } else if (newWidth < minWidth && canCollapse) {
                onCollapse();
              }
            },
            child: Stack(
              children: [
                child,
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: 8,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.resizeLeftRight,
                    child: Container(
                      color: Colors.transparent,
                      child: Center(
                        child: Container(
                          width: 2,
                          height: 40,
                          decoration: BoxDecoration(
                            color: ThemeConstants.primaryColor.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(1),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildRightPanel(VisualizationProvider provider) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Panel visibility toggles
          _buildSectionTitle('Visible Panels'),
          const SizedBox(height: 12),
          _buildToggleOption(
            icon: Icons.layers,
            label: 'Call Stack',
            value: provider.showCallStack,
            onChanged: () => provider.togglePanel('callstack'),
          ),
          _buildToggleOption(
            icon: Icons.loop_rounded,
            label: 'Event Loop',
            value: provider.showEventLoop,
            onChanged: () => provider.togglePanel('eventloop'),
          ),
          _buildToggleOption(
            icon: Icons.memory,
            label: 'Memory View',
            value: provider.showMemory,
            onChanged: () => provider.togglePanel('memory'),
          ),
          _buildToggleOption(
            icon: Icons.data_object_outlined,
            label: 'Variables',
            value: provider.showVariables,
            onChanged: () => provider.togglePanel('variables'),
          ),
          
          const SizedBox(height: 24),
          
          // Learning mode options
          _buildSectionTitle('Learning Options'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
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
              ),
              boxShadow: [
                BoxShadow(
                  color: ThemeConstants.primaryColor.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.school,
                      color: ThemeConstants.primaryColor,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Learning Mode',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: ThemeConstants.textColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Switch(
                      value: provider.learningModeEnabled,
                      onChanged: (_) => provider.toggleLearningMode(),
                      activeThumbColor: ThemeConstants.primaryColor,
                      activeTrackColor: ThemeConstants.primaryColor.withValues(alpha: 0.3),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  provider.learningModeEnabled
                      ? 'Detailed explanations are shown for each step'
                      : 'Enable to see concept explanations',
                  style: TextStyle(
                    fontSize: 12,
                    color: ThemeConstants.textColor.withValues(alpha: 0.6),
                    height: 1.4,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Statistics
          _buildSectionTitle('Statistics'),
          const SizedBox(height: 12),
          _buildStatRow('Total Steps', '${provider.totalSteps}'),
          _buildStatRow('Current Step', '${provider.currentStepIndex + 1}'),
          _buildStatRow('Breakpoints', '${provider.breakpoints.length}'),
          _buildStatRow('Playback Speed', '${provider.playbackSpeed}x'),
        ],
      ),
    );
  }
  
  Widget _buildSectionTitle(String title) {
    return Container(
      padding: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: ThemeConstants.primaryColor.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
      ),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: ThemeConstants.textColor,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
  
  Widget _buildToggleOption({
    required IconData icon,
    required String label,
    required bool value,
    required VoidCallback onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: value 
            ? ThemeConstants.primaryColor.withValues(alpha: 0.1)
            : ThemeConstants.background,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onChanged,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: value 
                      ? ThemeConstants.primaryColor
                      : ThemeConstants.textColor.withValues(alpha: 0.5),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: value ? FontWeight.w600 : FontWeight.normal,
                      color: value 
                          ? ThemeConstants.textColor
                          : ThemeConstants.textColor.withValues(alpha: 0.6),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  value ? Icons.check_circle : Icons.circle_outlined,
                  size: 18,
                  color: value 
                      ? ThemeConstants.primaryColor
                      : ThemeConstants.textColor.withValues(alpha: 0.3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: ThemeConstants.textColor.withValues(alpha: 0.6),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 1,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: ThemeConstants.textColor,
                fontFamily: 'JetBrains Mono',
              ),
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
  
  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: ThemeConstants.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: ThemeConstants.borderColor),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: ThemeConstants.primaryGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.animation_rounded, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Text(
              'Dart Code Visualizer',
              style: TextStyle(color: ThemeConstants.textColor),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'An interactive visualization tool for understanding Dart execution flow, event loop behavior, and asynchronous programming concepts.',
              style: TextStyle(
                color: ThemeConstants.textColor.withValues(alpha: 0.8),
                height: 1.6,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Features:',
              style: TextStyle(
                color: ThemeConstants.textColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            _buildFeatureItem('Step-by-step execution visualization'),
            _buildFeatureItem('Event loop and microtask queue display'),
            _buildFeatureItem('Call stack tracking'),
            _buildFeatureItem('Memory heap visualization'),
            _buildFeatureItem('Variable state inspection'),
            _buildFeatureItem('Learning mode with explanations'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: TextStyle(color: ThemeConstants.primaryColor)),
          ),
        ],
      ),
    );
  }
  
  Widget _buildFeatureItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(Icons.check_circle, size: 16, color: ThemeConstants.successColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: ThemeConstants.textColor.withValues(alpha: 0.7),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: ThemeConstants.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: ThemeConstants.borderColor),
        ),
        title: Text(
          'How to Use',
          style: TextStyle(color: ThemeConstants.textColor),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHelpStep('1', 'Select a code template or paste your own Dart code'),
              _buildHelpStep('2', 'Click the Run button to start execution'),
              _buildHelpStep('3', 'Use playback controls to navigate through steps'),
              _buildHelpStep('4', 'Observe the call stack, event loop, and memory changes'),
              _buildHelpStep('5', 'Enable Learning Mode for detailed explanations'),
              _buildHelpStep('6', 'Set breakpoints by clicking on line numbers'),
              _buildHelpStep('7', 'Export your visualization as GIF, video, or link'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Got it!', style: TextStyle(color: ThemeConstants.primaryColor)),
          ),
        ],
      ),
    );
  }
  
  Widget _buildHelpStep(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ThemeConstants.primaryColor.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Text(
              number,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: ThemeConstants.primaryColor,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: ThemeConstants.textColor.withValues(alpha: 0.8),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  void _showSettingsSheet(BuildContext context, VisualizationProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: ThemeConstants.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Settings',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: ThemeConstants.textColor,
                ),
              ),
              const SizedBox(height: 24),
              // Add settings options here
              Text(
                'More settings coming soon...',
                style: TextStyle(
                  color: ThemeConstants.textColor.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}