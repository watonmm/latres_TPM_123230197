import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isRegister = false;
  bool _isLoading = false;
  String? _errorText;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _updateStatus({bool? isLoading, String? errorText}) {
    if (!mounted) return;
    setState(() {
      if (isLoading != null) {
        _isLoading = isLoading;
      }
      _errorText = errorText;
    });
  }

  Future<void> _submit() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      _updateStatus(
        isLoading: false,
        errorText: 'Username dan password tidak boleh kosong.',
      );
      return;
    }

    _updateStatus(isLoading: true, errorText: null);
    final prefs = await SharedPreferences.getInstance();
    final registeredUsername = prefs.getString('registered_username');
    final registeredPassword = prefs.getString('registered_password');

    if (_isRegister) {
      await prefs.setString('registered_username', username);
      await prefs.setString('registered_password', password);
      await prefs.setString('logged_in_username', username);
      _navigateToHome();
      return;
    }

    if (registeredUsername == null || registeredPassword == null) {
      _updateStatus(
        isLoading: false,
        errorText: 'Silakan daftar terlebih dahulu.',
      );
      return;
    }

    if (registeredUsername != username || registeredPassword != password) {
      _updateStatus(
        isLoading: false,
        errorText: 'Username atau password salah.',
      );
      return;
    }

    await prefs.setString('logged_in_username', username);
    _navigateToHome();
  }

  void _navigateToHome() {
    if (!mounted) return;
    _updateStatus(isLoading: false);
    Navigator.pushReplacementNamed(context, '/home');
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    bool obscureText = false,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      obscureText: obscureText,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isRegister ? 'Register' : 'Login')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildTextField(
                label: 'Username',
                controller: _usernameController,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                label: 'Password',
                controller: _passwordController,
                obscureText: true,
              ),
              const SizedBox(height: 20),
              if (_errorText != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    _errorText!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  child: _isLoading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_isRegister ? 'Register' : 'Login'),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _isLoading
                    ? null
                    : () {
                        setState(() {
                          _isRegister = !_isRegister;
                          _errorText = null;
                        });
                      },
                child: Text(
                  _isRegister ? 'Sudah punya akun? Login' : 'Buat akun baru',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
