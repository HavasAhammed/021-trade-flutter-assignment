import 'package:equatable/equatable.dart';

enum OrderType { buy, sell }

class TradeOrder extends Equatable {
  final String id;
  final String symbol;
  final OrderType type;
  final int quantity;
  final double executionPriceRupees;
  final double totalAmountRupees;
  final DateTime timestamp;

  const TradeOrder({
    required this.id,
    required this.symbol,
    required this.type,
    required this.quantity,
    required this.executionPriceRupees,
    required this.totalAmountRupees,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'symbol': symbol,
      'type': type.name,
      'quantity': quantity,
      'executionPriceRupees': executionPriceRupees,
      'totalAmountRupees': totalAmountRupees,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory TradeOrder.fromJson(Map<String, dynamic> json) {
    return TradeOrder(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      type: OrderType.values.firstWhere((e) => e.name == json['type']),
      quantity: json['quantity'] as int,
      executionPriceRupees: (json['executionPriceRupees'] as num).toDouble(),
      totalAmountRupees: (json['totalAmountRupees'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  @override
  List<Object?> get props => [
        id,
        symbol,
        type,
        quantity,
        executionPriceRupees,
        totalAmountRupees,
        timestamp,
      ];
}
