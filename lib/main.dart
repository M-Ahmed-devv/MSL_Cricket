import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'app_router.dart';
import 'firebase_options.dart';
import 'providers/match_provider.dart';
import 'providers/team_provider.dart';
import 'core/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform);
  // Keep data available offline; queued writes sync when back online.
  FirebaseFirestore.instance.settings =
      const Settings(persistenceEnabled: true);
  final teams = TeamProvider();
  final matches = MatchProvider();
  // Load this user's data at start and after every login or logout.
  FirebaseAuth.instance.authStateChanges().listen((_) {
    teams.load();
    matches.load();
  });
  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: teams),
      ChangeNotifierProvider.value(value: matches),
    ],
    child: const MslApp(),
  ));
}

class MslApp extends StatelessWidget {
  const MslApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'MSL Cricket',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      routerConfig: appRouter,
    );
  }
}