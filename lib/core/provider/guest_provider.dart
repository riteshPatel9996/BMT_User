import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'supbase_provider.dart';

/// Provider to track guest login state
final guestProvider = StateProvider<bool>((ref) {
  return kIsWeb; // Default to guest mode on web
});

/// Provider to check if user is in guest mode
final isGuestProvider = Provider<bool>((ref) {
  final supabaseAuth = ref.watch(supabaseAuthProvider);
  final isGuest = ref.watch(guestProvider);
  
  // User is in guest mode if:
  // 1. Explicitly set as guest, OR
  // 2. On web and no active session
  return isGuest || (kIsWeb && supabaseAuth.currentSession == null);
});

/// Provider to check if user can access cart functionality
final canAccessCartProvider = Provider<bool>((ref) {
  final supabaseAuth = ref.watch(supabaseAuthProvider);
  final isGuest = ref.watch(isGuestProvider);
  
  // Can access cart if user is logged in (not guest)
  return !isGuest && supabaseAuth.currentSession != null;
});

/// Provider to handle authentication state changes
final authStateProvider = Provider<void>((ref) {
  final supabaseAuth = ref.watch(supabaseAuthProvider);
  
  // Listen to auth state changes
  supabaseAuth.onAuthStateChange.listen((data) {
    final session = data.session;
    if (session != null) {
      // User logged in, disable guest mode
      ref.read(guestProvider.notifier).state = false;
    } else if (kIsWeb) {
      // User logged out on web, enable guest mode
      ref.read(guestProvider.notifier).state = true;
    }
  });
});
