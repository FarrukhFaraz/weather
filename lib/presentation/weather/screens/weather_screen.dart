import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_info/core/utils/constants.dart';
import 'package:weather_info/core/utils/theme_cubit.dart';
import 'package:weather_info/presentation/weather/cubit/weather_cubit.dart';
import 'package:weather_info/presentation/weather/cubit/weather_state.dart';
import 'package:weather_info/presentation/weather/widgets/current_summary_card.dart';
import 'package:weather_info/presentation/weather/widgets/metrics_grid.dart';
import 'package:weather_info/presentation/weather/widgets/hourly_chart.dart';
import 'package:weather_info/presentation/weather/widgets/forecast_day_list.dart';
import 'package:weather_info/presentation/weather/screens/location_permission_screen.dart';

class WeatherScreen extends StatelessWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<WeatherCubit, WeatherState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          // Check if it's a location permission error
          if (state.errorMessage!.contains('permanently denied') ||
              state.errorMessage!.contains('Location permission')) {
            _showLocationPermissionScreen(context, state.errorMessage!);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage!)),
            );
          }
          // Clear error after handling
          context.read<WeatherCubit>().clearError();
        }
      },
      builder: (context, state) {
        if (state.isLoading && state.currentWeather == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state.currentWeather == null && state.errorMessage != null) {
          return _buildLocationErrorScreen(context, state);
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Weather'),
            actions: [
              IconButton(
                tooltip: 'Search',
                icon: const Icon(Icons.search),
                onPressed: () =>
                    Navigator.of(context).pushNamed(RouteNames.search),
              ),
              IconButton(
                tooltip: 'Favorites',
                icon: const Icon(Icons.favorite_outline),
                onPressed: () =>
                    Navigator.of(context).pushNamed(RouteNames.favorites),
              ),
              PopupMenuButton<String>(
                onSelected: (value) async {
                  switch (value) {
                    case 'toggle_theme':
                      context.read<ThemeCubit>().toggle();
                      break;
                    case 'toggle_unit':
                      await context.read<WeatherCubit>().toggleUnit();
                      break;
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem<String>(
                    value: 'toggle_theme',
                    child: Row(children: [
                      Icon(Icons.brightness_6_outlined),
                      SizedBox(width: 8),
                      Text('Toggle Theme')
                    ]),
                  ),
                  PopupMenuItem<String>(
                    value: 'toggle_unit',
                    child: Row(children: [
                      const Icon(Icons.thermostat_outlined),
                      const SizedBox(width: 8),
                      Text('Unit: °${state.unit}')
                    ]),
                  ),
                ],
              ),
            ],
          ),
          body: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(const [
                    CurrentSummaryCard(),
                    SizedBox(height: 16),
                    MetricsGrid(),
                    SizedBox(height: 16),
                    Text('Hourly forecast',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    SizedBox(height: 8),
                    HourlyChart(),
                    SizedBox(height: 16),
                    Text('Next days',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    SizedBox(height: 8),
                    ForecastDayList(),
                  ]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLocationErrorScreen(BuildContext context, WeatherState state) {
    final isPermanentlyDenied =
        state.errorMessage!.contains('permanently denied');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather'),
        actions: [
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.of(context).pushNamed(RouteNames.search),
          ),
          IconButton(
            tooltip: 'Favorites',
            icon: const Icon(Icons.favorite_outline),
            onPressed: () =>
                Navigator.of(context).pushNamed(RouteNames.favorites),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isPermanentlyDenied
                  ? Icons.location_off
                  : Icons.location_on_outlined,
              size: 80,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              isPermanentlyDenied
                  ? 'Location Access Required'
                  : 'Enable Location Access',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              state.errorMessage!,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            if (isPermanentlyDenied) ...[
              FilledButton.icon(
                onPressed: () async {
                  await context.read<WeatherCubit>().openAppSettings();
                },
                icon: const Icon(Icons.settings),
                label: const Text('Open App Settings'),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () async {
                  await context.read<WeatherCubit>().openLocationSettings();
                },
                icon: const Icon(Icons.location_on),
                label: const Text('Open Location Settings'),
              ),
            ] else ...[
              FilledButton.icon(
                onPressed: () async {
                  await context.read<WeatherCubit>().retryWithLocation();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
              ),
            ],
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).pushNamed(RouteNames.search);
              },
              icon: const Icon(Icons.search),
              label: const Text('Search for a City'),
            ),
            const SizedBox(height: 24),
            Text(
              'You can still use the app by searching for any city manually.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showLocationPermissionScreen(
      BuildContext context, String errorMessage) {
    final isPermanentlyDenied = errorMessage.contains('permanently denied');
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => LocationPermissionScreen(
          errorMessage: errorMessage,
          isPermanentlyDenied: isPermanentlyDenied,
        ),
      ),
    );
  }
}
