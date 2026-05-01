import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

// Current tab index ko track karne ke liye provider
final navIndexProvider = StateProvider<int>((ref) => 0);