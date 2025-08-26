import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/shipment_model.dart';
import '../../services/shipment_service.dart';
import '../../theme/app_theme.dart';

class MyTasksScreen extends ConsumerStatefulWidget {
  const MyTasksScreen({super.key});

  @override
  ConsumerState<MyTasksScreen> createState() => _MyTasksScreenState();
}

class _MyTasksScreenState extends ConsumerState<MyTasksScreen> {
  bool _isLoading = false;

  Future<void> _markAsStored(ShipmentModel shipment) async {
    if (_isLoading) return;
    
    setState(() => _isLoading = true);
    
    try {
      final shipmentService = ref.read(shipmentServiceProvider);
      await shipmentService.markAsStored(shipment.id);
      
      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Shipment ${shipment.shipmentNumber} marked as stored!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        
        // Refresh the list
        ref.invalidate(assignedShipmentsProvider);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final shipmentsAsync = ref.watch(assignedShipmentsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Tasks',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => ref.invalidate(assignedShipmentsProvider),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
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
        child: shipmentsAsync.when(
          data: (shipments) => _buildShipmentsList(shipments, isDark),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => _buildErrorWidget(error.toString(), isDark),
        ),
      ),
    );
  }

  Widget _buildShipmentsList(List<ShipmentModel> shipments, bool isDark) {
    if (shipments.isEmpty) {
      return _buildEmptyState(isDark);
    }

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(assignedShipmentsProvider),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: shipments.length,
        itemBuilder: (context, index) {
          final shipment = shipments[index];
          return _buildShipmentCard(shipment, isDark);
        },
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.task_alt_outlined,
            size: 80,
            color: (isDark ? Colors.white : Colors.black87).withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No assigned tasks',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You have no shipments assigned to you at the moment',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: (isDark ? Colors.white : Colors.black87).withOpacity(0.6),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(String error, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 60,
            color: Colors.red.withOpacity(0.7),
          ),
          const SizedBox(height: 16),
          Text(
            'Error loading tasks',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.red,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: (isDark ? Colors.white : Colors.black87).withOpacity(0.6),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => ref.invalidate(assignedShipmentsProvider),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildShipmentCard(ShipmentModel shipment, bool isDark) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      color: isDark ? Colors.grey[850] : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: shipment.canMarkAsStored 
            ? AppTheme.accentTeal.withOpacity(0.3)
            : Colors.transparent,
          width: shipment.canMarkAsStored ? 2 : 0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shipment.shipmentNumber,
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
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
                _buildStatusBadge(shipment.statusDisplay, shipment.status),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Details
            Row(
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 16,
                  color: (isDark ? Colors.white : Colors.black87).withOpacity(0.6),
                ),
                const SizedBox(width: 8),
                Text(
                  '${shipment.items.length} items',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: (isDark ? Colors.white : Colors.black87).withOpacity(0.8),
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.schedule,
                  size: 16,
                  color: (isDark ? Colors.white : Colors.black87).withOpacity(0.6),
                ),
                const SizedBox(width: 4),
                Text(
                  DateFormat('MMM dd').format(shipment.createdAt),
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: (isDark ? Colors.white : Colors.black87).withOpacity(0.6),
                  ),
                ),
              ],
            ),
            
            // Action button for assigned shipments
            if (shipment.canMarkAsStored) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : () => _markAsStored(shipment),
                  icon: _isLoading 
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check_circle_outline),
                  label: Text(
                    _isLoading ? 'Marking as Stored...' : 'Mark as Stored (Done)',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentTeal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String displayStatus, String status) {
    Color badgeColor;
    switch (status.toUpperCase()) {
      case 'PENDING':
        badgeColor = Colors.orange;
        break;
      case 'ASSIGNED':
        badgeColor = AppTheme.accentTeal;
        break;
      case 'STORED':
        badgeColor = Colors.green;
        break;
      default:
        badgeColor = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: badgeColor.withOpacity(0.5)),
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