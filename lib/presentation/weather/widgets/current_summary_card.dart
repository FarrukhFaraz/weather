import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:weather_info/core/utils/unit_converter.dart';
import 'package:weather_info/presentation/weather/cubit/weather_cubit.dart';
import 'package:weather_info/presentation/weather/cubit/weather_state.dart';
import 'package:weather_info/presentation/weather/widgets/weather_icon_helper.dart';

class CurrentSummaryCard extends StatelessWidget {
  const CurrentSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WeatherCubit, WeatherState>(builder: (context, state) {
      final current = state.currentWeather;
      if (current == null) return const SizedBox.shrink();

      final nowText = DateFormat('MMM d, h:mma').format(DateTime.now());
      final tempK = current.main?.temp ?? 0.0;
      final weatherIcon = current.weather?.first.icon;
      final cityName = current.name ?? '';
      final isFavorite = state.favorites.contains(cityName);

      return Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(nowText,
                            style: Theme.of(context).textTheme.labelMedium),
                        const SizedBox(height: 4),
                        Text('$cityName, ${current.sys?.country ?? ''}',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () async {
                      if (isFavorite) {
                        await context
                            .read<WeatherCubit>()
                            .removeFavorite(cityName);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content:
                                    Text('Removed $cityName from favorites')),
                          );
                        }
                      } else {
                        await context
                            .read<WeatherCubit>()
                            .addFavorite(cityName);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text('Added $cityName to favorites')),
                          );
                        }
                      }
                    },
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        key: ValueKey(isFavorite),
                        color: isFavorite
                            ? Colors.red
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Icon(
                    WeatherIconHelper.getWeatherIcon(weatherIcon),
                    size: 36,
                    color:
                        WeatherIconHelper.getWeatherColor(weatherIcon, context),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${UnitConverter.formatTemp(tempK, state.unit)}°${state.unit}',
                    style: Theme.of(context)
                        .textTheme
                        .displaySmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Feels like ${UnitConverter.formatTemp(current.main?.feelsLike ?? tempK, state.unit)}°${state.unit}. '
                        '${current.weather?.first.description ?? ''}'
                    .toUpperCase(),
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      );
    });
  }
}
