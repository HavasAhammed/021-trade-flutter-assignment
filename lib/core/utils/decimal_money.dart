import 'package:equatable/equatable.dart';

/// Decimal-safe Money value object backed by integer minor currency units (paise).
/// 1 INR = 100 Paise.
class DecimalMoney extends Equatable implements Comparable<DecimalMoney> {
  final int paise;

  const DecimalMoney._(this.paise);

  /// Create money from integer paise
  factory DecimalMoney.fromPaise(int paise) => DecimalMoney._(paise);

  /// Create money safely from double rupees by rounding to nearest integer paise
  factory DecimalMoney.fromRupees(double rupees) {
    if (rupees.isNaN || rupees.isInfinite) return const DecimalMoney._(0);
    return DecimalMoney._((rupees * 100).round());
  }

  static const DecimalMoney zero = DecimalMoney._(0);

  double toRupees() => paise / 100.0;

  DecimalMoney operator +(DecimalMoney other) =>
      DecimalMoney._(paise + other.paise);

  DecimalMoney operator -(DecimalMoney other) =>
      DecimalMoney._(paise - other.paise);

  DecimalMoney operator *(num factor) {
    if (factor is int) {
      return DecimalMoney._(paise * factor);
    }
    return DecimalMoney._((paise * factor).round());
  }

  DecimalMoney operator /(num divisor) {
    if (divisor == 0) return const DecimalMoney._(0);
    return DecimalMoney._((paise / divisor).round());
  }

  bool get isNegative => paise < 0;
  bool get isPositive => paise > 0;
  bool get isZero => paise == 0;

  @override
  int compareTo(DecimalMoney other) => paise.compareTo(other.paise);

  @override
  List<Object?> get props => [paise];

  @override
  String toString() => 'DecimalMoney(₹${(paise / 100.0).toStringAsFixed(2)})';
}
