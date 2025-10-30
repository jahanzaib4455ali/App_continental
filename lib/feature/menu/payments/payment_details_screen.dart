// lib/payment_details_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_svg/flutter_svg.dart'; // For the PDF icon
import 'payment_details_provider.dart';

class PaymentDetailsScreen extends ConsumerWidget {
  final String paymentId;
  const PaymentDetailsScreen({super.key, required this.paymentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailsAsync = ref.watch(paymentDetailsProvider(paymentId));

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: Text('Payment Details', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: detailsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.red))),
        data: (details) => ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildHeader(details),
            const SizedBox(height: 32),
            _buildDetailsGrid(details),
            const SizedBox(height: 32),
            _buildPaymentProofSection(details),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(PaymentDetails details) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(details.propertyName, style: GoogleFonts.inter(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(details.developerName, style: GoogleFonts.inter(color: Colors.grey[400], fontSize: 16)),
      ],
    );
  }

  Widget _buildDetailsGrid(PaymentDetails details) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _InfoColumn(title: 'Property Type', value: details.propertyType),
            _InfoColumn(title: 'Installment Number', value: details.installmentNumber),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _InfoColumn(title: 'Installment Amount', value: details.installmentAmount),
            _InfoColumn(title: 'Installment Date', value: details.installmentDate),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _InfoColumn(title: 'Mode of Payment', value: details.modeOfPayment),
            _InfoColumn(title: 'Installment Date', value: details.installmentDate),
          ],
        ),
      ],
    );
  }

  Widget _buildPaymentProofSection(PaymentDetails details) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Payment Proof', style: GoogleFonts.inter(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.grey[900], borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              SvgPicture.asset('assets/images/pdf.svg', height: 40), // Make sure you have a PDF icon
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(details.paymentProofFile, style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(details.paymentProofSize, style: GoogleFonts.inter(color: Colors.grey[500], fontSize: 12)),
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
}

// Reusable helper widget for displaying info
class _InfoColumn extends StatelessWidget {
  final String title;
  final String value;
  const _InfoColumn({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: GoogleFonts.inter(color: Colors.grey[500], fontSize: 14)),
        const SizedBox(height: 6),
        Text(value, style: GoogleFonts.inter(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
      ],
    );
  }
}