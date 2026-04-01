import 'package:flutter/material.dart';
import '../models/team_model.dart';
import '../models/player_model.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/teams/team_list_screen.dart';
import '../screens/teams/add_team_screen.dart';
import '../screens/teams/team_players_screen.dart';
import '../screens/teams/add_edit_player_screen.dart';
import '../screens/performance/player_performance_screen.dart';
import '../screens/dashboard/profile_screen.dart';
import '../screens/profile/notification_settings.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String dashboard = '/dashboard';
  static const String teamList = '/team-list';
  static const String addTeam = '/add-team';
  static const String teamPlayers = '/team-players';
  static const String addEditPlayer = '/add-edit-player';
  static const String performance = '/performance';
  static const String profile = '/profile';
  static const String notificationSettings = '/notification-settings';

  static Map<String, WidgetBuilder> getRoutes() {
    return {
      splash: (context) => const SplashScreen(),
      login: (context) => const LoginScreen(),
      signup: (context) => const SignupScreen(),
      dashboard: (context) => const DashboardScreen(),
      teamList: (context) => const TeamListScreen(),
      performance: (context) => const PlayerPerformanceScreen(),
      profile: (context) => const ProfileScreen(),
      notificationSettings: (context) => const NotificationSettingsScreen(),
    };
  }

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case addTeam:
        final team = settings.arguments as TeamModel?;
        return MaterialPageRoute(
          builder: (context) => AddTeamScreen(team: team),
        );
      case teamPlayers:
        final teamId = settings.arguments as String;
        return MaterialPageRoute(
          builder: (context) => TeamPlayersScreen(teamId: teamId),
        );
      case addEditPlayer:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (context) => AddEditPlayerScreen(
            player: args['player'] as PlayerModel?,
            teamId: args['teamId'] as String?,
          ),
        );
      default:
        return MaterialPageRoute(
          builder: (context) => const Scaffold(
            body: Center(child: Text('Route not found')),
          ),
        );
    }
  }
}
