import 'package:equatable/equatable.dart';

class Watchlist extends Equatable {
  final String id;
  final String name;
  final List<String> symbols;
  final DateTime createdAt;

  const Watchlist({
    required this.id,
    required this.name,
    required this.symbols,
    required this.createdAt,
  });

  Watchlist copyWith({
    String? id,
    String? name,
    List<String>? symbols,
    DateTime? createdAt,
  }) {
    return Watchlist(
      id: id ?? this.id,
      name: name ?? this.name,
      symbols: symbols ?? this.symbols,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'symbols': symbols,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Watchlist.fromJson(Map<String, dynamic> json) {
    return Watchlist(
      id: json['id'] as String,
      name: json['name'] as String,
      symbols: List<String>.from(json['symbols'] as List),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  @override
  List<Object?> get props => [id, name, symbols, createdAt];
}
