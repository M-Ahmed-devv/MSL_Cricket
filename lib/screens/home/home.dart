import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../core/colors.dart';
import '../../widgets/app_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Widget menu(String text, String path, {String? tooltip}) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AppButton(
            text: text,
            height: 72,
            color: AppColors.navy,
            tooltip: tooltip,
            onPressed: () => context.go(path),
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Cricket Scoring')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Image.asset('assets/images/msl_logo.jpeg', height: 110),
          const SizedBox(height: 24),
          menu('Tournament', '/tournament'),
          menu('Teams', '/teams'),
          menu('Live Scoring', '/live'),
          menu('Records', '/home/records', tooltip: 'Records'),
          TextButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) context.go('/login');
            },
            child: const Text('Log out'),
          ),
        ],
      ),
    );
  }
}