import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../models/player_model.dart';
import '../../models/team_model.dart';
import '../../services/firestore_service.dart';
import '../../services/auth_service.dart';
import '../../services/email_notification_service.dart';
import '../../utils/constants.dart';

class AddEditPlayerScreen extends StatefulWidget {
  final PlayerModel? player;
  final String? teamId;

  const AddEditPlayerScreen({super.key, this.player, this.teamId});

  @override
  State<AddEditPlayerScreen> createState() => _AddEditPlayerScreenState();
}

class _AddEditPlayerScreenState extends State<AddEditPlayerScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _matchesController = TextEditingController();
  final TextEditingController _runsController = TextEditingController();
  final TextEditingController _wicketsController = TextEditingController();
  String? _selectedRole;
  final List<String> _roles = ['Batsman', 'Bowler', 'All-rounder'];
  final FirestoreService _firestoreService = FirestoreService();
  bool _isLoading = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    if (widget.player != null) {
      _isEditing = true;
      _nameController.text = widget.player!.name;
      _selectedRole = widget.player!.role;
      _matchesController.text = widget.player!.matches.toString();
      _runsController.text = widget.player!.runs.toString();
      _wicketsController.text = widget.player!.wickets.toString();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _matchesController.dispose();
    _runsController.dispose();
    _wicketsController.dispose();
    super.dispose();
  }

  Future<void> _savePlayer() async {
    if (_nameController.text.isEmpty || _selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill name and select a role')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final String playerName = _nameController.text.trim();
      final user = AuthService().currentUser;

      if (_isEditing) {
        final Map<String, dynamic> updatedData = {
          'name': playerName,
          'role': _selectedRole,
          'matches': int.tryParse(_matchesController.text) ?? 0,
          'runs': int.tryParse(_runsController.text) ?? 0,
          'wickets': int.tryParse(_wicketsController.text) ?? 0,
        };
        await _firestoreService.updatePlayer(
            widget.teamId ?? widget.player!.teamId, widget.player!.id, updatedData);

        // Send performance update email
        if (user != null && user.email != null) {
          EmailNotificationService().sendPerformanceUpdatedNotification(user.email!, playerName);
        }
      } else {
        final player = PlayerModel(
          id: '', // Service will generate ID
          name: playerName,
          role: _selectedRole!,
          matches: int.tryParse(_matchesController.text) ?? 0,
          runs: int.tryParse(_runsController.text) ?? 0,
          wickets: int.tryParse(_wicketsController.text) ?? 0,
          teamId: widget.teamId!,
          createdAt: DateTime.now(),
        );
        await _firestoreService.addPlayer(widget.teamId!, player);

        // Send player added email
        if (user != null && user.email != null) {
          final team = await _firestoreService.getTeam(widget.teamId!);
          EmailNotificationService().sendPlayerAddedNotification(
              user.email!, playerName, team?.teamName ?? 'Your Team');
        }
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Player ${_isEditing ? 'updated' : 'added'} successfully'),
            backgroundColor: AppConstants.primaryColor,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Player' : 'Add Player'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Player Name'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedRole,
              decoration: const InputDecoration(labelText: 'Role'),
              items: _roles.map((role) {
                return DropdownMenuItem(
                  value: role,
                  child: Text(role),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedRole = value;
                });
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _matchesController,
              decoration: const InputDecoration(labelText: 'Matches Played'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _runsController,
              decoration: const InputDecoration(labelText: 'Runs'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _wicketsController,
              decoration: const InputDecoration(labelText: 'Wickets'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _savePlayer,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('SAVE PLAYER'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
