import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'screens/auth/login.dart';
import 'screens/auth/signup.dart';
import 'screens/home/home.dart';
import 'screens/match/live_screen.dart';
import 'screens/records/records_screen.dart';
import 'screens/teams/edit_team_screen.dart';
import 'screens/teams/squad_screen.dart';
import 'screens/teams/teams_screen.dart';
import 'screens/tournament/tournament_screen.dart';
import 'widgets/bottom_nav.dart';

StatefulShellBranch _branch(String path, Widget screen) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (_, _) => screen)],
);

final appRouter = GoRouter(
  initialLocation: '/login',
  redirect: (context, state) {
    final loggedIn = FirebaseAuth.instance.currentUser != null;
    final isAuthRoute = state.matchedLocation == '/login' ||
        state.matchedLocation == '/signup';
    if (!loggedIn) {
      if (!isAuthRoute) return '/login';
    } else if (isAuthRoute) {
      return '/home';
    }
    return null;
  },
  routes: [
    GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
    GoRoute(path: '/signup', builder: (_, _) => const SignUpScreen()),
    StatefulShellRoute.indexedStack(
      builder: (_, _, shell) => BottomNav(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (_, _) => const HomeScreen(),
              routes: [
                GoRoute(
                  path: 'records',
                  builder: (_, _) => const RecordsScreen(),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/teams',
              builder: (_, _) => const TeamsScreen(),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (_, state) =>
                      EditTeamScreen(teamId: state.pathParameters['id']!),
                ),
                GoRoute(
                  path: ':id/squad',
                  builder: (_, state) =>
                      SquadScreen(teamId: state.pathParameters['id']!),
                ),
              ],
            ),
          ],
        ),
        _branch('/tournament', const TournamentScreen()),
        _branch('/live', const LiveScreen()),
      ],
    ),
  ],
);
