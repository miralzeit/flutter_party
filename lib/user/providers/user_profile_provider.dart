import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/user_profile_api_service.dart';

const defaultUserProfile = UserProfile(
  fullName: 'Nour Khalil',
  email: 'nour.khalil@eventflow.co',
  phone: '+970 59 012 3456',
  location: 'Bethlehem',
  bio:
      'Planning a wedding this year and booking the best local vendors for the big day.',
);

final userProfileApiServiceProvider = Provider<UserProfileApiService>((ref) {
  return UserProfileApiService();
});

final userProfileProvider = StateProvider<UserProfile>((ref) {
  return defaultUserProfile;
});
