import 'package:flutter/material.dart';

/// Represents a variable in memory
@immutable
class Variable {
  final String name;
  final String type;
  final dynamic value;
  final String? scopeId;
  final int createdAtStep;
  final int? modifiedAtStep;
  final bool isMutable;
  final String? referenceId; // For object references

  const Variable({
    required this.name,
    required this.type,
    required this.value,
    this.scopeId,
    required this.createdAtStep,
    this.modifiedAtStep,
    this.isMutable = true,
    this.referenceId,
  });

  Variable copyWith({
    String? name,
    String? type,
    dynamic value,
    String? scopeId,
    int? createdAtStep,
    int? modifiedAtStep,
    bool? isMutable,
    String? referenceId,
  }) {
    return Variable(
      name: name ?? this.name,
      type: type ?? this.type,
      value: value ?? this.value,
      scopeId: scopeId ?? this.scopeId,
      createdAtStep: createdAtStep ?? this.createdAtStep,
      modifiedAtStep: modifiedAtStep ?? this.modifiedAtStep,
      isMutable: isMutable ?? this.isMutable,
      referenceId: referenceId ?? this.referenceId,
    );
  }

  @override
  String toString() => '$type $name = $value';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Variable &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          type == other.type &&
          value == other.value &&
          scopeId == other.scopeId;

  @override
  int get hashCode => Object.hash(name, type, value, scopeId);
}

/// Represents a scope level (global, function, block, closure)
enum ScopeType {
  global,
  function,
  block,
  closure,
  classInstance,
  isolate,
}

/// Represents a scope in the execution context
@immutable
class Scope {
  final String id;
  final String name;
  final ScopeType type;
  final List<Variable> variables;
  final String? parentId;
  final int depth;
  final bool isActive;

  const Scope({
    required this.id,
    required this.name,
    required this.type,
    required this.variables,
    this.parentId,
    required this.depth,
    this.isActive = false,
  });

  Scope copyWith({
    String? id,
    String? name,
    ScopeType? type,
    List<Variable>? variables,
    String? parentId,
    int? depth,
    bool? isActive,
  }) {
    return Scope(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      variables: variables ?? this.variables,
      parentId: parentId ?? this.parentId,
      depth: depth ?? this.depth,
      isActive: isActive ?? this.isActive,
    );
  }
}

/// Represents a stack frame in the call stack
@immutable
class StackFrame {
  final String id;
  final String functionName;
  final String? className;
  final List<String> parameters;
  final Map<String, dynamic> arguments;
  final int lineNumber;
  final String? fileName;
  final DateTime enteredAt;
  final DateTime? exitedAt;

  const StackFrame({
    required this.id,
    required this.functionName,
    this.className,
    required this.parameters,
    required this.arguments,
    required this.lineNumber,
    this.fileName,
    required this.enteredAt,
    this.exitedAt,
  });

  StackFrame copyWith({
    String? id,
    String? functionName,
    String? className,
    List<String>? parameters,
    Map<String, dynamic>? arguments,
    int? lineNumber,
    String? fileName,
    DateTime? enteredAt,
    DateTime? exitedAt,
  }) {
    return StackFrame(
      id: id ?? this.id,
      functionName: functionName ?? this.functionName,
      className: className ?? this.className,
      parameters: parameters ?? this.parameters,
      arguments: arguments ?? this.arguments,
      lineNumber: lineNumber ?? this.lineNumber,
      fileName: fileName ?? this.fileName,
      enteredAt: enteredAt ?? this.enteredAt,
      exitedAt: exitedAt ?? this.exitedAt,
    );
  }

  String get displayName => className != null ? '$className.$functionName' : functionName;
}

/// Represents an object in heap memory
@immutable
class HeapObject {
  final String id;
  final String type;
  final Map<String, dynamic> properties;
  final List<String> referencedObjectIds;
  final int size; // Approximate memory size
  final int createdAtStep;
  final int? collectedAtStep;

  const HeapObject({
    required this.id,
    required this.type,
    required this.properties,
    this.referencedObjectIds = const [],
    this.size = 0,
    required this.createdAtStep,
    this.collectedAtStep,
  });

