import 'package:dio/dio.dart';

import '../../../../core/config/app_config.dart';
import '../models/sustainability_profile_model.dart';
import 'demo_catalog.dart';

class SustainabilityRemoteDataSource {
  SustainabilityRemoteDataSource({required this.dio});

  final Dio dio;

  Future<SustainabilityProfileModel> fetchProfile(
    String symbol, {
    String? companyName,
  }) async {
    if (!AppConfig.hasSustainabilityApi) {
      return DemoCatalog.sustainability(symbol, companyName: companyName);
    }

    try {
      final path = AppConfig.sustainabilityApiPath.replaceAll(
        '{symbol}',
        symbol.toUpperCase(),
      );

      final response = await dio.get<Map<String, dynamic>>(
        path,
        options: Options(
          headers: {
            'Authorization': 'Bearer ${AppConfig.sustainabilityApiKey}',
          },
        ),
      );

      final data = response.data;
      if (data == null) {
        return DemoCatalog.sustainability(symbol, companyName: companyName);
      }

      return SustainabilityProfileModel.fromApiJson(
        data,
        symbol: symbol,
        companyName: companyName,
      );
    } on DioException {
      return DemoCatalog.sustainability(symbol, companyName: companyName);
    }
  }
}
