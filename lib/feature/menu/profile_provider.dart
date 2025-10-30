// lib/profile_provider.dart
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/legacy.dart';

// --- 1. Data Model ---
@immutable
class UserProfile {
  final String name;
  final String email;
  final String phone;
  final String imageUrl;

  const UserProfile({
    required this.name,
    required this.email,
    required this.phone,
    required this.imageUrl,
  });

  // copyWith method to easily update the model
  UserProfile copyWith({String? name, String? email, String? phone, String? imageUrl}) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      imageUrl: json['imageUrl'],
    );
  }
}

// --- 2. Repository ---
class ProfileRepository {
  Future<UserProfile> fetchUserProfile() async {
    print("Fetching user profile...");
    await Future.delayed(const Duration(seconds: 1));
    return UserProfile.fromJson(_dummyProfileData);
  }

  Future<bool> saveUserProfile(UserProfile profile) async {
    print("Saving user profile for ${profile.name}...");
    await Future.delayed(const Duration(seconds: 2));
    // In a real app, you would handle success/failure from the API
    print("Profile saved successfully!");
    return true;
  }

  final Map<String, dynamic> _dummyProfileData = {
    "name": "Abdul Azam",
    "email": "abdul.azam@example.com",
    "phone": "+971501234567",
    "imageUrl": "https://images.unsplash.com/photo-1560250097-0b93528c311a?ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8fA%3D%3D&auto=format&fit=crop&w=774&q=80"
  };
}

// --- 3. State Notifier ---
class ProfileNotifier extends StateNotifier<AsyncValue<UserProfile>> {
  final ProfileRepository _repository;

  ProfileNotifier(this._repository) : super(const AsyncValue.loading()) {
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    state = const AsyncValue.loading();
    try {
      final profile = await _repository.fetchUserProfile();
      state = AsyncValue.data(profile);
    } catch (e, s) {
      state = AsyncValue.error(e, s);
    }
  }

  Future<void> saveProfile(UserProfile updatedProfile) async {
    // The current state already holds the previous data. We don't need to do anything
    // special here. Riverpod automatically sets the `isRefreshing` flag on the state.
    try {
      await _repository.saveUserProfile(updatedProfile);
      // On success, update the state with the new data.
      state = AsyncValue.data(updatedProfile);
    } catch (e, s) {
      // On error, set an error state. The UI can decide how to show it.
      state = AsyncValue.error(e, s);
    }
  }
}

// --- 4. Riverpod Providers ---
final profileRepoProvider = Provider((ref) => ProfileRepository());

final profileProvider = StateNotifierProvider<ProfileNotifier, AsyncValue<UserProfile>>((ref) {
  return ProfileNotifier(ref.watch(profileRepoProvider));
});