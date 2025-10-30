// lib/payment_details_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';

// --- 1. Data Model ---
@immutable
class PaymentDetails {
  final String propertyName;
  final String developerName;
  final String propertyType;
  final String installmentNumber;
  final String installmentAmount;
  final String installmentDate;
  final String modeOfPayment;
  final String paymentProofFile;
  final String paymentProofSize;
  final String agreementValidity;

  const PaymentDetails({
    required this.propertyName,
    required this.developerName,
    required this.propertyType,
    required this.installmentNumber,
    required this.installmentAmount,
    required this.installmentDate,
    required this.modeOfPayment,
    required this.paymentProofFile,
    required this.paymentProofSize,
    required this.agreementValidity,
  });

  factory PaymentDetails.fromJson(Map<String, dynamic> json) {
    return PaymentDetails(
      propertyName: json['propertyName'],
      developerName: json['developerName'],
      propertyType: json['propertyType'],
      installmentNumber: json['installmentNumber'],
      installmentAmount: json['installmentAmount'],
      installmentDate: json['installmentDate'],
      modeOfPayment: json['modeOfPayment'],
      paymentProofFile: json['paymentProofFile'],
      paymentProofSize: json['paymentProofSize'],
      agreementValidity: json['agreementValidity'],
    );
  }
}

// --- 2. Repository ---
class PaymentDetailsRepository {
  Future<PaymentDetails> fetchPaymentDetails({required String paymentId}) async {
    print("Fetching details for payment ID: '$paymentId'...");
    await Future.delayed(const Duration(milliseconds: 800)); // Simulate network call

    // In a real app, you would use the paymentId to fetch specific data.
    // For this example, we return the same dummy data for any ID.
    return PaymentDetails.fromJson(_dummyDetailsResponse);
  }

  final Map<String, dynamic> _dummyDetailsResponse = {
    "propertyName": "Shobha Trees",
    "developerName": "By Shobha Realties",
    "propertyType": "Off Plan",
    "installmentNumber": "23",
    "installmentAmount": "AED 23,356",
    "installmentDate": "12/12/26",
    "modeOfPayment": "Cheque",
    "paymentProofFile": "Payment.pdf",
    "paymentProofSize": "2.5 MB",
    "agreementValidity": "Agreement Valid till 20th Oct 2027"
  };
}

// --- 3. Riverpod Providers ---
final paymentDetailsRepoProvider = Provider((ref) => PaymentDetailsRepository());

final paymentDetailsProvider = FutureProvider.family<PaymentDetails, String>((ref, paymentId) {
  final repo = ref.watch(paymentDetailsRepoProvider);
  return repo.fetchPaymentDetails(paymentId: paymentId);
});