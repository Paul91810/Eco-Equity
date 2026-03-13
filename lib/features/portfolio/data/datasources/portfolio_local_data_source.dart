import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'demo_catalog.dart';
import '../models/holding_draft_model.dart';

class PortfolioLocalDataSource {
  PortfolioLocalDataSource(this._sharedPreferences);

  static const _portfolioKey = 'eco_equity_saved_portfolio';

  final SharedPreferences _sharedPreferences;

  Future<List<HoldingDraftModel>> loadPortfolio() async {
    final rawData = _sharedPreferences.getString(_portfolioKey);
    if (rawData == null || rawData.isEmpty) {
      return DemoCatalog.starterPortfolio()
          .map(HoldingDraftModel.fromEntity)
          .toList(growable: false);
    }

    final decoded = jsonDecode(rawData) as List<dynamic>;
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(HoldingDraftModel.fromJson)
        .toList(growable: false);
  }

  Future<void> savePortfolio(List<HoldingDraftModel> drafts) async {
    final jsonValue = jsonEncode(
      drafts.map((draft) => draft.toJson()).toList(),
    );
    await _sharedPreferences.setString(_portfolioKey, jsonValue);
  }
}
