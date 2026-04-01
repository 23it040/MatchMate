import 'package:flutter/material.dart';
import '../../models/player_model.dart';
import '../../routes/app_routes.dart';
import '../../services/firestore_service.dart';

class TeamPlayersScreen extends StatelessWidget {
  final String teamId;
  const TeamPlayersScreen({super.key, required this.teamId});

  @override
  Widget build(BuildContext context) {
    final FirestoreService firestoreService = FirestoreService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Players'),
      ),
      body: StreamBuilder<List<PlayerModel>>(
        stream: firestoreService.getPlayers(teamId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final List<PlayerModel> players = snapshot.data ?? [];

          if (players.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('No players in this team'),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => Navigator.pushNamed(
                      context,
                      AppRoutes.addEditPlayer,
                      arguments: {'teamId': teamId},
                    ),
                    child: const Text('ADD PLAYER'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: players.length,
            itemBuilder: (context, index) {
              final player = players[index];
              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.person),
                  ),
                  title: Text(
                    player.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${player.role}\nMatches: ${player.matches} | Runs: ${player.runs} | Wickets: ${player.wickets}',
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showEditPlayerDialog(context, teamId, player, firestoreService),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _showDeletePlayerDialog(context, teamId, player.id, firestoreService),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(
          context,
          AppRoutes.addEditPlayer,
          arguments: {'teamId': teamId},
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showDeletePlayerDialog(BuildContext context, String teamId, String playerId, FirestoreService firestoreService) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Player'),
        content: const Text('Are you sure you want to delete this player?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context);
              try {
                await firestoreService.deletePlayer(teamId, playerId);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Player deleted successfully')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: ${e.toString()}')),
                  );
                }
              }
            },
            child: const Text('DELETE'),
          ),
        ],
      ),
    );
  }

  void _showEditPlayerDialog(BuildContext context, String teamId, PlayerModel player, FirestoreService firestoreService) {
    final nameController = TextEditingController(text: player.name);
    final roleController = TextEditingController(text: player.role);
    final matchesController = TextEditingController(text: player.matches.toString());
    final runsController = TextEditingController(text: player.runs.toString());
    final wicketsController = TextEditingController(text: player.wickets.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Player Stats'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name')),
              TextField(controller: roleController, decoration: const InputDecoration(labelText: 'Role')),
              TextField(controller: matchesController, decoration: const InputDecoration(labelText: 'Matches'), keyboardType: TextInputType.number),
              TextField(controller: runsController, decoration: const InputDecoration(labelText: 'Runs'), keyboardType: TextInputType.number),
              TextField(controller: wicketsController, decoration: const InputDecoration(labelText: 'Wickets'), keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
          ElevatedButton(
            onPressed: () async {
              final Map<String, dynamic> updatedData = {
                'name': nameController.text.trim(),
                'role': roleController.text.trim(),
                'matches': int.tryParse(matchesController.text) ?? player.matches,
                'runs': int.tryParse(runsController.text) ?? player.runs,
                'wickets': int.tryParse(wicketsController.text) ?? player.wickets,
              };
              Navigator.pop(context);
              try {
                await firestoreService.updatePlayer(teamId, player.id, updatedData);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Player updated successfully')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: ${e.toString()}')),
                  );
                }
              }
            },
            child: const Text('SAVE'),
          ),
        ],
      ),
    );
  }
}
