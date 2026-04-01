import 'package:flutter/material.dart';
import '../../models/player_model.dart';
import '../../routes/app_routes.dart';
import '../../services/firestore_service.dart';
import '../../utils/constants.dart';

class PlayerPerformanceScreen extends StatelessWidget {
  const PlayerPerformanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Safely get the player argument
    final arguments = ModalRoute.of(context)?.settings.arguments;
    final PlayerModel? player = arguments as PlayerModel?;

    // If no player is provided, show a selection screen
    if (player == null) {
      return const _SelectPlayerScreen();
    }

    return _PlayerPerformanceDetail(player: player);
  }
}

/// Detailed performance view for a specific player
class _PlayerPerformanceDetail extends StatelessWidget {
  final PlayerModel player;

  const _PlayerPerformanceDetail({required this.player});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${player.name}\'s Performance'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoTile('Player Name', player.name, isHighlighted: true),
              _buildInfoTile('Role', player.role),
              _buildInfoTile('Matches Played', player.matches.toString()),
              _buildInfoTile('Runs', player.runs.toString(), isHighlighted: true),
              _buildInfoTile('Wickets', player.wickets.toString()),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showUpdateStatsDialog(context, player),
                  icon: const Icon(Icons.add_chart),
                  label: const Text('UPDATE AFTER MATCH'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.secondaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 30),
              const Text(
                'Performance Summary',
                style: TextStyle(
                  fontSize: 18, 
                  fontWeight: FontWeight.bold,
                  color: AppConstants.primaryColor,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(16),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: AppConstants.secondaryColor),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    Text(
                      'Average Runs per Match: ${(player.matches > 0 ? (player.runs / player.matches).toStringAsFixed(2) : '0')}',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Average Wickets per Match: ${(player.matches > 0 ? (player.wickets / player.matches).toStringAsFixed(2) : '0')}',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showUpdateStatsDialog(BuildContext context, PlayerModel player) {
    final runsController = TextEditingController();
    final wicketsController = TextEditingController();
    final FirestoreService firestoreService = FirestoreService();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Stats'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Add performance for the last match'),
            TextField(
              controller: runsController,
              decoration: const InputDecoration(labelText: 'Runs Scored'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: wicketsController,
              decoration: const InputDecoration(labelText: 'Wickets Taken'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
          ElevatedButton(
            onPressed: () async {
              final newRuns = int.tryParse(runsController.text) ?? 0;
              final newWickets = int.tryParse(wicketsController.text) ?? 0;
              
              final updatedData = {
                'matches': player.matches + 1,
                'runs': player.runs + newRuns,
                'wickets': player.wickets + newWickets,
              };

              Navigator.pop(context);
              try {
                await firestoreService.updatePlayer(player.teamId, player.id, updatedData);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Stats updated successfully')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error updating stats: $e')),
                  );
                }
              }
            },
            child: const Text('UPDATE'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(String label, String value, {bool isHighlighted = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(
            value, 
            style: TextStyle(
              fontSize: 16,
              fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
              color: isHighlighted ? AppConstants.accentColor : AppConstants.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Player selection screen shown when navigating without a player argument
class _SelectPlayerScreen extends StatelessWidget {
  const _SelectPlayerScreen();

  @override
  Widget build(BuildContext context) {
    final FirestoreService firestoreService = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Player'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select a player to view performance stats',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppConstants.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: StreamBuilder<List<PlayerModel>>(
                stream: firestoreService.getAllPlayers(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  final List<PlayerModel> players = snapshot.data ?? [];

                  if (players.isEmpty) {
                    return const Center(child: Text('No players found'));
                  }

                  return ListView.builder(
                    itemCount: players.length,
                    itemBuilder: (context, index) {
                      final player = players[index];
                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: ListTile(
                          leading: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppConstants.primaryColor.withOpacity(0.7),
                                  AppConstants.secondaryColor.withOpacity(0.7),
                                ],
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                player.name.isNotEmpty ? player.name[0] : '?',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            player.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text('${player.role} | ${player.matches} matches'),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () {
                            Navigator.pushReplacementNamed(
                              context,
                              AppRoutes.performance,
                              arguments: player,
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
