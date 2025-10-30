// lib/actionable_repository.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'actionable_provider.dart'; // Import our models and filter provider

class ActionableRepository {
  Future<List<ActionableItem>> fetchActionableItems({required String filter}) async {
    print("Fetching actionable items for filter: '$filter'...");
    await Future.delayed(const Duration(milliseconds: 700));

    List<Map<String, dynamic>> responseData;
    switch (filter) {
      case 'Rental':
        responseData = _dummyRentalItems;
        break;
      case 'Off Plan':
        responseData = _dummyOffPlanItems;
        break;
      default:
        responseData = _dummyAllItems;
    }
    
    print("Data received for '$filter', parsing...");
    return responseData.map((json) => ActionableItem.fromJson(json)).toList();
  }

  // --- Dummy Data ---
  final List<Map<String, dynamic>> _dummyAllItems = [
    {
      "propertyName": "Emaar Heights", "name": "Varun Chopra", "installmentsPending": "AED 35,253", "status": "Over Due", "type": "Rental"
    },
    {
      "propertyName": "Emaar Heights", "name": "Jessica Ray", "installmentsPending": "AED 1,25,253", "status": "Over Due", "type": "Off Plan"
    },
  ];

  final List<Map<String, dynamic>> _dummyRentalItems = [
    {
      "propertyName": "Emaar Heights", "name": "Varun Chopra", "installmentsPending": "AED 35,253", "status": "Over Due", "type": "Rental"
    },
     {
      "propertyName": "Downtown Views", "name": "Mohammed Ali", "installmentsPending": "AED 4,55,253", "status": "Over Due", "type": "Rental"
    },
  ];

  final List<Map<String, dynamic>> _dummyOffPlanItems = [
    {
      "propertyName": "Emaar Heights", "name": "Jessica Ray", "installmentsPending": "AED 1,25,253", "status": "Over Due", "type": "Off Plan"
    },
    {
      "propertyName": "Arabian Ranches III", "name": "Emily White", "installmentsPending": "AED 25,253", "status": "Over Due", "type": "Off Plan"
    },
  ];

 Future<CustomerDetails> fetchItemDetails({required String itemId}) async {
    print("Fetching details for item ID: '$itemId'...");
    await Future.delayed(const Duration(milliseconds: 900));

    // In a real app, the ID would be used to fetch specific data.
    // Here, we just return the same detailed dummy data regardless of ID.
    return CustomerDetails.fromJson(_dummyDetailsResponse);
  }
  
  final Map<String, dynamic> _dummyDetailsResponse = {
    "propertyName": "Emaar Heights",
    "developerName": "By Emaar Properties",
    "imageUrl": "https://images.unsplash.com/photo-1582407947304-fd86f028f716?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=1992&q=80",
    "tenantName": "Varun Chopra",
    "installmentsPending": "52",
    "propertyType": "Rental",
    "status": "Over Due",
    "amountPaid": "AED 23,356",
    "amountPending": "AED 35,356",
    "pdfFileName": "Rental Agreement.pdf",
    "pdfFileSize": "2.5 MB",
    "agreementValidity": "Agreement Valid till 20th Oct 2027"
  };

}

// --- Riverpod Providers ---
final actionableRepoProvider = Provider((ref) => ActionableRepository());

final actionableDataProvider = FutureProvider<List<ActionableItem>>((ref) {
  final filter = ref.watch(actionableFilterProvider);
  final repo = ref.watch(actionableRepoProvider);
  return repo.fetchActionableItems(filter: filter);
});


// lib/actionable_repository.dart
// ... existing imports and code

// --- NEW DATA MODEL ---
@immutable
class CustomerDetails {
  final String propertyName;
  final String developerName;
  final String imageUrl;
  final String tenantName;
  final String installmentsPending;
  final String propertyType;
  final String status;
  final String amountPaid;
  final String amountPending;
  final String pdfFileName;
  final String pdfFileSize;
  final String agreementValidity;

  const CustomerDetails({
    required this.propertyName, required this.developerName, required this.imageUrl,
    required this.tenantName, required this.installmentsPending, required this.propertyType,
    required this.status, required this.amountPaid, required this.amountPending,
    required this.pdfFileName, required this.pdfFileSize, required this.agreementValidity,
  });

  factory CustomerDetails.fromJson(Map<String, dynamic> json) {
    return CustomerDetails(
      propertyName: json['propertyName'], developerName: json['developerName'],
      imageUrl: json['imageUrl'], tenantName: json['tenantName'],
      installmentsPending: json['installmentsPending'], propertyType: json['propertyType'],
      status: json['status'], amountPaid: json['amountPaid'],
      amountPending: json['amountPending'], pdfFileName: json['pdfFileName'],
      pdfFileSize: json['pdfFileSize'], agreementValidity: json['agreementValidity'],
    );
  }
}


final customerDetailsProvider = FutureProvider.family<CustomerDetails, String>((ref, itemId) {
  final repo = ref.watch(actionableRepoProvider);
  return repo.fetchItemDetails(itemId: itemId);
});