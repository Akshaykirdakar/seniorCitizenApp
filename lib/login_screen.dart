import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'admin_dashboard_screen.dart';
import 'core/navigation/app_page_route.dart';
import 'forgot_password_screen.dart';
import 'l10n/generated/app_localizations.dart';
import 'member_list_screen.dart';
import 'services/auth_service.dart';
import 'services/session_service.dart';
import 'widgets/animated_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final mobileController = TextEditingController();
  final passwordController = TextEditingController();

  late final TabController _tabController;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final mobile = mobileController.text.trim();
    final password = passwordController.text;

    if (mobile.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.mobileRequired)),
      );
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      final isAdminLogin = _tabController.index == 1;
      final authService = AuthService();
      final result = isAdminLogin
          ? await authService.loginAdmin(mobile: mobile, password: password)
          : await authService.loginUser(mobile: mobile, password: password);

      if (!mounted) return;

      if (!result.ok || result.role == null) {
        final debugReason = isAdminLogin
            ? _adminDebugReason(result.errorMessage)
            : "member login failed";
        debugPrint(
          "Login debug -> mode: ${isAdminLogin ? "admin" : "member"}, "
          "mobile: $mobile, reason: $debugReason, message: ${result.errorMessage}",
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isAdminLogin
                  ? "Debug: $debugReason"
                  : (result.errorMessage ?? "Login failed"),
            ),
          ),
        );
        return;
      }

      await SessionService.save(mobile: mobile, role: result.role!);

      if (!mounted) return;

      final isAdmin = result.role == "admin";
      Navigator.pushReplacement(
        context,
        AppPageRoute(
          page: isAdmin
              ? const AdminDashboardScreen()
              : const MemberListScreen(isAdmin: false),
        ),
      );
    } on FirebaseException catch (error) {
      debugPrint(
        "Login debug -> mode: ${_tabController.index == 1 ? "admin" : "member"}, "
        "mobile: $mobile, firebase error: ${error.message}",
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message ?? "Login failed")),
      );
    } catch (_) {
      debugPrint(
        "Login debug -> mode: ${_tabController.index == 1 ? "admin" : "member"}, "
        "mobile: $mobile, unexpected error",
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.loginFailed)),
      );
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  String _adminDebugReason(String? message) {
    final normalized = (message ?? "").trim().toLowerCase();
    if (normalized.contains("not found")) return "not found";
    if (normalized.contains("not an admin")) return "wrong role";
    if (normalized.contains("invalid password")) return "wrong password";
    return normalized.isEmpty ? "unknown admin login error" : normalized;
  }

  @override
  void dispose() {
    _tabController.dispose();
    mobileController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? const [Color(0xFF081211), Color(0xFF10201E), Color(0xFF0A141C)]
                : const [Color(0xFFF8FBFF), Color(0xFFEAFBF7), Color(0xFFF7F5FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.06)
                          : Colors.white.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : Colors.white.withValues(alpha: 0.6),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: isDark ? 0.16 : 0.08),
                          blurRadius: 32,
                          offset: const Offset(0, 18),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            gradient: LinearGradient(
                              colors: [scheme.primary, scheme.secondary],
                            ),
                          ),
                          child: const Icon(Icons.favorite, color: Colors.white, size: 28),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l10n.appTitle,
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Comfortable access for members and administrators.",
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.5,
                            color: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.color
                                ?.withValues(alpha: 0.7),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.04)
                                : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: TabBar(
                            controller: _tabController,
                            dividerColor: Colors.transparent,
                            indicator: BoxDecoration(
                              color: scheme.primary,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            labelColor: Colors.white,
                            unselectedLabelColor:
                                Theme.of(context).textTheme.bodyMedium?.color,
                            tabs: [
                              Tab(text: l10n.member),
                              Tab(text: l10n.admin),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        TextField(
                          controller: mobileController,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: l10n.mobile,
                            prefixIcon: const Icon(Icons.phone_iphone_rounded),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: passwordController,
                          obscureText: true,
                          decoration: InputDecoration(
                            labelText: l10n.password,
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                          ),
                        ),
                        const SizedBox(height: 20),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          child: AnimatedButton(
                            onTap: _loading ? null : _submit,
                            child: ElevatedButton(
                              onPressed: null,
                              child: _loading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 3,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(l10n.login),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _loading
                                ? null
                                : () {
                                    AppPageRoute.push(
                                      context,
                                      ForgotPasswordScreen(
                                        initialIsAdmin: _tabController.index == 1,
                                      ),
                                    );
                                  },
                            child: const Text("Forgot Password?"),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
