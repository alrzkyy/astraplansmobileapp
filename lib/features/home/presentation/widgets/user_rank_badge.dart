import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:glass_kit/glass_kit.dart';
import 'package:flutter_animate/flutter_animate.dart';

class UserRankBadge extends StatelessWidget {
  final String role;

  const UserRankBadge({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    final isOwner = role == 'Owner';

    if (isOwner) {
      return Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.purpleAccent.withValues(alpha: 0.3),
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
          borderRadius: BorderRadius.circular(20),
        ),
        child: GlassContainer.clearGlass(
          height: 32,
          width: 110,
          borderRadius: BorderRadius.circular(20),
          borderColor: Colors.purpleAccent.withValues(alpha: 0.5),
          gradient: LinearGradient(
            colors: [
              Colors.purple.withValues(alpha: 0.2),
              Colors.deepPurple.withValues(alpha: 0.1),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                    Icons
                        .stars_rounded, // or create a custom crown icon if needed
                    color: Colors.amber,
                    size: 16,
                  )
                  .animate(onPlay: (controller) => controller.repeat())
                  .shimmer(duration: 2000.ms, color: Colors.white),
              const SizedBox(width: 6),
              Text(
                "OWNER",
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Student Badge
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.cyanAccent.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.school_rounded, color: Colors.cyanAccent, size: 14),
          const SizedBox(width: 6),
          Text(
            "STUDENT",
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.cyanAccent,
            ),
          ),
        ],
      ),
    );
  }
}
