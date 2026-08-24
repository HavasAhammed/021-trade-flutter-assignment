import 'package:equatable/equatable.dart';
import '../../../core/utils/decimal_money.dart';

class Holding extends Equatable {
  final String symbol;
  final int quantity;
  final double averageCostRupees;

  const Holding({
    required this.symbol,
    required this.quantity,
    required this.averageCostRupees,
  });

  DecimalMoney get investedMoney =>
      DecimalMoney.fromRupees(averageCostRupees) * quantity;

  double get investedValueRupees => quantity * averageCostRupees;

  double currentValueRupees(double currentPrice) => quantity * currentPrice;

  DecimalMoney currentMoney(double currentPrice) =>
      DecimalMoney.fromRupees(currentPrice) * quantity;

  double profitLossRupees(double currentPrice) =>
      currentValueRupees(currentPrice) - investedValueRupees;

  double profitLossPercentage(double currentPrice) {
    if (investedValueRupees == 0) return 0.0;
    return (profitLossRupees(currentPrice) / investedValueRupees) * 100;
  }

  Holding copyWith({
    String? symbol,
    int? quantity,
    double? averageCostRupees,
  }) {
    return Holding(
      symbol: symbol ?? this.symbol,
      quantity: quantity ?? this.quantity,
      averageCostRupees: averageCostRupees ?? this.averageCostRupees,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'quantity': quantity,
      'averageCostRupees': averageCostRupees,
    };
  }

  factory Holding.fromJson(Map<String, dynamic> json) {
    return Holding(
      symbol: json['symbol'] as String,
      quantity: json['quantity'] as int,
      averageCostRupees: (json['averageCostRupees'] as num).toDouble(),
    );
  }

  @override
  List<Object?> get props => [symbol, quantity, averageCostRupees];
}
