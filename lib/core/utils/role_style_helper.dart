import 'package:flutter/material.dart';

class RoleStyleHelper {
  static BoxDecoration getProfileBorder(String role) {
    final normalizedRole = role.toLowerCase().trim();

    switch (normalizedRole) {
      case 'owner':
        return BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [
              Color(0xFFFFD700), // Gold
              Color(0xFFFFA500), // Orange Gold
              Color(0xFFB8860B), // Dark Gold
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: Colors.transparent, width: 3),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFD700).withValues(alpha: 0.5),
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ],
        );

      case 'expert':
        return BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.cyanAccent, width: 3),
          boxShadow: [
            BoxShadow(
              color: Colors.cyanAccent.withValues(alpha: 0.4),
              blurRadius: 12,
              spreadRadius: 2,
            ),
          ],
        );

      case 'student':
      default:
        // Check if it's a known generic role, otherwise default to student style
        return BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white24, // Subtle white border
            width: 2,
          ),
          // No heavy shadow for students
        );
    }
  }

  static Color getRoleColor(String role) {
    final normalizedRole = role.toLowerCase().trim();
    switch (normalizedRole) {
      case 'owner':
        return const Color(0xFFFFD700);
      case 'expert':
        return Colors.cyanAccent;
      case 'student':
      default:
        return Colors.blueAccent;
    }
  }
}
