import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/app_button.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _name = TextEditingController();
  final _email = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (FirebaseAuth.instance.currentUser != null && mounted) {
        context.go('/home');
      }
    });
  }

  Future<void> _create() async {
    if (!_form.currentState!.validate()) return;
    try {
      final result = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
              email: _email.text.trim(), password: _password.text);
      await result.user?.updateDisplayName(_name.text.trim());
      if (mounted) context.go('/home');
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? 'Sign up failed')));
    }
  }

  @override
  void dispose() {
    _password.dispose();
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'This field is required' : null;

  Widget _field(String label,
      {bool secret = false,
      TextEditingController? controller,
      String? Function(String?)? validator}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        obscureText: secret,
        decoration: InputDecoration(labelText: label),
        validator: validator ?? _required,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign up')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Image.asset('assets/images/msl_logo.jpeg', height: 110),
            const SizedBox(height: 16),
            _field('Full name', controller: _name),
            _field('Email', controller: _email),
            _field('Password', secret: true, controller: _password),
            _field('Confirm password',
                secret: true,
                validator: (v) => v != _password.text || v!.isEmpty
                    ? 'Passwords do not match'
                    : null),
            const SizedBox(height: 8),
            AppButton(
              text: 'Create account',
              onPressed: _create,
            ),
          ],
        ),
      ),
    );
  }
}