  HeapObject copyWith({
    String? id,
    String? type,
    Map<String, dynamic>? properties,
    List<String>? referencedObjectIds,
    int? size,
    int? createdAtStep,
    int? collectedAtStep,
  }) {
    return HeapObject(
      id: id ?? this.id,
      type: type ?? this.type,
      properties: properties ?? this.properties,
      referencedObjectIds: referencedObjectIds ?? this.referencedObjectIds,
      size: size ?? this.size,
      createdAtStep: createdAtStep ?? this.createdAtStep,
      collectedAtStep: collectedAtStep ?? this.collectedAtStep,
    );
  }
}

/// Represents the type of task in the event loop
enum TaskType {
  microtask,
  event,
  timer,
  future,
  stream,
  isolateMessage,
}

/// Represents a task in the event loop queue
@immutable
class EventLoopTask {
  final String id;
  final TaskType type;
  final String description;
  final int lineNumber;
  final int scheduledAtStep;
  final int? executedAtStep;
  final Duration delay;
  final bool isPending;
  final String? sourceFunction;

  const EventLoopTask({
    required this.id,
    required this.type,
    required this.description,
    required this.lineNumber,
    required this.scheduledAtStep,
    this.executedAtStep,
    this.delay = Duration.zero,
    this.isPending = true,
    this.sourceFunction,
  });

  EventLoopTask copyWith({
    String? id,
    TaskType? type,
    String? description,
    int? lineNumber,
    int? scheduledAtStep,
    int? executedAtStep,
    Duration? delay,
    bool? isPending,
    String? sourceFunction,
  }) {
    return EventLoopTask(
      id: id ?? this.id,
      type: type ?? this.type,
      description: description ?? this.description,
      lineNumber: lineNumber ?? this.lineNumber,
      scheduledAtStep: scheduledAtStep ?? this.scheduledAtStep,
      executedAtStep: executedAtStep ?? this.executedAtStep,
      delay: delay ?? this.delay,
      isPending: isPending ?? this.isPending,
      sourceFunction: sourceFunction ?? this.sourceFunction,
    );
  }

  String get typeName {
    switch (type) {
      case TaskType.microtask:
        return 'Microtask';
      case TaskType.event:
        return 'Event';
      case TaskType.timer:
        return 'Timer';
      case TaskType.future:
        return 'Future';
      case TaskType.stream:
        return 'Stream';
      case TaskType.isolateMessage:
        return 'Isolate Message';
    }
  }

  Color get color {
    switch (type) {
      case TaskType.microtask:
        return const Color(0xFF9C27B0); // Purple
      case TaskType.event:
        return const Color(0xFF2196F3); // Blue
      case TaskType.timer:
        return const Color(0xFFFF9800); // Orange
      case TaskType.future:
        return const Color(0xFF4CAF50); // Green
      case TaskType.stream:
        return const Color(0xFFFF5722); // Deep Orange
      case TaskType.isolateMessage:
        return const Color(0xFFE91E63); // Pink
    }
  }
}

/// Represents an isolate in Dart
@immutable
class IsolateInfo {
  final String id;
  final String name;
  final bool isMain;
  final bool isAlive;
  final List<EventLoopTask> microtaskQueue;
  final List<EventLoopTask> eventQueue;
  final int currentStep;
  final String? parentIsolateId;
  final List<String> childIsolateIds;

  const IsolateInfo({
    required this.id,
    required this.name,
    this.isMain = false,
    this.isAlive = true,
    this.microtaskQueue = const [],
    this.eventQueue = const [],
    required this.currentStep,
    this.parentIsolateId,
    this.childIsolateIds = const [],
  });

  IsolateInfo copyWith({
    String? id,
    String? name,
    bool? isMain,
    bool? isAlive,
    List<EventLoopTask>? microtaskQueue,
    List<EventLoopTask>? eventQueue,
    int? currentStep,
    String? parentIsolateId,
    List<String>? childIsolateIds,
  }) {
    return IsolateInfo(
      id: id ?? this.id,
      name: name ?? this.name,
      isMain: isMain ?? this.isMain,
      isAlive: isAlive ?? this.isAlive,
      microtaskQueue: microtaskQueue ?? this.microtaskQueue,
      eventQueue: eventQueue ?? this.eventQueue,
      currentStep: currentStep ?? this.currentStep,
      parentIsolateId: parentIsolateId ?? this.parentIsolateId,
      childIsolateIds: childIsolateIds ?? this.childIsolateIds,
    );
  }
}

