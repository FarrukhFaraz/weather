import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_info/core/utils/theme_cubit.dart';
import 'package:weather_info/presentation/weather/cubit/weather_cubit.dart';
import 'package:weather_info/presentation/weather/cubit/weather_state.dart';

class MetricsGrid extends StatelessWidget {
  const MetricsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WeatherCubit, WeatherState>(
      builder: (context, state) {
        final current = state.currentWeather;
        if (current == null) return const SizedBox.shrink();
        final tiles = <_MetricTile>[
          _MetricTile('Wind', '${current.wind?.speed?.toStringAsFixed(1) ?? '-'} m/s'),
          _MetricTile('Humidity', '${current.main?.humidity ?? '-'}%'),
          _MetricTile('Pressure', '${current.main?.pressure ?? '-'} hPa'),
          _MetricTile('Visibility', '${(current.visibility ?? 0) / 1000} km'),
        ];
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2,
          ),
          itemCount: tiles.length,
          itemBuilder: (context, i) {
            final t = tiles[i];
            return BlocBuilder<ThemeCubit, ThemeState>(
              builder: (context, state) {
                return Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(t.label, style: Theme.of(context).textTheme.labelMedium),
                        const SizedBox(height: 4),
                        Text(t.value, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _MetricTile {
  final String label;
  final String value;

  const _MetricTile(this.label, this.value);
}
