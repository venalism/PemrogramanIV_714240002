import 'package:flutter/material.dart';

import '../../model/login_model.dart';
import '../../services/api_services.dart';
import '../../services/auth_manager.dart';
import 'home_screen.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final form = GlobalKey<FormState>();
  final username = TextEditingController();
  final password = TextEditingController();
  final api = ApiServices();
  bool checking = true;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    checkLogin();
  }

  Future<void> checkLogin() async {
    try {
      final session = await AuthManager.restore();
      if (!mounted) return;
      if (session != null) {
        openContacts(session);
        return;
      }
    } catch (_) {
      if (mounted) notify('Sesi tidak dapat dibaca. Silakan login kembali.');
    }
    if (mounted) setState(() => checking = false);
  }

  void openContacts(AuthManager session) {
    ScaffoldMessenger.of(context).clearSnackBars();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => HomePage(session: session)),
      (_) => false,
    );
  }

  void notify(String message) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => busy = true);
    try {
      final input = LoginInput(
        username: username.text.trim(),
        password: password.text,
      );
      final result = await api.login(input);
      if (!mounted) return;
      if (result == null) {
        notify('Tidak dapat terhubung ke server');
      } else if (result.status != 200) {
        notify(result.message);
      } else if (result.token?.trim().isNotEmpty != true) {
        notify('Token login tidak tersedia.');
      } else {
        final session = await AuthManager.login(input.username, result.token!);
        if (mounted) openContacts(session);
      }
    } catch (_) {
      if (mounted) notify('Sesi tidak dapat disimpan. Coba lagi.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() {
    username.dispose();
    password.dispose();
    api.dio.close(force: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (checking) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login Page'),
        backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: username,
                      readOnly: busy,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Username',
                        prefixIcon: Icon(Icons.account_circle_rounded),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => (value ?? '').trim().length < 4
                          ? 'Masukkan minimal 4 karakter'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: password,
                      readOnly: busy,
                      obscureText: true,
                      onFieldSubmitted: (_) => submit(),
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        prefixIcon: Icon(Icons.lock_outline),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => (value ?? '').length < 3
                          ? 'Masukkan minimal 3 karakter'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: busy ? null : submit,
                      child: Text(busy ? 'Memeriksa…' : 'Login'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
