import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../models/shipment_model.dart';

class ShipmentDetailScreen extends StatelessWidget {
  final ShipmentModel shipment;

  const ShipmentDetailScreen({
    super.key,
    required this.shipment,
  });

  @override
  Widget build(BuildContext context) {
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
              _buildHeader(context, isDark),
              
              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Shipment Info Card
                      _buildShipmentInfoCard(isDark),
                      
                      const SizedBox(height: 20),
                      
                      // Items List
                      _buildItemsList(isDark),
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
                  shipment.shipmentNumber,
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ).animate()
                  .fadeIn(duration: 600.ms)
                  .slideX(begin: -0.3, end: 0),
                
                Text(
                  shipment.supplierName,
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

  Widget _buildShipmentInfoCard(bool isDark) {
    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Shipment Details',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              _buildStatusBadge(shipment.statusDisplay, shipment.status, isDark),
            ],
          ),
          
          const SizedBox(height: 16),
          
          _buildInfoRow('Created', DateFormat('MMM dd, yyyy HH:mm').format(shipment.createdAt), isDark),
          
          if (shipment.expectedDate != null) ...[
            const SizedBox(height: 8),
            _buildInfoRow(
              'Expected Date', 
              DateFormat('MMM dd, yyyy HH:mm').format(shipment.expectedDate!),
              isDark,
            ),
          ],
          
          const SizedBox(height: 8),
          _buildInfoRow('Priority', shipment.priority, isDark),
          
          const SizedBox(height: 8),
          _buildInfoRow('Items Count', '${shipment.items.length}', isDark),
          
          if (shipment.notes != null && shipment.notes!.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.accentTeal.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Notes',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.accentTeal,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    shipment.notes!,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppTheme.accentTeal,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    ).animate()
      .fadeIn(duration: 600.ms, delay: 400.ms)
      .slideY(begin: 0.3, end: 0);
  }

  Widget _buildInfoRow(String label, String value, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            color: (isDark ? Colors.white : Colors.black87).withOpacity(0.7),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildItemsList(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Items to Store',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ).animate()
          .fadeIn(duration: 600.ms, delay: 600.ms),
        
        const SizedBox(height: 16),
        
        ...shipment.items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          
          return _buildItemCard(item, isDark)
              .animate(delay: (600 + index * 100).ms)
              .fadeIn(duration: 600.ms)
              .slideY(begin: 0.3, end: 0);
        }).toList(),
      ],
    );
  }

  Widget _buildItemCard(ShipmentItem item, bool isDark) {
    final progress = item.storeProgress;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.productName,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'SKU: ${item.productSku}',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: (isDark ? Colors.white : Colors.black87).withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${item.storedQuantity}/${item.quantity}',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: item.isFullyStored ? Colors.green : (isDark ? Colors.white : Colors.black87),
                ),
              ),
            ],
          ),
          
          if (item.assignedLocation != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.location_on,
                  size: 16,
                  color: AppTheme.accentTeal,
                ),
                const SizedBox(width: 4),
                Text(
                  'Assigned: ${item.assignedLocation}',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: AppTheme.accentTeal,
                  ),
                ),
              ],
            ),
          ],
          
          if (item.currentLocation != null) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.place,
                  size: 16,
                  color: Colors.green,
                ),
                const SizedBox(width: 4),
                Text(
                  'Current: ${item.currentLocation}',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ],
          
          if (progress > 0) ...[
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey.withOpacity(0.3),
              valueColor: AlwaysStoppedAnimation<Color>(
                item.isFullyStored ? Colors.green : AppTheme.accentTeal,
              ),
            ),
          ],
        ],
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        displayStatus.toUpperCase(),
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: badgeColor,
        ),
      ),
    );
  }
}