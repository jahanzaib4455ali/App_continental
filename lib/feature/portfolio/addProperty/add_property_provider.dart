
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart';

enum PropertyMode { rental, offPlan }

@immutable
class NewProperty {
  final PropertyMode mode;
  final String propertyName;
  final String developerName;
  final String? propertyType;
  final String? market;
  final String? noOfBedrooms;
  final String? noOfBathrooms;
  final String? furnishing;
  final String? city;
  final String? location;
  final String? viewsFromProperty;
  final String? amenities;
  // Rental Specific
  final String? rent;
  final String? rentFrequency;
  // Off-Plan Specific
  final String? price;
  final DateTime? handover;
  // Tenant/Owner Details
  final String name;
  final String email;
  final String phone;

  const NewProperty({
    required this.mode,
    required this.propertyName,
    required this.developerName,
    this.propertyType,
    this.market,
    this.noOfBedrooms,
    this.noOfBathrooms,
    this.furnishing,
    this.city,
    this.location,
    this.viewsFromProperty,
    this.amenities,
    this.rent,
    this.rentFrequency,
    this.price,
    this.handover,
    required this.name,
    required this.email,
    required this.phone,
  });
}
// --- 2. Repository ---
class AddPropertyRepository {
  Future<bool> saveProperty(NewProperty property) async {
    print("Saving ${property.mode.name} property: ${property.propertyName}...");

    await Future.delayed(const Duration(seconds: 2));

    print("Property saved successfully!");
    
    return true;
  }
}

final propertyModeProvider = StateProvider<PropertyMode>((ref) => PropertyMode.rental);

class AddPropertyNotifier extends StateNotifier<AsyncValue<void>> {
  final AddPropertyRepository _repository;

  AddPropertyNotifier(this._repository) : super(const AsyncValue.data(null));

  Future<void> save(NewProperty property) async {
    state = const AsyncValue.loading();
    try {
      await _repository.saveProperty(property);
      state = const AsyncValue.data(null);
    } catch (e, s) {
      state = AsyncValue.error(e, s);
    }
  }
}


final addPropertyRepoProvider = Provider((ref) => AddPropertyRepository());

final addPropertyProvider = StateNotifierProvider<AddPropertyNotifier, AsyncValue<void>>((ref) {
  return AddPropertyNotifier(ref.watch(addPropertyRepoProvider));
});