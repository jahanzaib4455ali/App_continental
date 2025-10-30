// lib/portfolio_screen.dart
import 'package:continental/feature/portfolio/portfolio_model.dart';
import 'package:continental/feature/portfolio/portfolio_res.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'portfolioPro.dart'; 




class PortfolioScreen extends ConsumerWidget {
  const PortfolioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedFilter = ref.watch(selectedFilterProvider);

    final portfolioDataAsync = ref.watch(portfolioDataProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(

        child: portfolioDataAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Error: $err')),
          data: (pageData){
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDashboardHeader(),
                    const SizedBox(height: 12),
                    _buildStatsGrid(stats: pageData.stats),
                    const SizedBox(height: 12),
                    _buildPortfolioHeader(context),
                    const SizedBox(height: 12),
                    _buildSearchAndFilters(context, ref),
                    const SizedBox(height: 12),
                    _buildPortfolioList(items: pageData.portfolioItems),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // Header: "Dashboard" and Logo
  Widget _buildDashboardHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Dashboard',
          style: GoogleFonts.inter(
              color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        ),
        SvgPicture.asset('assets/images/applogo.svg', height: 30),
      ],
    );
  }

  // Grid of statistics cards
  Widget _buildStatsGrid({required DashboardStats stats}) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 2.0,
      children:  [
        _StatCard(title: 'Total Properties Rented', value: stats.totalPropertiesRented),
        _StatCard(title: 'Rentals Due', value: stats.rentalsDue),
        _StatCard(title: 'Rental Amount Due', value: stats.rentalAmountDue),
        _StatCard(title: 'Vacant Properties', value: stats.vacantProperties),
        _StatCard(title: 'Total Off Plan Properties', value: stats.totalOffPlanProperties),
        _StatCard(title: 'ROI', value: stats.roi, valueColor: Colors.greenAccent),
      ],
    );
  }

  // Header: "Portfolio" and "+ Add" button
  Widget _buildPortfolioHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Portfolio',
          style: GoogleFonts.inter(
              color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
        ),
        ElevatedButton.icon(
          onPressed: () {
             context.pushNamed('add-property');
          },
          icon: const Icon(Icons.add, color: Colors.black),
          label: Text(
            'Add',
            style: GoogleFonts.inter(
                color: Colors.black, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        )
      ],
    );
  }

  // Search bar and filter chips
  Widget _buildSearchAndFilters(BuildContext context, WidgetRef ref) {
    final selectedFilter = ref.watch(selectedFilterProvider);

    return Column(
      children: [
        TextField(
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Search For Tenants, Properties',
            hintStyle: TextStyle(color: Colors.grey[600]),
            filled: true,
            fillColor: Colors.grey[900],
            prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.0),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _FilterChip(
              label: 'All',
              isSelected: selectedFilter == 'All',
              onTap: () => ref.read(selectedFilterProvider.notifier).state = 'All',
            ),
            _FilterChip(
              label: 'Rental',
              isSelected: selectedFilter == 'Rental',
              onTap: () => ref.read(selectedFilterProvider.notifier).state = 'Rental',
            ),
            _FilterChip(
              label: 'Off Plan',
              isSelected: selectedFilter == 'Off Plan',
              onTap: () => ref.read(selectedFilterProvider.notifier).state = 'Off Plan',
            ),
          ],
        ),
      ],
    );
  }

  // The list of portfolio items
  Widget _buildPortfolioList({required List<PortfolioItem> items}) {
    // In a real app, this data would come from an API
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _PortfolioListItem(
          propertyName: item.propertyName,
          tenantName: item.tenantName,
          pendingAmount: item.pendingAmount,
          roi: item.roi,
          status: item.status,
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color valueColor;

  const _StatCard({
    required this.title,
    required this.value,
    this.valueColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(color: Colors.grey[400], fontSize: 12),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.inter(
                color: valueColor, fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

// Reusable widget for the filter chips
class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 6),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? Colors.yellow[700] : Colors.grey[900],
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              color: isSelected ? Colors.black : Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

class _PortfolioListItem extends StatelessWidget {
  final String propertyName;
  final String tenantName;
  final String pendingAmount;
  final String roi;
  final PortfolioStatus status;

  const _PortfolioListItem({
    required this.propertyName,
    required this.tenantName,
    required this.pendingAmount,
    required this.roi,
    required this.status,
  });

  Color _getStatusColor() {
    switch (status) {
      case PortfolioStatus.overDue:
        return Colors.redAccent;
      case PortfolioStatus.completed:
        return Colors.greenAccent;
      case PortfolioStatus.due:
        return Colors.yellow[700]!;
    }
  }

  String _getStatusText() {
    switch (status) {
      case PortfolioStatus.overDue:
        return 'Over Due';
      case PortfolioStatus.completed:
        return 'Completed';
      case PortfolioStatus.due:
        return 'Due';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    propertyName,
                    style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      border: Border.all(color: _getStatusColor()),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _getStatusText(),
                      style: GoogleFonts.inter(
                          color: _getStatusColor(),
                          fontWeight: FontWeight.bold,
                          fontSize: 12),
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.white),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _InfoColumn(title: 'Tenant Name', value: tenantName),
                  _InfoColumn(
                      title: 'Installments Pending', value: pendingAmount),
                  if (roi.isNotEmpty) _InfoColumn(title: 'ROI', value: roi),
                ],
              )
            ],
          ),
        ),
        Divider(color: Colors.grey[800]),
      ],
    );
  }
}

// Helper widget for the info columns in the portfolio list item
class _InfoColumn extends StatelessWidget {
  final String title;
  final String value;

  const _InfoColumn({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.inter(color: Colors.grey[500], fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.inter(
              color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}