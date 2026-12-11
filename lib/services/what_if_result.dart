class WhatIfResult {
  final double kwhBefore;
  final double kwhAfter;
  final double costBefore;
  final double costAfter;

  const WhatIfResult({
    required this.kwhBefore,
    required this.kwhAfter,
    required this.costBefore,
    required this.costAfter,
  });

  double get kwhSaved => kwhBefore - kwhAfter;
  double get costSaved => costBefore - costAfter;
}
