import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../models/user_model.dart';
import '../orders/orders_screen.dart';
import '../shipments/shipments_screen.dart';
import '../shipments/my_tasks_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark 
            ? const LinearGradient(
                colors: [Color(0xFF1A1A1A), Color(0xFF2D2D2D)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              )
            : const LinearGradient(
                colors: [Color(0xFFF8FAFC), Color(0xFFE2E8F0)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              _buildHeader(context, ref, user, isDark),
              
              // Main Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Welcome Section
                      _buildWelcomeSection(user, isDark),
                      
                      const SizedBox(height: 32),
                      
                      // Role-based Action Cards
                      _buildActionCards(context, user, isDark),
                      
                      const SizedBox(height: 32),
                      
                      // Quick Stats
                      _buildQuickStats(isDark),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref, UserModel user, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          // Profile Avatar
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Center(
              child: Text(
                user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ).animate()
            .scale(duration: 600.ms, curve: Curves.elasticOut),
          
          const SizedBox(width: 16),
          
          // User Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name.isEmpty ? 'Welcome!' : user.name,
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ).animate()
                  .fadeIn(duration: 600.ms, delay: 200.ms)
                  .slideX(begin: -0.3, end: 0),
                
                Text(
                  user.displayRole,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: (isDark ? Colors.white : Colors.black87).withOpacity(0.7),
                  ),
                ).animate()
                  .fadeIn(duration: 600.ms, delay: 400.ms)
                  .slideX(begin: -0.3, end: 0),
              ],
            ),
          ),
          
          // Theme Toggle
          IconButton(
            onPressed: () => ref.read(themeProvider.notifier).toggleTheme(),
            icon: Icon(
              isDark ? Icons.light_mode : Icons.dark_mode,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ).animate()
            .scale(duration: 600.ms, delay: 600.ms),
          
          // Logout Button
          IconButton(
            onPressed: () => ref.read(authProvider.notifier).logout(),
            icon: Icon(
              Icons.logout,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ).animate()
            .scale(duration: 600.ms, delay: 800.ms),
        ],
      ),
    );
  }

  Widget _buildWelcomeSection(UserModel user, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: user.userRole == UserRole.PICKER 
          ? AppTheme.primaryGradient 
          : AppTheme.secondaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                user.userRole == UserRole.PICKER 
                  ? Icons.shopping_cart_outlined 
                  : Icons.inventory_outlined,
                color: Colors.white,
                size: 32,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Good ${_getTimeGreeting()}!',
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Ready to ${user.userRole == UserRole.PICKER ? 'pick orders' : 'store shipments'}?',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate()
      .fadeIn(duration: 800.ms, delay: 200.ms)
      .slideY(begin: 0.3, end: 0);
  }

  Widget _buildActionCards(BuildContext context, UserModel user, bool isDark) {
    if (user.userRole == UserRole.PICKER) {
      return _buildPickerActions(context, isDark);
    } else {
      return _buildStorerActions(context, isDark);
    }
  }

  Widget _buildPickerActions(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ).animate()
          .fadeIn(duration: 600.ms, delay: 400.ms),
        
        const SizedBox(height: 16),
        
        _buildActionCard(
          context: context,
          title: 'View Orders',
          subtitle: 'Check assigned orders to pick',
          icon: Icons.list_alt,
          gradient: AppTheme.primaryGradient,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const OrdersScreen()),
          ),
          isDark: isDark,
        ).animate()
          .fadeIn(duration: 600.ms, delay: 600.ms)
          .slideX(begin: -0.3, end: 0),
        
        const SizedBox(height: 16),
        
        _buildActionCard(
          context: context,
          title: 'Urgent Orders',
          subtitle: 'Priority orders requiring immediate attention',
          icon: Icons.priority_high,
          gradient: AppTheme.warmGradient,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const OrdersScreen(showUrgentOnly: true)),
          ),
          isDark: isDark,
        ).animate()
          .fadeIn(duration: 600.ms, delay: 800.ms)
          .slideX(begin: -0.3, end: 0),
      ],
    );
  }

  Widget _buildStorerActions(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ).animate()
          .fadeIn(duration: 600.ms, delay: 400.ms),
        
        const SizedBox(height: 16),
        
        _buildActionCard(
          context: context,
          title: 'My Tasks',
          subtitle: 'Shipments assigned to you',
          icon: Icons.task_alt,
          gradient: AppTheme.primaryGradient,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const MyTasksScreen()),
          ),
          isDark: isDark,
        ).animate()
          .fadeIn(duration: 600.ms, delay: 600.ms)
          .slideX(begin: -0.3, end: 0),
        
        const SizedBox(height: 16),
        
        _buildActionCard(
          context: context,
          title: 'View Shipments',
          subtitle: 'Check shipments to store',
          icon: Icons.local_shipping,
          gradient: AppTheme.secondaryGradient,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ShipmentsScreen()),
          ),
          isDark: isDark,
        ).animate()
          .fadeIn(duration: 600.ms, delay: 800.ms)
          .slideX(begin: -0.3, end: 0),
        
        const SizedBox(height: 16),
        
        _buildActionCard(
          context: context,
          title: 'Incoming Shipments',
          subtitle: 'New arrivals requiring storage',
          icon: Icons.unarchive,
          gradient: AppTheme.warmGradient,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ShipmentsScreen(showIncomingOnly: true)),
          ),
          isDark: isDark,
        ).animate()
          .fadeIn(duration: 600.ms, delay: 1000.ms)
          .slideX(begin: -0.3, end: 0),
      ],
    );
  }

  Widget _buildActionCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Gradient gradient,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withOpacity(0.1) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: (isDark ? Colors.white : Colors.black87).withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: (isDark ? Colors.white : Colors.black87).withOpacity(0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickStats(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Today\'s Overview',
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ).animate()
          .fadeIn(duration: 600.ms, delay: 1000.ms),
        
        const SizedBox(height: 16),
        
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Completed',
                '24',
                Icons.check_circle,
                Colors.green,
                isDark,
              ).animate()
                .fadeIn(duration: 600.ms, delay: 1200.ms)
                .slideY(begin: 0.3, end: 0),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                'Pending',
                '8',
                Icons.pending,
                Colors.orange,
                isDark,
              ).animate()
                .fadeIn(duration: 600.ms, delay: 1400.ms)
                .slideY(begin: 0.3, end: 0),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: (isDark ? Colors.white : Colors.black87).withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  String _getTimeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning';
    if (hour < 17) return 'Afternoon';
    return 'Evening';
  }
}