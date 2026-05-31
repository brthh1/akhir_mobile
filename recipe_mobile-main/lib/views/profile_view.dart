import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../services/hive_service.dart';
import '../services/session_service.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final AuthController authCtrl = Get.find<AuthController>();
  Map<String, dynamic>? _userData;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  void _loadUser() {
    setState(() {
      _userData = HiveService.getUserByUsername(authCtrl.currentUsername.value);
    });
  }

  void _showEditDialog() {
    final usernameCtrl = TextEditingController(text: _userData?['username'] ?? '');
    final emailCtrl = TextEditingController(text: _userData?['email'] ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20, right: 20, top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Edit Profil',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                controller: usernameCtrl,
                decoration: InputDecoration(
                  labelText: 'Username',
                  prefixIcon: const Icon(Icons.person_outline, color: Colors.deepOrangeAccent),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.deepOrangeAccent, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Email',
                  prefixIcon: const Icon(Icons.email_outlined, color: Colors.deepOrangeAccent),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.deepOrangeAccent, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrangeAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () async {
                    final newUsername = usernameCtrl.text.trim();
                    final newEmail = emailCtrl.text.trim();

                    if (newUsername.isEmpty || newEmail.isEmpty) {
                      Get.snackbar('Error', 'Username dan email tidak boleh kosong',
                          snackPosition: SnackPosition.BOTTOM);
                      return;
                    }

                    final success = await HiveService.updateUser(
                      oldUsername: authCtrl.currentUsername.value,
                      newUsername: newUsername,
                      newEmail: newEmail,
                    );

                    if (!success) {
                      Get.snackbar('Error', 'Username "$newUsername" sudah digunakan',
                          snackPosition: SnackPosition.BOTTOM);
                      return;
                    }

                    await SessionService.saveSession(newUsername);
                    authCtrl.currentUsername.value = newUsername;

                    Navigator.pop(ctx);
                    _loadUser();
                    Get.snackbar('Berhasil', 'Profil berhasil diperbarui',
                        snackPosition: SnackPosition.BOTTOM);
                  },
                  child: const Text('Simpan Perubahan',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepOrangeAccent,
        elevation: 2,
        title: const Text('Profil',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 10),
            const Icon(Icons.account_circle_rounded, size: 100, color: Colors.deepOrangeAccent),
            const SizedBox(height: 16),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                child: Column(
                  children: [
                    _infoTile(
                      icon: Icons.person_rounded,
                      label: 'Username',
                      value: _userData?['username'] ?? '-',
                    ),
                    const Divider(height: 1, indent: 56),
                    _infoTile(
                      icon: Icons.email_rounded,
                      label: 'Email',
                      value: _userData?['email'] ?? '-',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrangeAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                ),
                icon: const Icon(Icons.edit_rounded),
                label: const Text('Edit Profil',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                onPressed: _showEditDialog,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                ),
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Logout dari Aplikasi',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                onPressed: () => authCtrl.logout(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoTile({required IconData icon, required String label, required String value}) {
    return ListTile(
      leading: Icon(icon, color: Colors.deepOrangeAccent),
      title: Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      subtitle: Text(value,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87)),
    );
  }
}