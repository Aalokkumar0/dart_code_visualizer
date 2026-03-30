import 'package:flutter/material.dart';
import '../models/execution_models.dart';
import '../utils/theme_constants.dart';

class CallStackWidget extends StatelessWidget {
  final List<StackFrame> callStack;
  
  const CallStackWidget({
    super.key,
    required this.callStack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ThemeConstants.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ThemeConstants.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const Divider(height: 1),
          if (callStack.isEmpty)
            _buildEmptyState()
          else
            _buildStackFrames(),
        ],
      ),
    );
  }
  
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 8,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.layers,
                color: ThemeConstants.accentColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Call Stack',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: ThemeConstants.textColor,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: ThemeConstants.accentColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '${callStack.length} frames',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: ThemeConstants.accentColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(
            Icons.layers_clear,
            size: 40,
            color: ThemeConstants.textColor.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 12),
          Text(
            'Call stack is empty',
            style: TextStyle(
              fontSize: 13,
              color: ThemeConstants.textColor.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildStackFrames() {
    // Reverse to show top of stack at top
    final frames = callStack.reversed.toList();
    
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: frames.length,
      separatorBuilder: (_, _) => Divider(height: 1, color: ThemeConstants.borderColor),
      itemBuilder: (context, index) {
        final frame = frames[index];
        final isTop = index == 0;
        
        return _buildStackFrame(frame, isTop, index);
      },
    );
  }
  
  Widget _buildStackFrame(StackFrame frame, bool isTop, int index) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isTop 
            ? ThemeConstants.primaryColor.withValues(alpha: 0.05)
            : Colors.transparent,
        border: isTop
            ? Border(left: BorderSide(color: ThemeConstants.primaryColor, width: 3))
            : null,
      ),
      child: Row(
        children: [
          // Frame number badge
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isTop 
                  ? ThemeConstants.primaryColor 
                  : ThemeConstants.borderColor,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${index + 1}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isTop ? Colors.white : ThemeConstants.textColor.withValues(alpha: 0.5),
              ),
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Frame details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isTop ? Icons.play_arrow_rounded : Icons.folder,
                      size: 16,
                      color: isTop ? ThemeConstants.primaryColor : ThemeConstants.textColor.withValues(alpha: 0.5),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      frame.displayName,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: ThemeConstants.textColor,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 4),
                
                if (frame.fileName != null || frame.lineNumber > 0)
                  Text(
                    '${frame.fileName ?? 'unknown'}:${frame.lineNumber}',
                    style: TextStyle(
                      fontSize: 11,
                      color: ThemeConstants.textColor.withValues(alpha: 0.5),
                      fontFamily: 'JetBrains Mono',
                    ),
                  ),
                
                if (frame.arguments.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: frame.arguments.entries.map((entry) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: ThemeConstants.secondaryColor.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '${entry.key}: ${entry.value}',
                          style: TextStyle(
                            fontSize: 11,
                            color: ThemeConstants.secondaryColor,
                            fontFamily: 'JetBrains Mono',
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
          
          if (isTop)
            Icon(
              Icons.arrow_upward_rounded,
              color: ThemeConstants.primaryColor,
              size: 18,
            ),
        ],
      ),
    );
  }
}
