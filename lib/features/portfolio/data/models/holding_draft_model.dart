import '../../domain/entities/portfolio_holding_draft.dart';

class HoldingDraftModel extends PortfolioHoldingDraft {
  const HoldingDraftModel({
    required super.symbol,
    required super.companyName,
    required super.exchange,
    required super.shares,
    required super.averageCost,
  });

  factory HoldingDraftModel.fromEntity(PortfolioHoldingDraft draft) {
    return HoldingDraftModel(
      symbol: draft.symbol,
      companyName: draft.companyName,
      exchange: draft.exchange,
      shares: draft.shares,
      averageCost: draft.averageCost,
    );
  }

  factory HoldingDraftModel.fromJson(Map<String, dynamic> json) {
    return HoldingDraftModel(
      symbol: (json['symbol'] as String? ?? '').toUpperCase(),
      companyName: json['companyName'] as String? ?? '',
      exchange: json['exchange'] as String? ?? 'Manual',
      shares: (json['shares'] as num? ?? 0).toDouble(),
      averageCost: (json['averageCost'] as num? ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'companyName': companyName,
      'exchange': exchange,
      'shares': shares,
      'averageCost': averageCost,
    };
  }
}
