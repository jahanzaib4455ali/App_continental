// lib/payments_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter/foundation.dart';


enum PaymentType { offPlan, rental }

@immutable
class Payment {
  final String name;
  final String propertyName;
  final String amount;
  final PaymentType type;

  const Payment({
    required this.name,
    required this.propertyName,
    required this.amount,
    required this.type,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      name: json['name'],
      propertyName: json['propertyName'],
      amount: json['amount'],
      type: json['type'].toLowerCase() == 'rental' ? PaymentType.rental : PaymentType.offPlan,
    );
  }
}

// --- 2. Repository ---
class PaymentsRepository {
  Future<List<Payment>> fetchPayments({String searchQuery = ''}) async {
    print("Fetching payments with query: '$searchQuery'...");
    await Future.delayed(const Duration(milliseconds: 500)); // Simulate network delay

    // Filter the dummy data based on the search query
    var results = _dummyPayments
        .where((payment) =>
            payment['propertyName']
                .toString()
                .toLowerCase()
                .contains(searchQuery.toLowerCase()) ||
            payment['name']
                .toString()
                .toLowerCase()
                .contains(searchQuery.toLowerCase()))
        .toList();

    return results.map((json) => Payment.fromJson(json)).toList();
  }

  // Dummy data representing the full list of payments from the API
  final List<Map<String, dynamic>> _dummyPayments = [
    {"name": "Varun Chopra", "propertyName": "Emaar Heights", "amount": "AED 23,356", "type": "Off Plan"},
    {"name": "Jessica Ray", "propertyName": "Downtown Views", "amount": "AED 23,356", "type": "Rental"},
    {"name": "Mohammed Ali", "propertyName": "Marina Gate", "amount": "AED 23,356", "type": "Off Plan"},
    {"name": "Sophia Chen", "propertyName": "Creek Harbour", "amount": "AED 23,356", "type": "Off Plan"},
    {"name": "David Miller", "propertyName": "Arabian Ranches", "amount": "AED 23,356", "type": "Rental"},
  ];
}

// --- 3. Riverpod Providers ---

// Provider for the search query state
final paymentSearchQueryProvider = StateProvider<String>((ref) => '');

// Provider for the repository
final paymentsRepoProvider = Provider((ref) => PaymentsRepository());

// FutureProvider that fetches and filters the data
final paymentsProvider = FutureProvider<List<Payment>>((ref) {
  final searchQuery = ref.watch(paymentSearchQueryProvider);
  final repo = ref.watch(paymentsRepoProvider);
  return repo.fetchPayments(searchQuery: searchQuery);
});