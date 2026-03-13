import 'portfolio_holding.dart';

class PortfolioSummary {
  const PortfolioSummary({
    required this.totalValue,
    required this.totalCostBasis,
    required this.totalGainLoss,
    required this.totalCo2ImpactTons,
    required this.averageEsgScore,
    required this.greenScore,
    required this.holdingCount,
    this.cleanestHolding,
    this.highestImpactHolding,
  });

  const PortfolioSummary.empty()
    : totalValue = 0,
      totalCostBasis = 0,
      totalGainLoss = 0,
      totalCo2ImpactTons = 0,
      averageEsgScore = 0,
      greenScore = 0,
      holdingCount = 0,
      cleanestHolding = null,
      highestImpactHolding = null;

  final double totalValue;
  final double totalCostBasis;
  final double totalGainLoss;
  final double totalCo2ImpactTons;
  final double averageEsgScore;
  final double greenScore;
  final int holdingCount;
  final PortfolioHolding? cleanestHolding;
  final PortfolioHolding? highestImpactHolding;

  bool get isEmpty => holdingCount == 0;

  String get band {
    if (greenScore >= 80) {
      return 'Planet Positive';
    }
    if (greenScore >= 65) {
      return 'Sustainable Core';
    }
    if (greenScore >= 50) {
      return 'Mixed Exposure';
    }
    return 'Heavy Impact';
  }
}
