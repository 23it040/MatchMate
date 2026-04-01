import 'package:flutter/material.dart';
import '../../models/player_model.dart';
import '../../models/team_model.dart';
import '../../routes/app_routes.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../utils/constants.dart';
import '../../widgets/dashboard_widgets.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  final FirestoreService _firestoreService = FirestoreService();

  @override
  void initState() {
    super.initState();
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await AuthService().signOut();
                if (mounted) {
                  Navigator.pushReplacementNamed(context, AppRoutes.login);
                }
              },
              child: const Text('Logout', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEEEEE),
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: AppConstants.primaryColor,
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            onSelected: (String result) {
              if (result == 'logout') {
                _logout();
              } else if (result == 'profile') {
                Navigator.pushNamed(context, AppRoutes.profile);
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person, size: 20),
                    SizedBox(width: 8),
                    Text('Profile'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 20, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Logout', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Scoreboard Section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            decoration: const BoxDecoration(
              color: Color(0xFF144D18), // Darker Green
            ),
            child: StreamBuilder<List<TeamModel>>(
              stream: _firestoreService.getTeams(),
              builder: (context, teamSnapshot) {
                return StreamBuilder<List<PlayerModel>>(
                  stream: _firestoreService.getAllPlayers(),
                  builder: (context, playerSnapshot) {
                    final teamCount = teamSnapshot.hasData ? teamSnapshot.data!.length : 0;
                    final List<PlayerModel> players = playerSnapshot.hasData ? playerSnapshot.data! : [];
                    final playerTotal = players.length;
                    
                    // Sum up all matches played by all players
                    int matchesTotal = 0;
                    for (var player in players) {
                      matchesTotal += player.matches;
                    }
                    
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        ScoreboardTile(label: 'Teams', value: teamCount.toString().padLeft(2, '0')),
                        const VerticalDivider(color: Colors.white24, thickness: 1),
                        ScoreboardTile(label: 'Players', value: playerTotal.toString().padLeft(3, '0')),
                        const VerticalDivider(color: Colors.white24, thickness: 1),
                        ScoreboardTile(label: 'Matches', value: matchesTotal.toString().padLeft(2, '0')),
                      ],
                    );
                  },
                );
              },
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'QUICK ACCESS',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.textSecondary,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Feature Grid
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.2,
                    children: [
                      FeatureGridItem(
                        title: 'Manage Teams',
                        subtitle: 'Add/Edit teams',
                        icon: Icons.groups,
                        accentColor: AppConstants.primaryColor,
                        onTap: () => Navigator.pushNamed(context, AppRoutes.teamList),
                      ),
                      FeatureGridItem(
                        title: 'Performance',
                        subtitle: 'Stats & Graphs',
                        icon: Icons.analytics,
                        accentColor: AppConstants.secondaryColor,
                        onTap: () => Navigator.pushNamed(context, AppRoutes.performance),
                      ),
                      FeatureGridItem(
                        title: 'Match Records',
                        subtitle: 'History & Results',
                        icon: Icons.event_note,
                        accentColor: AppConstants.accentColor,
                        onTap: () {},
                      ),
                      FeatureGridItem(
                        title: 'Settings',
                        subtitle: 'App preferences',
                        icon: Icons.settings,
                        accentColor: Colors.blueGrey,
                        onTap: () => Navigator.pushNamed(context, AppRoutes.notificationSettings),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),
                  const Text(
                    'RECENT ACTIVITY',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.textSecondary,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Recent Activity Section
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: StreamBuilder(
                      stream: _firestoreService.getAllPlayers(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: const Text('No recent activity', style: TextStyle(color: Colors.grey)),
                          );
                        }
                        
                        // Show up to 3 latest players as "New player added" activity
                        final players = snapshot.data!;
                        final displayCount = players.length > 3 ? 3 : players.length;
                        
                        return Column(
                          children: List.generate(displayCount, (index) {
                            final player = players[index];
                            return Column(
                              children: [
                                _buildActivityItem(
                                  Icons.add_box, 
                                  'New player added: ${player.name}', 
                                  'Recently'
                                ),
                                if (index < displayCount - 1) const Divider(height: 1, indent: 16),
                              ],
                            );
                          }),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        elevation: 10,
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.group), label: 'Teams'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Performance'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: AppConstants.primaryColor,
        unselectedItemColor: Colors.grey,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        onTap: (index) {
          setState(() => _selectedIndex = index);
          if (index == 1) {
            Navigator.pushNamed(context, AppRoutes.teamList);
          } else if (index == 2) {
            Navigator.pushNamed(context, AppRoutes.performance);
          } else if (index == 3) {
            Navigator.pushNamed(context, AppRoutes.profile);
          }
        },
      ),
    );
  }

  Widget _buildActivityItem(IconData icon, String title, String time) {
    return ListTile(
      leading: Icon(icon, size: 18, color: AppConstants.textSecondary),
      title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      trailing: Text(time, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      dense: true,
    );
  }
}
