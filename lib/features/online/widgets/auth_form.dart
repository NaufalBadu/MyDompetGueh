import 'package:flutter/material.dart';

import '../../../core/widgets/hero_card.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_input.dart';
import '../../onboarding/services/setup_validator.dart';
import '../services/api_client.dart';

/// Isian formulir login atau daftar. [name] null berarti login.
class AuthInput {
  const AuthInput({
    required this.serverUrl,
    this.name,
    required this.email,
    required this.password,
  });

  final String serverUrl;
  final String? name;
  final String email;
  final String password;
}

class AuthForm extends StatefulWidget {
  const AuthForm({
    super.key,
    required this.serverUrl,
    required this.isLoading,
    required this.onSubmit,
  });

  final String serverUrl;
  final bool isLoading;
  final ValueChanged<AuthInput> onSubmit;

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final _formKey = GlobalKey<FormState>();
  late final _url = TextEditingController(text: widget.serverUrl);
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isRegister = false;

  @override
  void dispose() {
    _url.dispose();
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    widget.onSubmit(
      AuthInput(
        serverUrl: _url.text.trim(),
        name: _isRegister ? _name.text.trim() : null,
        email: _email.text.trim(),
        password: _password.text,
      ),
    );
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Kata sandi wajib diisi';
    if (_isRegister && password.length < 8) {
      return 'Kata sandi minimal 8 karakter';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);

    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const HeroCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('☁️', style: TextStyle(fontSize: 34)),
                  SizedBox(height: 8),
                  Text(
                    'Simpan datamu dengan aman',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text('Pencatatan tetap jalan tanpa internet.'),
                ],
              ),
            ),
            gap,
            CustomInput(
              label: 'Alamat server',
              controller: _url,
              keyboardType: TextInputType.url,
              validator: (value) => ApiClient.parseBase(value ?? '') == null
                  ? 'Contoh: http://192.168.1.5:3000'
                  : null,
            ),
            gap,
            if (_isRegister) ...[
              CustomInput(
                label: 'Nama',
                controller: _name,
                validator: SetupValidator.name,
              ),
              gap,
            ],
            CustomInput(
              label: 'Email',
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              validator: (value) =>
                  (value ?? '').contains('@') ? null : 'Email tidak valid',
            ),
            gap,
            CustomInput(
              label: 'Kata sandi',
              controller: _password,
              obscureText: true,
              validator: _validatePassword,
            ),
            const SizedBox(height: 24),
            CustomButton(
              label: _isRegister ? 'Daftar' : 'Masuk',
              isLoading: widget.isLoading,
              onPressed: _submit,
            ),
            TextButton(
              onPressed: widget.isLoading
                  ? null
                  : () => setState(() => _isRegister = !_isRegister),
              child: Text(
                _isRegister
                    ? 'Sudah punya akun? Masuk'
                    : 'Belum punya akun? Daftar',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
