import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Current user ki state ko handle karne ke liye
final userProvider = StateProvider<User?>((ref) {
  return Supabase.instance.client.auth.currentUser;
});