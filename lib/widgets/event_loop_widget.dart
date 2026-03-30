import 'package:flutter/material.dart';
import '../models/execution_models.dart';
import '../utils/theme_constants.dart';

class EventLoopWidget extends StatelessWidget {
  final List<EventLoopTask> microtaskQueue;
  final List<EventLoopTask> eventQueue;
  
  const EventLoopWidget({
    super.key,
    required this.microtaskQueue,
    required this.eventQueue,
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
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Microtask Queue
                Text(
                  'Microtask Queue',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: ThemeConstants.textColor.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 8),
                if (microtaskQueue.isEmpty)
                  _buildEmptyQueue('No microtasks')
                else
                  _buildTaskList(microtaskQueue, TaskType.microtask),
                
                const SizedBox(height: 20),
                
                // Event Queue
                Text(
                  'Event Queue',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: ThemeConstants.textColor.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 8),
                if (eventQueue.isEmpty)
                  _buildEmptyQueue('No events')
                else
                  _buildTaskList(eventQueue, TaskType.event),
              ],
            ),
          ),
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
                Icons.loop_rounded,
                color: ThemeConstants.warningColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Event Loop',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: ThemeConstants.textColor,
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildLegendItem(TaskType.microtask),
              const SizedBox(width: 12),
              _buildLegendItem(TaskType.event),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildLegendItem(TaskType type) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: _getTaskColor(type),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          type == TaskType.microtask ? 'Microtask' : 'Event',
          style: TextStyle(
            fontSize: 11,
            color: ThemeConstants.textColor.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }
  
  Color _getTaskColor(TaskType type) {
    switch (type) {
      case TaskType.microtask:
        return const Color(0xFF9C27B0);
      case TaskType.event:
        return const Color(0xFF2196F3);
      default:
        return ThemeConstants.textColor;
    }
  }
  
  Widget _buildEmptyQueue(String message) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ThemeConstants.background.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: ThemeConstants.borderColor.withValues(alpha: 0.5),
          style: BorderStyle.solid,
        ),
      ),
      child: Center(
        child: Text(
          message,
          style: TextStyle(
            fontSize: 12,
            color: ThemeConstants.textColor.withValues(alpha: 0.4),
            fontStyle: FontStyle.italic,
          ),
        ),
      ),
    );
  }
  
  Widget _buildTaskList(List<EventLoopTask> tasks, TaskType defaultType) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: tasks.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final task = tasks[index];
        return _buildTaskCard(task, index + 1);
      },
    );
  }
  
  Widget _buildTaskCard(EventLoopTask task, int position) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            task.color.withValues(alpha: 0.1),
            task.color.withValues(alpha: 0.05),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: task.color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Position badge
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: task.color,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$position',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Task details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.description,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: ThemeConstants.textColor,
                  ),
                ),
                
                const SizedBox(height: 4),
                
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: task.color.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(
                        task.typeName,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: task.color,
                        ),
                      ),
                    ),
                    
                    if (task.sourceFunction != null)
                      Text(
                        'from ${task.sourceFunction}',
                        style: TextStyle(
                          fontSize: 10,
                          color: ThemeConstants.textColor.withValues(alpha: 0.5),
                        ),
                      ),
                    
                    if (task.delay > Duration.zero)
                      Text(
                        '+${task.delay.inMilliseconds}ms',
                        style: TextStyle(
                          fontSize: 10,
                          color: ThemeConstants.textColor.withValues(alpha: 0.5),
                          fontFamily: 'JetBrains Mono',
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          
          // Status indicator
          if (task.isPending)
            Icon(
              Icons.pending,
              size: 16,
              color: task.color.withValues(alpha: 0.7),
            )
          else
            Icon(
              Icons.check_circle,
              size: 16,
              color: ThemeConstants.successColor,
            ),
        ],
      ),
    );
  }
}