/// Represents the current execution state
enum ExecutionStatus {
  idle,
  running,
  paused,
  stepped,
  completed,
  error,
}

/// Represents a breakpoint
@immutable
class Breakpoint {
  final String id;
  final int lineNumber;
  final String? condition;
  final bool isEnabled;
  final int hitCount;

  const Breakpoint({
    required this.id,
    required this.lineNumber,
    this.condition,
    this.isEnabled = true,
    this.hitCount = 0,
  });

  Breakpoint copyWith({
    String? id,
    int? lineNumber,
    String? condition,
    bool? isEnabled,
    int? hitCount,
  }) {
    return Breakpoint(
      id: id ?? this.id,
      lineNumber: lineNumber ?? this.lineNumber,
      condition: condition ?? this.condition,
      isEnabled: isEnabled ?? this.isEnabled,
      hitCount: hitCount ?? this.hitCount,
    );
  }
}

/// Represents an execution step for visualization
@immutable
class ExecutionStep {
  final int stepNumber;
  final int lineNumber;
  final String code;
  final String action;
  final String explanation;
  final List<Scope> scopes;
  final List<StackFrame> callStack;
  final Map<String, HeapObject> heap;
  final List<EventLoopTask> microtaskQueue;
  final List<EventLoopTask> eventQueue;
  final IsolateInfo isolate;
  final ExecutionStatus status;
  final String? error;
  final Map<String, Variable> allVariables;
  final List<VariableChange> variableChanges;

  const ExecutionStep({
    required this.stepNumber,
    required this.lineNumber,
    required this.code,
    required this.action,
    required this.explanation,
    required this.scopes,
    required this.callStack,
    required this.heap,
    required this.microtaskQueue,
    required this.eventQueue,
    required this.isolate,
    required this.status,
    this.error,
    required this.allVariables,
    required this.variableChanges,
  });

  ExecutionStep copyWith({
    int? stepNumber,
    int? lineNumber,
    String? code,
    String? action,
    String? explanation,
    List<Scope>? scopes,
    List<StackFrame>? callStack,
    Map<String, HeapObject>? heap,
    List<EventLoopTask>? microtaskQueue,
    List<EventLoopTask>? eventQueue,
    IsolateInfo? isolate,
    ExecutionStatus? status,
    String? error,
    Map<String, Variable>? allVariables,
    List<VariableChange>? variableChanges,
  }) {
    return ExecutionStep(
      stepNumber: stepNumber ?? this.stepNumber,
      lineNumber: lineNumber ?? this.lineNumber,
      code: code ?? this.code,
      action: action ?? this.action,
      explanation: explanation ?? this.explanation,
      scopes: scopes ?? this.scopes,
      callStack: callStack ?? this.callStack,
      heap: heap ?? this.heap,
      microtaskQueue: microtaskQueue ?? this.microtaskQueue,
      eventQueue: eventQueue ?? this.eventQueue,
      isolate: isolate ?? this.isolate,
      status: status ?? this.status,
      error: error ?? this.error,
      allVariables: allVariables ?? this.allVariables,
      variableChanges: variableChanges ?? this.variableChanges,
    );
  }
}

/// Represents a change in a variable's value
@immutable
class VariableChange {
  final String variableName;
  final dynamic oldValue;
  final dynamic newValue;
  final int stepNumber;
  final ChangeType changeType;

  const VariableChange({
    required this.variableName,
    required this.oldValue,
    required this.newValue,
    required this.stepNumber,
    required this.changeType,
  });

  String get description {
    switch (changeType) {
      case ChangeType.created:
        return 'Created: $variableName = $newValue';
      case ChangeType.modified:
        return 'Modified: $variableName: $oldValue → $newValue';
      case ChangeType.deleted:
        return 'Deleted: $variableName (was $oldValue)';
    }
  }
}

/// Type of variable change
enum ChangeType {
  created,
  modified,
  deleted,
}
