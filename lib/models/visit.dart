import 'dart:convert';

enum Outcome { interested, followUp, notInterested }

extension OutcomeLabel on Outcome {
  String get label => switch (this) {
        Outcome.interested => 'Interested',
        Outcome.followUp => 'Follow up',
        Outcome.notInterested => 'Not interested',
      };
}

class Visit {
  const Visit({
    required this.id,
    required this.shop,
    required this.outcome,
    required this.note,
    required this.createdAt,
    this.synced = false,
    this.attempts = 0,
  });

  final String id;
  final String shop;
  final Outcome outcome;
  final String note;
  final DateTime createdAt;
  final bool synced;
  final int attempts;

  Visit copyWith({bool? synced, int? attempts}) => Visit(
        id: id,
        shop: shop,
        outcome: outcome,
        note: note,
        createdAt: createdAt,
        synced: synced ?? this.synced,
        attempts: attempts ?? this.attempts,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'shop': shop,
        'outcome': outcome.name,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
        'synced': synced,
        'attempts': attempts,
      };

  factory Visit.fromJson(Map<String, dynamic> json) => Visit(
        id: json['id'] as String,
        shop: json['shop'] as String,
        outcome: Outcome.values.byName(json['outcome'] as String),
        note: json['note'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        synced: json['synced'] as bool? ?? false,
        attempts: json['attempts'] as int? ?? 0,
      );
}

String encodeVisits(List<Visit> visits) =>
    jsonEncode(visits.map((visit) => visit.toJson()).toList());

List<Visit> decodeVisits(String data) => (jsonDecode(data) as List<dynamic>)
    .map((item) => Visit.fromJson(item as Map<String, dynamic>))
    .toList();
