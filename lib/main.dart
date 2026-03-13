import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/portfolio/data/datasources/market_remote_data_source.dart';
import 'features/portfolio/data/datasources/portfolio_local_data_source.dart';
import 'features/portfolio/data/datasources/sustainability_remote_data_source.dart';
import 'features/portfolio/data/repositories/portfolio_repository_impl.dart';
import 'features/portfolio/domain/usecases/get_portfolio_summary_usecase.dart';
import 'features/portfolio/domain/usecases/get_stock_alternatives_usecase.dart';
import 'features/portfolio/domain/usecases/load_portfolio_usecase.dart';
import 'features/portfolio/domain/usecases/refresh_portfolio_usecase.dart';
import 'features/portfolio/domain/usecases/save_portfolio_usecase.dart';
import 'features/portfolio/domain/usecases/search_stocks_usecase.dart';
import 'features/portfolio/presentation/pages/dashboard_page.dart';
import 'features/portfolio/presentation/providers/portfolio_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final sharedPreferences = await SharedPreferences.getInstance();

  final marketDio = Dio(
    BaseOptions(
      baseUrl: AppConfig.stockApiBaseUrl,
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 8),
      headers: const {
        'Accept': 'application/json',
        'User-Agent': 'eco-equity-flutter-app',
      },
    ),
  );

  final sustainabilityDio = Dio(
    BaseOptions(
      baseUrl: AppConfig.sustainabilityApiBaseUrl,
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 8),
      headers: const {'Accept': 'application/json'},
    ),
  );

  final repository = PortfolioRepositoryImpl(
    marketRemoteDataSource: MarketRemoteDataSource(dio: marketDio),
    sustainabilityRemoteDataSource: SustainabilityRemoteDataSource(
      dio: sustainabilityDio,
    ),
    localDataSource: PortfolioLocalDataSource(sharedPreferences),
  );

  runApp(
    EcoEquityApp(sharedPreferences: sharedPreferences, repository: repository),
  );
}

class EcoEquityApp extends StatelessWidget {
  const EcoEquityApp({
    super.key,
    required this.sharedPreferences,
    required this.repository,
  });

  final SharedPreferences sharedPreferences;
  final PortfolioRepositoryImpl repository;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ThemeController(sharedPreferences),
        ),
        ChangeNotifierProvider(
          create: (_) => PortfolioProvider(
            loadPortfolioUseCase: LoadPortfolioUseCase(repository),
            savePortfolioUseCase: SavePortfolioUseCase(repository),
            refreshPortfolioUseCase: RefreshPortfolioUseCase(repository),
            searchStocksUseCase: SearchStocksUseCase(repository),
            getPortfolioSummaryUseCase: const GetPortfolioSummaryUseCase(),
            getStockAlternativesUseCase: GetStockAlternativesUseCase(
              repository,
            ),
          )..initialize(),
        ),
      ],
      child: Consumer<ThemeController>(
        builder: (context, themeController, _) {
          return MaterialApp(
            title: 'Eco Equity',
            debugShowCheckedModeBanner: false,
            themeMode: themeController.themeMode,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeAnimationDuration: const Duration(milliseconds: 420),
            themeAnimationCurve: Curves.easeInOutCubicEmphasized,
            home: const DashboardPage(),
          );
        },
      ),
    );
  }
}
