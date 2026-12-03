import 'package:flutter/material.dart';

enum AlertType { info, warning, error }

class AlertBanner extends StatelessWidget {
  final String message;
  final AlertType type;
  final IconData icon;

  const AlertBanner({
    super.key,
    required this.message,
    required this.type,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final color = _getColor();
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: color.withOpacity(0.4),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Color _getColor() {
    switch (type) {
      case AlertType.info:
        return const Color(0xFF00B4D8);
      case AlertType.warning:
        return const Color(0xFFFF9F1C);
      case AlertType.error:
        return const Color(0xFFFF6B6B);
    }
  }
}
