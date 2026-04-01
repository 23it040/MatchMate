import 'package:cloud_firestore/cloud_firestore.dart';

class TeamModel {
  final String id;
  final String teamName;
  final DateTime createdAt;

  TeamModel({
    required this.id,
    required this.teamName,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'teamName': teamName,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  static TeamModel fromMap(Map<String, dynamic> map) {
    return TeamModel(
      id: map['id'] ?? '',
      teamName: map['teamName'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
