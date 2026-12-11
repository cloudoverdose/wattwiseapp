import '../exceptions/error_code.dart';
import '../exceptions/invalid_data_error.dart';
import '../models/cost_method.dart';

abstract class CostStrategy {
  final double tariff;

  CostStrategy(this.tariff) {
    if (!(tariff > 0) || tariff.isInfinite) {
      throw const InvalidDataError(ErrorCode.invalidTariff);
    }
  }

  CostMethod get method;

  double cost(double kwh);
}
