import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../services/auth_service.dart';
import 'auth_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final AuthService _auth = AuthService();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _auth.signUp(
        email: _emailController.text,
        password: _passwordController.text,
      );
      if (!mounted) return;

      if (response.session != null) {
        // Sesi langsung aktif: kembali ke root agar AuthGate menampilkan Dashboard.
        Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Pendaftaran berhasil. Silakan cek email kamu untuk verifikasi.',
            ),
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = friendlyAuthError(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _goToLogin() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  InputDecoration _passwordDecoration({
    required bool obscure,
    required VoidCallback onToggle,
    required String showLabel,
    required String hideLabel,
  }) {
    return InputDecoration(
      hintText: '••••••••',
      prefixIcon: const Icon(
        Icons.lock_outline_rounded,
        color: AppTheme.secondary,
        size: 20,
      ),
      suffixIcon: IconButton(
        tooltip: obscure ? showLabel : hideLabel,
        onPressed: onToggle,
        icon: Icon(
          obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          color: AppTheme.textSecondary,
          size: 20,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      child: Column(
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AuthTabSwitcher(
                      isLogin: false,
                      onLoginTap: _goToLogin,
                      onRegisterTap: () {},
                    ),
                    const SizedBox(height: 22),
                    const AuthFieldLabel(label: 'Email Kampus'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      validator: Validators.email,
                      style: const TextStyle(color: AppTheme.textPrimary),
                      decoration: const InputDecoration(
                        hintText: 'nama@kampus.ac.id',
                        prefixIcon: Icon(
                          Icons.mail_outline_rounded,
                          color: AppTheme.secondary,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const AuthFieldLabel(label: 'Kata Sandi'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.newPassword],
                      validator: Validators.password,
                      style: const TextStyle(color: AppTheme.textPrimary),
                      decoration: _passwordDecoration(
                        obscure: _obscurePassword,
                        onToggle: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                        showLabel: 'Tampilkan kata sandi',
                        hideLabel: 'Sembunyikan kata sandi',
                      ),
                    ),
                    const SizedBox(height: 18),
                    const AuthFieldLabel(label: 'Konfirmasi Kata Sandi'),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _confirmController,
                      obscureText: _obscureConfirm,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.newPassword],
                      validator: (value) => Validators.confirmPassword(
                        value,
                        _passwordController.text,
                      ),
                      onFieldSubmitted: (_) => _submit(),
                      style: const TextStyle(color: AppTheme.textPrimary),
                      decoration: _passwordDecoration(
                        obscure: _obscureConfirm,
                        onToggle: () => setState(
                          () => _obscureConfirm = !_obscureConfirm,
                        ),
                        showLabel: 'Tampilkan konfirmasi kata sandi',
                        hideLabel: 'Sembunyikan konfirmasi kata sandi',
                      ),
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 16),
                      AuthErrorBanner(message: _errorMessage!),
                    ],
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _submit,
                      child: _isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: AppTheme.textPrimary,
                              ),
                            )
                          : const Text('Daftar'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Sudah punya akun?',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              ),
              TextButton(
                onPressed: _isLoading ? null : _goToLogin,
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.secondary,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  minimumSize: const Size(0, 34),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('Masuk'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
