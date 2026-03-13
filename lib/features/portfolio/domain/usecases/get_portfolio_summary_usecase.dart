import '../entities/portfolio_holding.dart';
import '../entities/portfolio_summary.dart';

class GetPortfolioSummaryUseCase {
  const GetPortfolioSummaryUseCase();

  PortfolioSummary call(List<PortfolioHolding> holdings) {
    if (holdings.isEmpty) {
      return const PortfolioSummary.empty();
    }

    final totalValue = holdings.fold<double>(
      0,
      (sum, holding) => sum + holding.marketValue,
    );
    final totalCost = holdings.fold<double>(
      0,
      (sum, holding) => sum + holding.costBasis,
    );
    final totalCo2 = holdings.fold<double>(
      0,
      (sum, holding) => sum + holding.co2ImpactTons,
    );

    final weightedEsg =
        holdings.fold<double>(
          0,
          (sum, holding) =>
              sum + (holding.marketValue * holding.sustainability.esgScore),
        ) /
        totalValue;

    final weightedIntensity =
        holdings.fold<double>(
          0,
          (sum, holding) =>
              sum +
              (holding.marketValue *
                  holding.sustainability.carbonIntensityKgPerDollar),
        ) /
        totalValue;

    final intensityScore = (100 - ((weightedIntensity / 1.6) * 100)).clamp(
      0,
      100,
    );

    final greenScore = ((weightedEsg * 0.7) + (intensityScore * 0.3)).clamp(
      0,
      100,
    );

    PortfolioHolding? cleanestHolding;
    PortfolioHolding? highestImpactHolding;

    for (final holding in holdings) {
      if (cleanestHolding == null ||
          holding.sustainability.esgScore >
              cleanestHolding.sustainability.esgScore) {
        cleanestHolding = holding;
      }

      if (highestImpactHolding == null ||
          holding.co2ImpactTons > highestImpactHolding.co2ImpactTons) {
        highestImpactHolding = holding;
      }
    }

    return PortfolioSummary(
      totalValue: totalValue,
      totalCostBasis: totalCost,
      totalGainLoss: totalValue - totalCost,
      totalCo2ImpactTons: totalCo2,
      averageEsgScore: weightedEsg,
      greenScore: greenScore.toDouble(),
      holdingCount: holdings.length,
      cleanestHolding: cleanestHolding,
      highestImpactHolding: highestImpactHolding,
    );
  }
}
