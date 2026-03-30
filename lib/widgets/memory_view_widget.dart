import 'package:flutter/material.dart';
import '../models/execution_models.dart';
import '../utils/theme_constants.dart';

class MemoryViewWidget extends StatelessWidget {
  final Map<String, HeapObject> heap;
  
  const MemoryViewWidget({
    super.key,
    required this.heap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ThemeConstants.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ThemeConstants.borderColor)
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const Divider(height: 1),
          if (heap.isEmpty)
            _buildEmptyState()
          else
            _buildHeapObjects(),
        ],
      ),
    );
  }
  
  Widget _buildHeader() {
    final totalSize = heap.values.fold<int>(0, (sum, obj) => sum + obj.size);
    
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
                Icons.memory,
                color: ThemeConstants.successColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Heap Memory',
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
              color: ThemeConstants.successColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '${heap.length} objects • ${_formatSize(totalSize)}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: ThemeConstants.successColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  
  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(
            Icons.folder_open,
            size: 40,
            color: ThemeConstants.textColor.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 12),
          Text(
            'No objects in heap',
            style: TextStyle(
              fontSize: 13,
              color: ThemeConstants.textColor.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildHeapObjects() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: heap.length,
      separatorBuilder: (_, _) => Divider(height: 1, color: ThemeConstants.borderColor),
      itemBuilder: (context, index) {
        final entry = heap.entries.elementAt(index);
        return _buildHeapObject(entry.key, entry.value);
      },
    );
  }
  
  Widget _buildHeapObject(String id, HeapObject obj) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Object type icon
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  ThemeConstants.secondaryColor.withValues(alpha: 0.3),
                  ThemeConstants.secondaryColor.withValues(alpha: 0.1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: ThemeConstants.secondaryColor.withValues(alpha: 0.3),
              ),
            ),
            child: Icon(
              _getIconForType(obj.type),
              color: ThemeConstants.secondaryColor,
              size: 20,
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Object details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        obj.type,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: ThemeConstants.textColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '@$id',
                      style: TextStyle(
                        fontSize: 11,
                        color: ThemeConstants.textColor.withValues(alpha: 0.4),
                        fontFamily: 'JetBrains Mono',
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 8),
                
                // Properties
                if (obj.properties.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: ThemeConstants.background,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: ThemeConstants.borderColor)
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Properties',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: ThemeConstants.textColor.withValues(alpha: 0.6),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: obj.properties.entries.map((entry) {
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: ThemeConstants.primaryColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: ThemeConstants.primaryColor.withValues(alpha: 0.2),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    entry.key,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: ThemeConstants.primaryColor,
                                    ),
                                  ),
                                  Text(
                                    ': ${entry.value}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: ThemeConstants.textColor.withValues(alpha: 0.7),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                
                const SizedBox(height: 8),
                
                // References and size
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    if (obj.referencedObjectIds.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.link,
                            size: 14,
                            color: ThemeConstants.textColor.withValues(alpha: 0.5),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${obj.referencedObjectIds.length} refs',
                            style: TextStyle(
                              fontSize: 11,
                              color: ThemeConstants.textColor.withValues(alpha: 0.5),
                            ),
                          ),
                        ],
                      ),
                    
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.data_usage,
                          size: 14,
                          color: ThemeConstants.textColor.withValues(alpha: 0.5),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatSize(obj.size),
                          style: TextStyle(
                            fontSize: 11,
                            color: ThemeConstants.textColor.withValues(alpha: 0.5),
                            fontFamily: 'JetBrains Mono',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  IconData _getIconForType(String type) {
    if (type.toLowerCase().contains('list') || type.contains('List')) {
      return Icons.list_rounded;
    } else if (type.toLowerCase().contains('map')) {
      return Icons.table_chart_rounded;
    } else if (type.toLowerCase().contains('string')) {
      return Icons.text_fields_rounded;
    } else if (type.toLowerCase().contains('int') || type.toLowerCase().contains('double') || type.toLowerCase().contains('num')) {
      return Icons.calculate_rounded;
    } else if (type.toLowerCase().contains('future')) {
      return Icons.schedule;
    } else if (type.toLowerCase().contains('stream')) {
      return Icons.stream_rounded;
    } else {
      return Icons.widgets_rounded;
    }
  }
}
