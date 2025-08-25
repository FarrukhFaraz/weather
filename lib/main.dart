import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_info/core/utils/constants.dart';
import 'package:weather_info/core/utils/theme_cubit.dart';
import 'package:weather_info/presentation/splash/splash_screen.dart';
import 'package:weather_info/presentation/weather/cubit/weather_cubit.dart';
import 'package:weather_info/presentation/weather/repository/weather_repository.dart';
import 'package:weather_info/presentation/weather/screens/favorites_screen.dart';
import 'package:weather_info/presentation/weather/screens/search_screen.dart';
import 'package:weather_info/presentation/weather/screens/weather_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = WeatherRepository();
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ThemeCubit()..load()),
        BlocProvider(create: (_) => WeatherCubit(repository)..initialize()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue, brightness: Brightness.light),
              useMaterial3: true,
            ),
            darkTheme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue, brightness: Brightness.dark),
              useMaterial3: true,
            ),
            themeMode: themeState.themeMode,
            initialRoute: '/',
            routes: {
              '/': (_) => const SplashScreen(),
              RouteNames.weather: (_) => const WeatherScreen(),
              RouteNames.search: (_) => const SearchScreen(),
              RouteNames.favorites: (_) => const FavoritesScreen(),
            },
          );
        },
      ),
    );
  }
}
