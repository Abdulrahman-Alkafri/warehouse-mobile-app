import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../models/shipment_model.dart';
import '../../providers/shipments_provider.dart';
import '../../providers/auth_provider.dart';
import 'shipment_detail_screen.dart';

class ShipmentsScreen extends ConsumerStatefulWidget {
  final bool showIncomingOnly;
  
  const ShipmentsScreen({
    super.key,
    this.showIncomingOnly = false,
  });

  @override
  ConsumerState<ShipmentsScreen> createState() => _ShipmentsScreenState();
}

class _ShipmentsScreenState extends ConsumerState<ShipmentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authState = ref.watch(authProvider);
    final shipmentsState = ref.watch(shipmentsProvider);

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
              _buildHeader(context, isDark),
              
              // Tab Bar
              _buildTabBar(isDark),
              
              // Content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // My Shipments Tab
                    _buildShipmentsList(
                      context,
                      shipmentsState.myShipments,
                      'My Assigned Shipments',
                      'No shipments assigned to you yet',
                      isDark,
                      authState.user?.id,
                    ),
                    
                    // All Shipments Tab
                    _buildShipmentsList(
                      context,
                      widget.showIncomingOnly 
                        ? shipmentsState.allShipments.where((shipment) => shipment.isIncoming).toList()
                        : shipmentsState.allShipments,
                      widget.showIncomingOnly ? 'Incoming Shipments' : 'All Shipments',
                      widget.showIncomingOnly 
                        ? 'No incoming shipments at the moment'
                        : 'No shipments available',
                      isDark,
                      authState.user?.id,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => ref.read(shipmentsProvider.notifier).refresh(),
        backgroundColor: AppTheme.accentTeal,
        child: const Icon(Icons.refresh, color: Colors.white),
      ).animate()
        .scale(duration: 600.ms, delay: 1000.ms),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(
              Icons.arrow_back_ios,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.showIncomingOnly ? 'Incoming Shipments' : 'Shipments',
                  style: GoogleFonts.inter(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ).animate()
                  .fadeIn(duration: 600.ms)
                  .slideX(begin: -0.3, end: 0),
                
                Text(
                  'Manage your storage tasks',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    color: (isDark ? Colors.white : Colors.black87).withOpacity(0.7),
                  ),
                ).animate()
                  .fadeIn(duration: 600.ms, delay: 200.ms)
                  .slideX(begin: -0.3, end: 0),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar(bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          gradient: AppTheme.secondaryGradient,
          borderRadius: BorderRadius.circular(8),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelStyle: GoogleFonts.inter(
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontWeight: FontWeight.w500,
          fontSize: 14,
        ),
        labelColor: Colors.white,
        unselectedLabelColor: isDark ? Colors.white.withOpacity(0.7) : Colors.black54,
        tabs: const [
          Tab(text: 'My Shipments'),
          Tab(text: 'All Shipments'),
        ],
      ),
    ).animate()
      .fadeIn(duration: 600.ms, delay: 400.ms)
      .slideY(begin: -0.3, end: 0);
  }

  Widget _buildShipmentsList(
    BuildContext context,
    List<ShipmentModel> shipments,
    String title,
    String emptyMessage,
    bool isDark,
    String? currentUserId,
  ) {
    if (shipments.isEmpty) {
      return _buildEmptyState(emptyMessage, isDark);
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(shipmentsProvider.notifier).refresh(),
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: shipments.length,
        itemBuilder: (context, index) {
          final shipment = shipments[index];
          return _buildShipmentCard(context, shipment, isDark, currentUserId)
              .animate(delay: (index * 100).ms)
              .fadeIn(duration: 600.ms)
              .slideY(begin: 0.3, end: 0);
        },
      ),
    );
  }

  Widget _buildEmptyState(String message, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.local_shipping_outlined,
            size: 80,
            color: (isDark ? Colors.white : Colors.black87).withOpacity(0.3),
          ).animate()
            .scale(duration: 800.ms, curve: Curves.elasticOut),
          
          const SizedBox(height: 16),
          
          Text(
            message,
            style: GoogleFonts.inter(
              fontSize: 16,
              color: (isDark ? Colors.white : Colors.black87).withOpacity(0.6),
            ),
            textAlign: TextAlign.center,
          ).animate()
            .fadeIn(duration: 600.ms, delay: 200.ms),
        ],
      ),
    );
  }

  Widget _buildShipmentCard(BuildContext context, ShipmentModel shipment, bool isDark, String? currentUserId) {
    final isMyShipment = shipment.assignedStorerId == currentUserId;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ShipmentDetailScreen(shipment: shipment),
            ),
          ),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withOpacity(0.1) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isMyShipment 
                  ? AppTheme.accentTeal.withOpacity(0.3)
                  : Colors.white.withOpacity(0.2),
                width: isMyShipment ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                shipment.shipmentNumber,
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              if (isMyShipment) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    gradient: AppTheme.secondaryGradient,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    'ASSIGNED',
                                    style: GoogleFonts.inter(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            shipment.supplierName,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: (isDark ? Colors.white : Colors.black87).withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _buildStatusBadge(shipment.statusDisplay, shipment.status, isDark),
                        if (shipment.isUrgent) ...[
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'URGENT',
                              style: GoogleFonts.inter(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Items and Details
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${shipment.items.length} items',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat('MMM dd, yyyy').format(shipment.createdAt),
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: (isDark ? Colors.white : Colors.black87).withOpacity(0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (shipment.expectedDate != null) ...[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Expected',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: (isDark ? Colors.white : Colors.black87).withOpacity(0.6),
                            ),
                          ),
                          Text(
                            DateFormat('MMM dd').format(shipment.expectedDate!),
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
                
                if (shipment.notes != null && shipment.notes!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.accentTeal.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.note,
                          size: 16,
                          color: AppTheme.accentTeal,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            shipment.notes!,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: AppTheme.accentTeal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String displayStatus, String status, bool isDark) {
    Color badgeColor;
    switch (status.toUpperCase()) {
      case 'IN_TRANSIT':
        badgeColor = Colors.blue;
        break;
      case 'ARRIVED':
        badgeColor = Colors.orange;
        break;
      case 'STORING':
        badgeColor = AppTheme.accentTeal;
        break;
      case 'STORED':
        badgeColor = Colors.green;
        break;
      case 'CANCELLED':
        badgeColor = Colors.red;
        break;
      default:
        badgeColor = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        displayStatus.toUpperCase(),
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: badgeColor,
        ),
      ),
    );
  }
}