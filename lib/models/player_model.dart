import 'package:cloud_firestore/cloud_firestore.dart';

class PlayerModel {
  final String id;
  final String name;
  final String role;
  final int matches;
  final int runs;
  final int wickets;
  final String teamId;
  final DateTime createdAt;

  PlayerModel({
    required this.id,
    required this.name,
    required this.role,
    required this.matches,
    required this.runs,
    required this.wickets,
    required this.teamId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'role': role,
        'matches': matches,
        'runs': runs,
        'wickets': wickets,
        'teamId': teamId,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  static PlayerModel fromMap(Map<String, dynamic> map) {
    return PlayerModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      role: map['role'] ?? '',
      matches: map['matches'] ?? 0,
      runs: map['runs'] ?? 0,
      wickets: map['wickets'] ?? 0,
      teamId: map['teamId'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
