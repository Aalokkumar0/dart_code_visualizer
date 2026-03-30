import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/visualization_provider.dart';
import '../utils/theme_constants.dart';

class DebuggerControls extends StatelessWidget {
  const DebuggerControls({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<VisualizationProvider>(
      builder: (context, provider, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: ThemeConstants.cardBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ThemeConstants.borderColor),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Main controls
              _buildMainControls(provider),
              
              const SizedBox(height: 12),
              
              // Timeline slider
              _buildTimelineSlider(provider),
              
              const SizedBox(height: 12),
              
              // Speed control and additional options
              _buildSecondaryControls(context, provider),
            ],
          ),
        );
      },
    );
  }
  
  Widget _buildMainControls(VisualizationProvider provider) {
    final hasSteps = provider.totalSteps > 0;
    final isPlaying = provider.playbackState == PlaybackState.playing;
    
    return LayoutBuilder(
      builder: (context, constraints) {
        // If screen is wide enough, use horizontal layout
        if (constraints.maxWidth > 500) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Restart button
              _buildControlButton(
                icon: Icons.replay_rounded,
                label: 'Replay',
                onPressed: hasSteps ? () => provider.replay() : null,
                tooltip: 'Restart from beginning',
              ),
              
              const SizedBox(width: 8),
              
              // Step back button
              _buildControlButton(
                icon: Icons.skip_previous_rounded,
                label: 'Previous',
                onPressed: provider.currentStepIndex > 0 ? () => provider.previousStep() : null,
                tooltip: 'Go to previous step',
              ),
              
              const SizedBox(width: 16),
              
              // Play/Pause button (large)
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isPlaying 
                        ? [ThemeConstants.warningColor, ThemeConstants.warningColor.withValues(alpha: 0.8)]
                        : [ThemeConstants.primaryColor, ThemeConstants.primaryColor.withValues(alpha: 0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: (isPlaying ? ThemeConstants.warningColor : ThemeConstants.primaryColor).withValues(alpha: 0.3),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: hasSteps
                        ? () {
                            if (isPlaying) {
                              provider.pause();
                            } else {
                              provider.play();
                            }
                          }
                        : null,
                    customBorder: const CircleBorder(),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Icon(
                        isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        size: 32,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(width: 16),
              
              // Step forward button
              _buildControlButton(
                icon: Icons.skip_next_rounded,
                label: 'Next',
                onPressed: provider.currentStepIndex < provider.totalSteps - 1 
                    ? () => provider.nextStep() 
                    : null,
                tooltip: 'Go to next step',
              ),
              
              const SizedBox(width: 8),
              
              // Step into button
              _buildControlButton(
                icon: Icons.arrow_downward_rounded,
                label: 'Into',
                onPressed: hasSteps ? () => provider.stepInto() : null,
                tooltip: 'Step into function',
                size: ButtonSize.small,
              ),
              
              const SizedBox(width: 4),
              
              // Step over button
              _buildControlButton(
                icon: Icons.arrow_right_rounded,
                label: 'Over',
                onPressed: hasSteps ? () => provider.stepOver() : null,
                tooltip: 'Step over function',
                size: ButtonSize.small,
              ),
              
              const SizedBox(width: 4),
              
              // Step out button
              _buildControlButton(
                icon: Icons.arrow_upward_rounded,
                label: 'Out',
                onPressed: hasSteps ? () => provider.stepOut() : null,
                tooltip: 'Step out of function',
                size: ButtonSize.small,
              ),
            ],
          );
        } else {
          // For narrow screens, use a more compact vertical layout
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top row - navigation controls
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Restart button
                    _buildControlButton(
                      icon: Icons.replay_rounded,
                      label: 'Replay',
                      onPressed: hasSteps ? () => provider.replay() : null,
                      tooltip: 'Restart from beginning',
                      size: ButtonSize.small,
                    ),
                    
                    const SizedBox(width: 8),
                    
                    // Step back button
                    _buildControlButton(
                      icon: Icons.skip_previous_rounded,
                      label: 'Prev',
                      onPressed: provider.currentStepIndex > 0 ? () => provider.previousStep() : null,
                      tooltip: 'Go to previous step',
                      size: ButtonSize.small,
                    ),
                    
                    const SizedBox(width: 16),
                    
                    // Play/Pause button (large)
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isPlaying 
                              ? [ThemeConstants.warningColor, ThemeConstants.warningColor.withValues(alpha: 0.8)]
                              : [ThemeConstants.primaryColor, ThemeConstants.primaryColor.withValues(alpha: 0.8)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: (isPlaying ? ThemeConstants.warningColor : ThemeConstants.primaryColor).withValues(alpha: 0.3),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: hasSteps
                              ? () {
                                  if (isPlaying) {
                                    provider.pause();
                                  } else {
                                    provider.play();
                                  }
                                }
                              : null,
                          customBorder: const CircleBorder(),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Icon(
                              isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                              size: 24,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(width: 16),
                    
                    // Step forward button
                    _buildControlButton(
                      icon: Icons.skip_next_rounded,
                      label: 'Next',
                      onPressed: provider.currentStepIndex < provider.totalSteps - 1 
                          ? () => provider.nextStep() 
                          : null,
                      tooltip: 'Go to next step',
                      size: ButtonSize.small,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // Bottom row - step controls
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Step into button
                    _buildControlButton(
                      icon: Icons.arrow_downward_rounded,
                      label: 'Into',
                      onPressed: hasSteps ? () => provider.stepInto() : null,
                      tooltip: 'Step into function',
                      size: ButtonSize.small,
                    ),
                    
                    const SizedBox(width: 8),
                    
                    // Step over button
                    _buildControlButton(
                      icon: Icons.arrow_right_rounded,
                      label: 'Over',
                      onPressed: hasSteps ? () => provider.stepOver() : null,
                      tooltip: 'Step over function',
                      size: ButtonSize.small,
                    ),
                    
                    const SizedBox(width: 8),
                    
                    // Step out button
                    _buildControlButton(
                      icon: Icons.arrow_upward_rounded,
                      label: 'Out',
                      onPressed: hasSteps ? () => provider.stepOut() : null,
                      tooltip: 'Step out of function',
                      size: ButtonSize.small,
                    ),
                  ],
                ),
              ),
            ],
          );
        }
      },
    );
  }
  
  Widget _buildTimelineSlider(VisualizationProvider provider) {
    final hasSteps = provider.totalSteps > 0;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Timeline labels
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Text(
                'Start',
                style: TextStyle(
                  fontSize: 11,
                  color: ThemeConstants.textColor.withValues(alpha: 0.5),
                ),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    'Step ${provider.currentStepIndex + 1} / ${provider.totalSteps}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: ThemeConstants.primaryColor,
                    ),
                  ),
                ),
              ),
              Text(
                'End',
                style: TextStyle(
                  fontSize: 11,
                  color: ThemeConstants.textColor.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ),
        
        // Slider
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            activeTrackColor: ThemeConstants.primaryColor,
            inactiveTrackColor: ThemeConstants.borderColor,
            thumbColor: ThemeConstants.primaryColor,
            overlayColor: ThemeConstants.primaryColor.withValues(alpha: 0.2),
          ),
          child: Slider(
            value: hasSteps ? provider.currentStepIndex.toDouble() : 0,
            min: 0,
            max: hasSteps ? (provider.totalSteps - 1).toDouble() : 1,
            divisions: hasSteps ? provider.totalSteps - 1 : null,
            onChanged: hasSteps
                ? (value) {
                    provider.jumpToStep(value.round());
                    if (provider.playbackState == PlaybackState.playing) {
                      provider.pause();
                    }
                  }
                : null,
          ),
        ),
        
        // Progress indicators
        if (hasSteps)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          ThemeConstants.primaryColor.withValues(alpha: 0.8),
                          ThemeConstants.primaryColor.withValues(alpha: 0.2),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
  
  Widget _buildSecondaryControls(BuildContext context, VisualizationProvider provider) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // If screen is wide enough, use horizontal layout
        if (constraints.maxWidth > 400) {
          return Row(
            children: [
              // Speed control
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: ThemeConstants.background,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: ThemeConstants.borderColor),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.speed_rounded,
                      size: 16,
                      color: ThemeConstants.textColor.withValues(alpha: 0.7),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Speed:',
                      style: TextStyle(
                        fontSize: 12,
                        color: ThemeConstants.textColor.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(width: 6),
                    SegmentedButton<double>(
                      segments: const [
                        ButtonSegment(value: 0.5, label: Text('0.5x')),
                        ButtonSegment(value: 1.0, label: Text('1x')),
                        ButtonSegment(value: 2.0, label: Text('2x')),
                      ],
                      selected: {provider.playbackSpeed},
                      onSelectionChanged: (Set<double> selected) {
                        provider.setPlaybackSpeed(selected.first);
                      },
                      showSelectedIcon: false,
                      style: ButtonStyle(
                        backgroundColor: WidgetStateProperty.resolveWith((states) {
                          if (states.contains(WidgetState.selected)) {
                            return ThemeConstants.primaryColor.withValues(alpha: 0.2);
                          }
                          return Colors.transparent;
                        }),
                      ),
                    ),
                  ],
                ),
              ),
              
              const Spacer(),
              
              // Learning mode toggle
              Container(
                decoration: BoxDecoration(
                  color: provider.learningModeEnabled 
                      ? ThemeConstants.primaryColor.withValues(alpha: 0.2)
                      : ThemeConstants.background,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: provider.learningModeEnabled 
                        ? ThemeConstants.primaryColor
                        : ThemeConstants.borderColor,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => provider.toggleLearningMode(),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Row(
                        children: [
                          Icon(
                            Icons.school_outlined,
                            size: 16,
                            color: provider.learningModeEnabled 
                                ? ThemeConstants.primaryColor
                                : ThemeConstants.textColor.withValues(alpha: 0.7),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Learn',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: provider.learningModeEnabled 
                                  ? ThemeConstants.primaryColor
                                  : ThemeConstants.textColor.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(width: 8),
              
              // Breakpoints toggle
              IconButton(
                icon: Icon(
                  Icons.flag_rounded,
                  size: 20,
                  color: provider.breakpoints.isNotEmpty 
                      ? ThemeConstants.errorColor
                      : ThemeConstants.textColor.withValues(alpha: 0.7),
                ),
                tooltip: '${provider.breakpoints.length} breakpoints active',
                onPressed: () {
                  provider.clearAllBreakpoints();
                },
              ),
              
              // Export button
              IconButton(
                icon: Icon(
                  Icons.share_rounded,
                  size: 20,
                  color: ThemeConstants.textColor.withValues(alpha: 0.7),
                ),
                tooltip: 'Export visualization',
                onPressed: hasStepsForExport(provider) 
                    ? () => _showExportOptions(context, provider)
                    : null,
              ),
            ],
          );
        } else {
          // For narrow screens, stack controls vertically
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row - speed control and learn button
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 8,
                  children: [
                    // Speed control
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: ThemeConstants.background,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: ThemeConstants.borderColor),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.speed_rounded,
                            size: 14,
                            color: ThemeConstants.textColor.withValues(alpha: 0.7),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Speed:',
                            style: TextStyle(
                              fontSize: 11,
                              color: ThemeConstants.textColor.withValues(alpha: 0.7),
                            ),
                          ),
                          const SizedBox(width: 4),
                          SegmentedButton<double>(
                            segments: const [
                              ButtonSegment(value: 0.5, label: Text('0.5x', style: TextStyle(fontSize: 11))),
                              ButtonSegment(value: 1.0, label: Text('1x', style: TextStyle(fontSize: 11))),
                              ButtonSegment(value: 2.0, label: Text('2x', style: TextStyle(fontSize: 11))),
                            ],
                            selected: {provider.playbackSpeed},
                            onSelectionChanged: (Set<double> selected) {
                              provider.setPlaybackSpeed(selected.first);
                            },
                            showSelectedIcon: false,
                            style: ButtonStyle(
                              backgroundColor: WidgetStateProperty.resolveWith((states) {
                                if (states.contains(WidgetState.selected)) {
                                  return ThemeConstants.primaryColor.withValues(alpha: 0.2);
                                }
                                return Colors.transparent;
                              }),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Learn button
                  Container(
                    decoration: BoxDecoration(
                      color: provider.learningModeEnabled 
                          ? ThemeConstants.primaryColor.withValues(alpha: 0.2)
                          : ThemeConstants.background,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: provider.learningModeEnabled 
                            ? ThemeConstants.primaryColor
                            : ThemeConstants.borderColor,
                      ),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => provider.toggleLearningMode(),
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.school_outlined,
                                size: 14,
                                color: provider.learningModeEnabled 
                                    ? ThemeConstants.primaryColor
                                    : ThemeConstants.textColor.withValues(alpha: 0.7),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Learn',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: provider.learningModeEnabled 
                                      ? ThemeConstants.primaryColor
                                      : ThemeConstants.textColor.withValues(alpha: 0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // Bottom row - breakpoints and export
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // Breakpoints toggle
                  IconButton(
                    icon: Icon(
                      Icons.flag_rounded,
                      size: 18,
                      color: provider.breakpoints.isNotEmpty 
                          ? ThemeConstants.errorColor
                          : ThemeConstants.textColor.withValues(alpha: 0.7),
                    ),
                    tooltip: '${provider.breakpoints.length} breakpoints active',
                    onPressed: () {
                      provider.clearAllBreakpoints();
                    },
                  ),
                  
                  // Export button
                  IconButton(
                    icon: Icon(
                      Icons.share_rounded,
                      size: 18,
                      color: ThemeConstants.textColor.withValues(alpha: 0.7),
                    ),
                    tooltip: 'Export visualization',
                    onPressed: hasStepsForExport(provider) 
                        ? () => _showExportOptions(context, provider)
                        : null,
                  ),
                ],
              ),
            ],
          );
        }
      },
    );
  }
  
  bool hasStepsForExport(VisualizationProvider provider) {
    return provider.totalSteps > 0;
  }
  
  void _showExportOptions(BuildContext context, VisualizationProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: ThemeConstants.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _buildExportSheet(context, provider),
    );
  }
  
  Widget _buildExportSheet(BuildContext context, VisualizationProvider provider) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Export Visualization',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: ThemeConstants.textColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Choose how you want to share this execution visualization',
              style: TextStyle(
                fontSize: 13,
                color: ThemeConstants.textColor.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 24),
            
            _buildExportOption(
              context,
              icon: Icons.link_rounded,
              title: 'Copy Shareable Link',
              description: 'Generate a URL with this code and execution state',
              onTap: () {
                // In production: generate URL with encoded state
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Link copied to clipboard')),
                );
                Navigator.pop(context);
              },
            ),
            
            _buildExportOption(
              context,
              icon: Icons.gif_rounded,
              title: 'Export as GIF',
              description: 'Create an animated GIF of the execution',
              onTap: () {
                // In production: use screenshot/recording package
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('GIF export started...')),
                );
                Navigator.pop(context);
              },
            ),
            
            _buildExportOption(
              context,
              icon: Icons.video_library_rounded,
              title: 'Export as Video',
              description: 'Record the execution as MP4 video',
              onTap: () {
                // In production: use recording functionality
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Video export started...')),
                );
                Navigator.pop(context);
              },
            ),
            
            _buildExportOption(
              context,
              icon: Icons.code_rounded,
              title: 'Export as JSON',
              description: 'Download execution data as JSON file',
              onTap: () {
                // In production: download JSON file
                final data = provider.exportToJson();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('JSON exported: ${data['totalSteps']} steps')),
                );
                Navigator.pop(context);
              },
            ),
            
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
  
  Widget _buildExportOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: ThemeConstants.primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: ThemeConstants.primaryColor),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: ThemeConstants.textColor,
        ),
      ),
      subtitle: Text(
        description,
        style: TextStyle(
          fontSize: 12,
          color: ThemeConstants.textColor.withValues(alpha: 0.6),
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios_rounded,
        size: 16,
        color: ThemeConstants.textColor.withValues(alpha: 0.4),
      ),
      onTap: onTap,
    );
  }
  
  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
    required String tooltip,
    ButtonSize size = ButtonSize.normal,
  }) {
    final isSmall = size == ButtonSize.small;
    
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: isSmall ? 8 : 12,
              vertical: isSmall ? 8 : 12,
            ),
            decoration: BoxDecoration(
              color: onPressed != null 
                  ? ThemeConstants.background
                  : ThemeConstants.background.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: onPressed != null 
                    ? ThemeConstants.borderColor
                    : ThemeConstants.borderColor.withValues(alpha: 0.5),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: isSmall ? 18 : 24,
                  color: onPressed != null 
                      ? ThemeConstants.textColor
                      : ThemeConstants.textColor.withValues(alpha: 0.3),
                ),
                if (!isSmall) ...[
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      color: onPressed != null 
                          ? ThemeConstants.textColor.withValues(alpha: 0.7)
                          : ThemeConstants.textColor.withValues(alpha: 0.3),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum ButtonSize { small, normal }
