import 'device.dart';

class EnergyUsage {
  final Device device;
  final double kwh;
  final double cost;
  final double share;

  const EnergyUsage({
    required this.device,
    required this.kwh,
    required this.cost,
    required this.share,
  });
}
