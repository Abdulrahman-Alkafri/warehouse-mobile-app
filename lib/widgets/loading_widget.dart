import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class LoadingWidget extends StatelessWidget {
  final String? message;
  final bool showLogo;
  
  const LoadingWidget({
    super.key,
    this.message,
    this.showLogo = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (showLogo) ...[
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(
                Icons.inventory_2_outlined,
                size: 40,
                color: Colors.white,
              ),
            ).animate(
              onPlay: (controller) => controller.repeat(),
            ).rotate(duration: 2000.ms),
            
            const SizedBox(height: 24),
          ],
          
          // Loading indicator
          Container(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(
                isDark ? Colors.white : AppTheme.primaryBlue,
              ),
            ),
          ).animate(
            onPlay: (controller) => controller.repeat(),
          ).scale(
            duration: 1000.ms,
            begin: const Offset(0.8, 0.8),
            end: const Offset(1.2, 1.2),
          ).then().scale(
            duration: 1000.ms,
            begin: const Offset(1.2, 1.2),
            end: const Offset(0.8, 0.8),
          ),
          
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style: GoogleFonts.inter(
                fontSize: 16,
                color: (isDark ? Colors.white : Colors.black87).withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ).animate(
              onPlay: (controller) => controller.repeat(),
            ).fadeIn(duration: 1000.ms).then().fadeOut(duration: 1000.ms),
          ],
        ],
      ),
    );
  }
}

class ShimmerCard extends StatelessWidget {
  final double? width;
  final double? height;
  
  const ShimmerCard({
    super.key,
    this.width,
    this.height = 80,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey[300],
        borderRadius: BorderRadius.circular(12),
      ),
    ).animate(
      onPlay: (controller) => controller.repeat(),
    ).shimmer(
      duration: 1500.ms,
      color: isDark ? Colors.white.withOpacity(0.1) : Colors.white,
    );
  }
}

class LoadingCardsList extends StatelessWidget {
  final int itemCount;
  
  const LoadingCardsList({
    super.key,
    this.itemCount = 5,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          child: ShimmerCard(height: 120)
              .animate(delay: (index * 100).ms)
              .fadeIn(duration: 600.ms)
              .slideY(begin: 0.3, end: 0),
        );
      },
    );
  }
}