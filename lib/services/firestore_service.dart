import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/player_model.dart';
import '../models/team_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- Team Operations ---

  Future<void> addTeam(String teamName) async {
    try {
      final docRef = _db.collection('teams').doc();
      final team = TeamModel(
        id: docRef.id,
        teamName: teamName,
        createdAt: DateTime.now(),
      );
      await docRef.set(team.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<TeamModel>> getTeams() {
    return _db
        .collection('teams')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => TeamModel.fromMap(doc.data())).toList());
  }

  Future<TeamModel?> getTeam(String id) async {
    try {
      final doc = await _db.collection('teams').doc(id).get();
      if (doc.exists && doc.data() != null) {
        return TeamModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateTeam(String id, String newName) async {
    try {
      await _db.collection('teams').doc(id).update({
        'teamName': newName,
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteTeam(String id) async {
    try {
      // Delete players subcollection first
      final playersSnapshot =
          await _db.collection('teams').doc(id).collection('players').get();
      
      final batch = _db.batch();
      for (var doc in playersSnapshot.docs) {
        batch.delete(doc.reference);
      }
      
      // Delete the team document
      batch.delete(_db.collection('teams').doc(id));
      
      await batch.commit();
    } catch (e) {
      rethrow;
    }
  }

  // --- Player Operations ---

  Future<void> addPlayer(String teamId, PlayerModel player) async {
    try {
      final docRef = _db.collection('teams').doc(teamId).collection('players').doc();
      final newPlayer = PlayerModel(
        id: docRef.id,
        name: player.name,
        role: player.role,
        matches: player.matches,
        runs: player.runs,
        wickets: player.wickets,
        teamId: teamId,
        createdAt: DateTime.now(),
      );
      await docRef.set(newPlayer.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Stream<List<PlayerModel>> getPlayers(String teamId) {
    return _db
        .collection('teams')
        .doc(teamId)
        .collection('players')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => PlayerModel.fromMap(doc.data())).toList());
  }

  Stream<List<PlayerModel>> getAllPlayers() {
    return _db
        .collectionGroup('players')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => PlayerModel.fromMap(doc.data())).toList());
  }

  Future<void> updatePlayer(
      String teamId, String playerId, Map<String, dynamic> data) async {
    try {
      await _db
          .collection('teams')
          .doc(teamId)
          .collection('players')
          .doc(playerId)
          .update(data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deletePlayer(String teamId, String playerId) async {
    try {
      await _db
          .collection('teams')
          .doc(teamId)
          .collection('players')
          .doc(playerId)
          .delete();
    } catch (e) {
      rethrow;
    }
  }
}
