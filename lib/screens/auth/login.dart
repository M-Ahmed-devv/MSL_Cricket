import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/app_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();

  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (FirebaseAuth.instance.currentUser != null && mounted) {
        context.go('/home');
      }
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _show(String text) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(text)));

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _email.text.trim(), password: _password.text);
      if (mounted) context.go('/home');
    } on FirebaseAuthException catch (e) {
      if (mounted) _show(e.message ?? 'Login failed');
    }
  }

  Future<void> _reset() async {
    if (_email.text.trim().isEmpty) return _show('Enter your email first');
    try {
      await FirebaseAuth.instance
          .sendPasswordResetEmail(email: _email.text.trim());
      if (mounted) _show('Check your email for the reset link');
    } on FirebaseAuthException catch (e) {
      if (mounted) _show(e.message ?? 'Could not send the email');
    }
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'This field is required' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Log in')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Image.asset('assets/images/msl_logo.jpeg', height: 200),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'Email'),
              validator: _required,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
              validator: _required,
            ),
            const SizedBox(height: 20),
            AppButton(text: 'Log in', onPressed: _login),
            TextButton(
              onPressed: _reset,
              child: const Text('Forgot password?'),
            ),
            TextButton(
              onPressed: () => context.push('/signup'),
              child: const Text('New here? Sign up'),
            ),
          ],
        ),
      ),
    );
  }
}