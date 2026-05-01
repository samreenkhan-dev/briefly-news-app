import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import '../view_model/user_provider.dart';
import 'login_screen.dart';
// import 'user_provider.dart'; // Path sahi krain

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final Color primaryColor = const Color(0xFF1A237E);
  final _supabase = Supabase.instance.client;

  final TextEditingController _nameController = TextEditingController();
  bool _isUploading = false;
  bool _isEditingName = false;

  @override
  void initState() {
    super.initState();
    // Initial controller text set krain
    final user = _supabase.auth.currentUser;
    _nameController.text = user?.userMetadata?['full_name'] ?? "New Member";
  }

  // --- Logic: Update Full Name & Sync Provider ---
  Future<void> _saveName() async {
    if (_nameController.text.trim().isEmpty) return;

    setState(() => _isUploading = true);
    try {
      // 1. Supabase update
      await _supabase.auth.updateUser(UserAttributes(
        data: {'full_name': _nameController.text.trim()},
      ));

      // 2. Sync Riverpod: Provider ko invalid krain taake app refresh ho jaye
      ref.invalidate(userProvider);

      setState(() => _isEditingName = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Profile Updated!")));
    } catch (e) {
      debugPrint("Update Error: $e");
    } finally {
      setState(() => _isUploading = false);
    }
  }

  // --- Logic: Pick & Upload Profile Picture ---
  Future<void> _updateProfilePicture() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 50);

    if (image == null) return;

    setState(() => _isUploading = true);
    try {
      final file = File(image.path);
      final userId = _supabase.auth.currentUser!.id;
      final path = 'avatars/$userId.png';

      // Storage mein upload (upsert: true purani file replace karega)
      await _supabase.storage.from('avatars').upload(
          path,
          file,
          fileOptions: const FileOptions(upsert: true)
      );

      // Public URL hasil krain
      final imageUrl = _supabase.storage.from('avatars').getPublicUrl(path);

      // Metadata update krain
      await _supabase.auth.updateUser(UserAttributes(data: {'avatar_url': imageUrl}));

      // Riverpod sync
      ref.invalidate(userProvider);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Upload failed: $e")));
    } finally {
      setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Provider se latest user data watch krain
    final user = ref.watch(userProvider);
    final String? avatarUrl = user?.userMetadata?['avatar_url'];

    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFD),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 80),

            // 1. ELITE AVATAR SECTION
            Center(
              child: Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: primaryColor.withOpacity(0.1), width: 2),
                    ),
                    child: CircleAvatar(
                      radius: 70,
                      backgroundColor: Colors.grey[100],
                      backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl) : null,
                      child: avatarUrl == null
                          ? Icon(Iconsax.user, size: 50, color: primaryColor.withOpacity(0.3))
                          : null,
                    ),
                  ),
                  if (_isUploading)
                    const Positioned.fill(child: Center(child: CircularProgressIndicator(strokeWidth: 2))),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _updateProfilePicture,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
                        child: const Icon(Iconsax.camera, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 2. NAME & EMAIL SECTION (Interactive)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                children: [
                  if (_isEditingName)
                    TextField(
                      controller: _nameController,
                      autofocus: true,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        suffixIcon: IconButton(
                            onPressed: _saveName,
                            icon: const Icon(Iconsax.tick_circle, color: Colors.green)
                        ),
                        border: InputBorder.none,
                      ),
                    )
                  else
                    GestureDetector(
                      onTap: () => setState(() => _isEditingName = true),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            user?.userMetadata?['full_name'] ?? "Elite Member",
                            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -1),
                          ),
                          const SizedBox(width: 8),
                          Icon(Iconsax.edit_2, size: 18, color: Colors.grey[400]),
                        ],
                      ),
                    ),
                  Text(
                    user?.email ?? "",
                    style: TextStyle(color: Colors.grey[400], fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 50),

            // 3. EDITORIAL MENU TILES
            _buildEditorialTile(Iconsax.heart, "My Library", "Saved stories and bookmarks"),
            _buildEditorialTile(Iconsax.notification, "Preferences", "Theme and notification settings"),
            _buildEditorialTile(Iconsax.security_safe, "Security", "Privacy and 2FA"),

            const SizedBox(height: 40),

            // 4. SIGN OUT
            TextButton(
              onPressed: () async {
                await _supabase.auth.signOut();
                ref.invalidate(userProvider); // Provider reset krain
                if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
              },
              child: const Text("Sign Out Safely", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildEditorialTile(IconData icon, String title, String sub) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 20, offset: const Offset(0, 10))
        ],
      ),
      child: ListTile(
        leading: Icon(icon, color: primaryColor),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(sub, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14),
      ),
    );
  }
}