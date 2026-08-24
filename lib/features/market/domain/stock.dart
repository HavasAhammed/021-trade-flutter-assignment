import 'package:equatable/equatable.dart';

enum PriceDirection { up, down, unchanged }

class Stock extends Equatable {
  final String symbol;
  final String name;
  final double currentPrice;
  final double previousPrice;
  final DateTime? lastUpdated;
  final PriceDirection direction;

  const Stock({
    required this.symbol,
    required this.name,
    required this.currentPrice,
    required this.previousPrice,
    this.lastUpdated,
    this.direction = PriceDirection.unchanged,
  });

  double get absoluteChange => currentPrice - previousPrice;
  double get percentageChange =>
      previousPrice == 0 ? 0.0 : (absoluteChange / previousPrice) * 100;

  Stock copyWith({
    String? symbol,
    String? name,
    double? currentPrice,
    double? previousPrice,
    DateTime? lastUpdated,
    PriceDirection? direction,
  }) {
    return Stock(
      symbol: symbol ?? this.symbol,
      name: name ?? this.name,
      currentPrice: currentPrice ?? this.currentPrice,
      previousPrice: previousPrice ?? this.previousPrice,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      direction: direction ?? this.direction,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'name': name,
      'currentPrice': currentPrice,
      'previousPrice': previousPrice,
      'lastUpdated': lastUpdated?.toIso8601String(),
    };
  }

  factory Stock.fromJson(Map<String, dynamic> json) {
    return Stock(
      symbol: json['symbol'] as String,
      name: json['name'] as String,
      currentPrice: (json['currentPrice'] as num).toDouble(),
      previousPrice: (json['previousPrice'] as num).toDouble(),
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'] as String)
          : null,
    );
  }

  @override
  List<Object?> get props => [
        symbol,
        name,
        currentPrice,
        previousPrice,
        lastUpdated,
        direction,
      ];
}
