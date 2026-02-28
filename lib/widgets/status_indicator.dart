import 'package:flutter/material.dart';
import '../models/safety_status.dart';

/// Simple circular status indicator showing safety status
class StatusIndicator extends StatelessWidget {
  final SafetyStatus safetyStatus;

  const StatusIndicator({super.key, required this.safetyStatus});

  @override
  Widget build(BuildContext context) {
    final statusText = safetyStatus.displayText;
    final statusIcon = _getStatusIcon();

    return Container(
      width: 220,
      height: 220,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(statusIcon, size: 80, color: _getIconColor()),
          const SizedBox(height: 16),
          Text(
            statusText,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w600,
              color: _getIconColor(),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getStatusIcon() {
    switch (safetyStatus) {
      case SafetyStatus.safe:
        return Icons.check_circle_outline;
      case SafetyStatus.warning:
        return Icons.error_outline;
      case SafetyStatus.danger:
        return Icons.cancel_outlined;
    }
  }

  Color _getIconColor() {
    switch (safetyStatus) {
      case SafetyStatus.safe:
        return const Color(0xFF4CAF50);
      case SafetyStatus.warning:
        return const Color(0xFFFF9800);
      case SafetyStatus.danger:
        return const Color(0xFFF44336);
    }
  }
}
