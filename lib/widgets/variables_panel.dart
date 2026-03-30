import 'package:flutter/material.dart';
import '../models/execution_models.dart';
import '../utils/theme_constants.dart';

class VariablesPanel extends StatelessWidget {
  final Map<String, Variable> variables;
  
  const VariablesPanel({
    super.key,
    required this.variables,
  });

  @override
  Widget build(BuildContext context) {
    // Group variables by scope
    final scopedVariables = <String, List<Variable>>{};
    
    for (var variable in variables.values) {
      final scopeId = variable.scopeId ?? 'global';
      if (!scopedVariables.containsKey(scopeId)) {
        scopedVariables[scopeId] = [];
      }
      scopedVariables[scopeId]!.add(variable);
    }
    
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
          if (variables.isEmpty)
            _buildEmptyState()
          else
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: scopedVariables.entries.map((entry) {
                  return _buildScopeGroup(entry.key, entry.value);
                }).toList(),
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
                Icons.data_object_outlined,
                color: ThemeConstants.primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Variables',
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
              color: ThemeConstants.primaryColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              '${variables.length} total',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: ThemeConstants.primaryColor,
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
            Icons.inbox_outlined,
            size: 40,
            color: ThemeConstants.textColor.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 12),
          Text(
            'No variables in scope',
            style: TextStyle(
              fontSize: 13,
              color: ThemeConstants.textColor.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildScopeGroup(String scopeId, List<Variable> variables) {
    final scopeName = scopeId.contains('global') ? 'Global' 
                    : scopeId.contains('block') ? 'Block'
                    : scopeId.contains('function') ? 'Function'
                    : 'Local';
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            scopeName,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: ThemeConstants.textColor.withValues(alpha: 0.6),
              letterSpacing: 0.5,
            ),
          ),
        ),
        ...variables.map((variable) => _buildVariableCard(variable)),
        const SizedBox(height: 16),
      ],
    );
  }
  
  Widget _buildVariableCard(Variable variable) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _getTypeColor(variable.type).withValues(alpha: 0.1),
            _getTypeColor(variable.type).withValues(alpha: 0.05),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _getTypeColor(variable.type).withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Type indicator
          Container(
            width: 4,
            height: 32,
            decoration: BoxDecoration(
              color: _getTypeColor(variable.type),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Variable details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 4,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          variable.name,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: ThemeConstants.textColor,
                          ),
                        ),
                        if (!variable.isMutable) ...[
                          const SizedBox(width: 4),
                          Icon(
                            Icons.lock_outline,
                            size: 14,
                            color: ThemeConstants.textColor.withValues(alpha: 0.4),
                          ),
                        ],
                      ],
                    ),
                    // Type badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: _getTypeColor(variable.type).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(
                        variable.type,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: _getTypeColor(variable.type),
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 6),
                
                // Value display
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: ThemeConstants.background,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: ThemeConstants.borderColor)
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.code_rounded,
                        size: 14,
                        color: ThemeConstants.textColor.withValues(alpha: 0.5),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _formatValue(variable.value),
                          style: TextStyle(
                            fontSize: 12,
                            fontFamily: 'JetBrains Mono',
                            color: ThemeConstants.textColor.withValues(alpha: 0.9),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Color _getTypeColor(String type) {
    type = type.toLowerCase();
    if (type.contains('int') || type.contains('double') || type.contains('num')) {
      return const Color(0xFFFF9800); // Orange for numbers
    } else if (type.contains('string')) {
      return const Color(0xFF4CAF50); // Green for strings
    } else if (type.contains('bool')) {
      return const Color(0xFF2196F3); // Blue for booleans
    } else if (type.contains('list') || type.contains('array')) {
      return const Color(0xFF9C27B0); // Purple for collections
    } else if (type.contains('map')) {
      return const Color(0xFFE91E63); // Pink for maps
    } else if (type.contains('future')) {
      return const Color(0xFF00BCD4); // Cyan for futures
    } else if (type.contains('stream')) {
      return const Color(0xFFFF5722); // Deep orange for streams
    }
    return ThemeConstants.primaryColor; // Default
  }
  
  String _formatValue(dynamic value) {
    if (value == null) return 'null';
    if (value is String) return '"$value"';
    if (value is bool) return value ? 'true' : 'false';
    if (value is double) {
      return value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 2);
    }
    return value.toString();
  }
}
