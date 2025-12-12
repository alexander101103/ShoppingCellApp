import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import 'nav_root.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passController = TextEditingController();
  final confirmPassController = TextEditingController();
  final _supabaseService = SupabaseService();

  bool isRegistering = false;
  bool isPasswordVisible = false;
  bool isConfirmPasswordVisible = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passController.dispose();
    confirmPassController.dispose();
    super.dispose();
  }

  void showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? Colors.red.shade400 : Colors.green.shade400,
      ),
    );
  }

  Future<void> register() async {
    if (nameController.text.isEmpty ||
        emailController.text.isEmpty ||
        passController.text.isEmpty) {
      showMessage("⚠️ Semua field wajib diisi!", isError: true);
      return;
    }

    if (passController.text != confirmPassController.text) {
      showMessage("⚠️ Password tidak cocok!", isError: true);
      return;
    }

    if (passController.text.length < 6) {
      showMessage("⚠️ Password minimal 6 karakter!", isError: true);
      return;
    }

    setState(() => isRegistering = true);

    try {
      final response = await _supabaseService.signUp(
        email: emailController.text.trim(),
        password: passController.text,
        fullName: nameController.text.trim(),
      );

      if (response.user != null && mounted) {
        showMessage("✅ Registrasi berhasil! Selamat datang.");

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const NavRoot()),
        );
      }
    } catch (e) {
      if (mounted) {
        showMessage("❌ Registrasi gagal: ${e.toString()}", isError: true);
      }
    } finally {
      if (mounted) {
        setState(() => isRegistering = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              "⬅️",
              style: TextStyle(fontSize: 28, fontFamily: "NotoColorEmoji"),
            ),
          ),
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Buat Akun Baru 🎉",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  fontFamily: "NotoSans",
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 8),

              Text(
                "Daftar untuk mulai berbelanja HP impianmu",
                style: TextStyle(
                  fontSize: 15,
                  fontFamily: "NotoSans",
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                ),
              ),
              const SizedBox(height: 40),

              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: "Nama Lengkap",
                  labelStyle: const TextStyle(fontFamily: "NotoSans"),
                  prefixIcon: const Padding(
                    padding: EdgeInsets.all(10),
                    child: Text(
                      "👤",
                      style: TextStyle(
                        fontSize: 22,
                        fontFamily: "NotoColorEmoji",
                      ),
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: "Email",
                  labelStyle: const TextStyle(fontFamily: "NotoSans"),
                  prefixIcon: const Padding(
                    padding: EdgeInsets.all(10),
                    child: Text(
                      "📧",
                      style: TextStyle(
                        fontSize: 22,
                        fontFamily: "NotoColorEmoji",
                      ),
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              TextField(
                controller: passController,
                obscureText: !isPasswordVisible,
                decoration: InputDecoration(
                  labelText: "Password",
                  labelStyle: const TextStyle(fontFamily: "NotoSans"),
                  prefixIcon: const Padding(
                    padding: EdgeInsets.all(10),
                    child: Text(
                      "🔒",
                      style: TextStyle(
                        fontSize: 22,
                        fontFamily: "NotoColorEmoji",
                      ),
                    ),
                  ),
                  suffixIcon: GestureDetector(
                    onTap: () => setState(() {
                      isPasswordVisible = !isPasswordVisible;
                    }),
                    child: Text(
                      isPasswordVisible ? "👁️" : "👁️‍🗨️",
                      style: const TextStyle(
                        fontSize: 20,
                        fontFamily: "NotoColorEmoji",
                      ),
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              TextField(
                controller: confirmPassController,
                obscureText: !isConfirmPasswordVisible,
                decoration: InputDecoration(
                  labelText: "Konfirmasi Password",
                  labelStyle: const TextStyle(fontFamily: "NotoSans"),
                  prefixIcon: const Padding(
                    padding: EdgeInsets.all(10),
                    child: Text(
                      "🔐",
                      style: TextStyle(
                        fontSize: 22,
                        fontFamily: "NotoColorEmoji",
                      ),
                    ),
                  ),
                  suffixIcon: GestureDetector(
                    onTap: () => setState(() {
                      isConfirmPasswordVisible = !isConfirmPasswordVisible;
                    }),
                    child: Text(
                      isConfirmPasswordVisible ? "👁️" : "👁️‍🗨️",
                      style: const TextStyle(
                        fontSize: 20,
                        fontFamily: "NotoColorEmoji",
                      ),
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 30),

              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: isRegistering ? null : register,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: isRegistering
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Text(
                          "Daftar",
                          style: TextStyle(
                            fontSize: 18,
                            fontFamily: "NotoSans",
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Sudah punya akun? ",
                    style: TextStyle(
                      fontFamily: "NotoSans",
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Text(
                      "Masuk",
                      style: TextStyle(
                        fontFamily: "NotoSans",
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
