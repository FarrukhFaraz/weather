import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_info/core/utils/constants.dart';
import 'package:weather_info/presentation/weather/cubit/weather_cubit.dart';

class LocationPermissionScreen extends StatelessWidget {
  final String errorMessage;
  final bool isPermanentlyDenied;

  const LocationPermissionScreen({
    super.key,
    required this.errorMessage,
    this.isPermanentlyDenied = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Location Permission'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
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
              errorMessage,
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
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () async {
                  await context.read<WeatherCubit>().openLocationSettings();
                },
                icon: const Icon(Icons.location_on),
                label: const Text('Open Location Settings'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
            ] else ...[
              FilledButton.icon(
                onPressed: () async {
                  await context.read<WeatherCubit>().retryWithLocation();
                  if (context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
            ],
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).pushNamed(RouteNames.search);
              },
              icon: const Icon(Icons.search),
              label: const Text('Search for a City'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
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
}
