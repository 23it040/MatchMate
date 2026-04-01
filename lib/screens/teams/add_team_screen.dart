import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../models/team_model.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/email_notification_service.dart';
import '../../utils/constants.dart';

class AddTeamScreen extends StatefulWidget {
  final TeamModel? team;
  const AddTeamScreen({super.key, this.team});

  @override
  State<AddTeamScreen> createState() => _AddTeamScreenState();
}

class _AddTeamScreenState extends State<AddTeamScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.team != null) {
      _nameController.text = widget.team!.teamName;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveTeam() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final String teamName = _nameController.text.trim();
      if (widget.team != null) {
        await _firestoreService.updateTeam(widget.team!.id, teamName);
      } else {
        await _firestoreService.addTeam(teamName);
        
        // Send email notification for new team creation
        final user = _authService.currentUser;
        if (user != null && user.email != null) {
          EmailNotificationService().sendTeamCreatedNotification(user.email!, teamName);
        }
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.team != null ? 'Team updated successfully' : 'Team created successfully'),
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
        title: Text(widget.team != null ? 'Edit Team' : 'Add Team'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Team Name',
                  hintText: 'Enter team name (e.g. Mumbai Indians)',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a team name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveTeam,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(widget.team != null ? 'UPDATE TEAM' : 'SAVE TEAM'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
