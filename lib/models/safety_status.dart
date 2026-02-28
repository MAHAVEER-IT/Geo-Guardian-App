/// User's current safety level based on proximity to danger zones
enum SafetyStatus { safe, warning, danger }

extension SafetyStatusExtension on SafetyStatus {
  String get displayText {
    switch (this) {
      case SafetyStatus.safe:
        return 'SAFE';
      case SafetyStatus.warning:
        return 'WARNING';
      case SafetyStatus.danger:
        return 'DANGER!';
    }
  }

  String get message {
    switch (this) {
      case SafetyStatus.safe:
        return 'You are safe';
      case SafetyStatus.warning:
        return 'Approaching danger zone!';
      case SafetyStatus.danger:
        return 'DANGER ZONE!';
    }
  }

  bool get requiresAlert {
    return this == SafetyStatus.warning || this == SafetyStatus.danger;
  }

  bool get isCritical {
    return this == SafetyStatus.danger;
  }
}
