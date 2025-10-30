// lib/customer_details_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'actionable_repository.dart'; // Import for the provider and model

class CustomerDetailsScreen extends ConsumerWidget {
  final String itemId;
  const CustomerDetailsScreen({super.key, required this.itemId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Use the .family provider by passing the itemId
    final detailsAsync = ref.watch(customerDetailsProvider(itemId));

    return Scaffold(
      backgroundColor: Colors.black,
      body: detailsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.red))),
        data: (details) => Stack(
          children: [
            // Main scrollable content
            CustomScrollView(
              slivers: [
                _buildSliverAppBar(details),
                SliverList(
                  delegate: SliverChildListDelegate(
                    [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildRentalDetailsSection(details),
                            const SizedBox(height: 30),
                            _buildRentalAgreementSection(details),
                            const SizedBox(height: 200), // Space for the floating buttons
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            // Floating action buttons at the bottom
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  SliverAppBar _buildSliverAppBar(CustomerDetails details) {
    return SliverAppBar(
      expandedHeight: 250.0,
      backgroundColor: Colors.black,
      pinned: true,
      leading: Row(
   children: [
    IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: (){},
      ),
      Text('Details', style: GoogleFonts.inter( color: Colors.white))
   ],
      ),
      flexibleSpace: FlexibleSpaceBar(
        // title: Text('Details', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: Colors.white)),
        background: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              details.imageUrl,
              fit: BoxFit.cover,
            ),
            // Gradient overlay for better text visibility
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.black, Colors.transparent],
                  begin: Alignment.bottomCenter,
                  end: Alignment.center,
                ),
              ),
            ),
            // Property Name and Developer
            Positioned(
              bottom: 20,
              left: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(details.propertyName, style: GoogleFonts.inter(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(details.developerName, style: GoogleFonts.inter(color: Colors.white70, fontSize: 14)),
                ],
              ),
            ),
          ],
        ),
        expandedTitleScale: 1.8,
      ),
    );
  }

  Widget _buildRentalDetailsSection(CustomerDetails details) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Rental Details', style: GoogleFonts.inter(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _InfoColumn(title: 'Tenant Name', value: details.tenantName),
            _InfoColumn(title: 'Installments Pending', value: details.installmentsPending),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _InfoColumn(title: 'Property Type', value: details.propertyType),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Status', style: GoogleFonts.inter(color: Colors.grey[500], fontSize: 12)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(border: Border.all(color: Colors.redAccent), borderRadius: BorderRadius.circular(20)),
                  child: Text(details.status, style: GoogleFonts.inter(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 12)),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height:12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _InfoColumn(title: 'Amount Paid', value: details.amountPaid),
            _InfoColumn(title: 'Amount Pending', value: details.amountPending),
          ],
        ),
      ],
    );
  }

  Widget _buildRentalAgreementSection(CustomerDetails details) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Rental Agreement', style: GoogleFonts.inter(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.grey[900], borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              SvgPicture.asset('assets/images/pdf.svg', height: 40), // Make sure you have a PDF icon SVG
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(details.pdfFileName, style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(details.pdfFileSize, style: GoogleFonts.inter(color: Colors.grey[500], fontSize: 12)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(details.agreementValidity, style: GoogleFonts.inter(color: Colors.grey[500], fontSize: 12)),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
        color: Colors.black.withOpacity(0.8),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow[700], padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                  child: Text('Call the Tenant', style: GoogleFonts.inter(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(side: BorderSide(color: Colors.grey[700]!), padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                  child: Text('Remind Using Email', style: GoogleFonts.inter(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Reusable helper widget
class _InfoColumn extends StatelessWidget {
  final String title;
  final String value;
  const _InfoColumn({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: GoogleFonts.inter(color: Colors.grey[500], fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: GoogleFonts.inter(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
