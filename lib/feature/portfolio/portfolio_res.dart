// lib/portfolio_repository.dart
import 'package:continental/feature/portfolio/portfolioPro.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'portfolio_model.dart';

class PortfolioRepository {
  final Dio _dio = Dio();

  // UPDATED: The method now accepts the filter as a parameter.
  Future<PortfolioPageData> fetchPortfolioData({required String filter}) async {
    await Future.delayed(const Duration(milliseconds: 800));

    // In a real app, you would do:
    // final response = await _dio.get('https://yourapi.com/portfolio?filter=$filter');
    // return PortfolioPageData.fromJson(response.data);

    print("Data received for '$filter', parsing...");
    
    // UPDATED: We now select which list of items to return based on the filter.
    List<Map<String, dynamic>> portfolioItems;
    switch (filter) {
      case 'Rental':
        portfolioItems = _dummyRentalItems;
        break;
      case 'Off Plan':
        portfolioItems = _dummyOffPlanItems;
        break;
      case 'All':
      default:
        portfolioItems = _dummyAllItems;
        break;
    }

    // We build the final response object with the correct list
    final responseData = {
      "stats": _dummyStats,
      "portfolioItems": portfolioItems,
    };

    return PortfolioPageData.fromJson(responseData);
  }

  // --- Dummy Data Definitions ---

  // The stats can remain the same
  final Map<String, dynamic> _dummyStats = {
    "totalPropertiesRented": "123",
    "rentalsDue": "12",
    "rentalAmountDue": "AED 23.6 M",
    "vacantProperties": "12",
    "totalOffPlanProperties": "356",
    "roi": "134%"
  };

  // Original list, now used for the "All" filter
  final List<Map<String, dynamic>> _dummyAllItems = [
    {
      "propertyName": "Emaar Heights",
      "tenantName": "Varun Chopra",
      "pendingAmount": "AED 5,253",
      "roi": "12%",
      "status": "overdue"
    },
    {
      "propertyName": "Creek Harbour",
      "tenantName": "Sophia Chen",
      "pendingAmount": "AED 6,500",
      "roi": "11%",
      "status": "completed"
    },
    {
      "propertyName": "Off Plan Villa",
      "tenantName": "David Miller",
      "pendingAmount": "Installments Pending",
      "roi": "25%",
      "status": "due"
    }
  ];

  // NEW: Dummy data specifically for the "Rental" filter
  final List<Map<String, dynamic>> _dummyRentalItems = [
    {
      "propertyName": "Downtown Views (Rental)",
      "tenantName": "Jessica Ray",
      "pendingAmount": "AED 8,120",
      "roi": "15%",
      "status": "completed"
    },
    {
      "propertyName": "Marina Gate (Rental)",
      "tenantName": "Mohammed Ali",
      "pendingAmount": "AED 12,000",
      "roi": "10%",
      "status": "due"
    }
  ];

  // NEW: Dummy data specifically for the "Off Plan" filter
  final List<Map<String, dynamic>> _dummyOffPlanItems = [
    {
      "propertyName": "Arabian Ranches III (Off Plan)",
      "tenantName": "Emily White",
      "pendingAmount": "Installment 5 Due",
      "roi": "35%",
      "status": "due"
    }
  ];
}

// Provider for the Repository itself (no change)
final portfolioRepositoryProvider = Provider<PortfolioRepository>((ref) {
  return PortfolioRepository();
});


final portfolioDataProvider = FutureProvider<PortfolioPageData>((ref) {
 
  final selectedFilter = ref.watch(selectedFilterProvider);

  // 2. Get the repository.
  final portfolioRepository = ref.watch(portfolioRepositoryProvider);

  // 3. Call the fetch method WITH the selected filter.
  return portfolioRepository.fetchPortfolioData(filter: selectedFilter);
});