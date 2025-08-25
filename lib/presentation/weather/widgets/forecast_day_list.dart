import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:weather_info/core/utils/unit_converter.dart';
import 'package:weather_info/presentation/weather/cubit/weather_cubit.dart';
import 'package:weather_info/presentation/weather/cubit/weather_state.dart';
import 'package:weather_info/presentation/weather/widgets/weather_icon_helper.dart';

class ForecastDayList extends StatefulWidget {
  const ForecastDayList({super.key});

  @override
  State<ForecastDayList> createState() => _ForecastDayListState();
}

class _ForecastDayListState extends State<ForecastDayList>
    with TickerProviderStateMixin {
  final Map<String, bool> _expandedItems = {};
  final Map<String, AnimationController> _animationControllers = {};
  final Map<String, Animation<double>> _animations = {};

  @override
  void dispose() {
    for (final controller in _animationControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _toggleExpansion(String key) {
    setState(() {
      _expandedItems[key] = !(_expandedItems[key] ?? false);

      if (!_animationControllers.containsKey(key)) {
        _animationControllers[key] = AnimationController(
          duration: const Duration(milliseconds: 300),
          vsync: this,
        );
        _animations[key] = CurvedAnimation(
          parent: _animationControllers[key]!,
          curve: Curves.easeInOut,
        );
      }

      if (_expandedItems[key]!) {
        _animationControllers[key]!.forward();
      } else {
        _animationControllers[key]!.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WeatherCubit, WeatherState>(builder: (context, state) {
      final items = state.forecast?.forecastItem ?? [];
      if (items.isEmpty) return const SizedBox.shrink();

      // Group by date (yyyy-MM-dd)
      final Map<String, List<int>> groups = {};
      for (var i = 0; i < items.length; i++) {
        final dtTxt = items[i].dtTxt ?? '';
        final dateKey = dtTxt.split(' ').first;
        groups.putIfAbsent(dateKey, () => []).add(i);
      }

      final keys = groups.keys.take(7).toList();

      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: keys.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, idx) {
          final key = keys[idx];
          final indices = groups[key]!;
          final dayItems = indices.map((i) => items[i]).toList();
          final first = dayItems.first;

          // Calculate min/max temperatures
          final temps = dayItems.map((e) => e.main?.temp ?? 0.0).toList();
          final minTemp = temps.reduce((a, b) => a < b ? a : b);
          final maxTemp = temps.reduce((a, b) => a > b ? a : b);

          // Calculate average rain probability
          final avgPop = dayItems
                  .map((e) => e.pop ?? 0.0)
                  .fold<double>(0, (a, b) => a + b) /
              dayItems.length;

          final date = DateTime.tryParse(key.replaceAll('/', '-')) ??
              DateTime.now().add(Duration(days: idx));
          final dateText = DateFormat('EEE, MMM d').format(date);

          return _ForecastDayTile(
            dateText: dateText,
            weatherIcon: first.weather?.first.icon,
            minTemp: minTemp,
            maxTemp: maxTemp,
            description: first.weather?.first.description ?? '',
            rainProbability: avgPop,
            dayItems: dayItems,
            unit: state.unit,
            isExpanded: _expandedItems[key] ?? false,
            animation: _animations[key],
            onTap: () => _toggleExpansion(key),
          );
        },
      );
    });
  }
}

class _ForecastDayTile extends StatelessWidget {
  final String dateText;
  final String? weatherIcon;
  final double minTemp;
  final double maxTemp;
  final String description;
  final double rainProbability;
  final List<dynamic> dayItems;
  final String unit;
  final bool isExpanded;
  final Animation<double>? animation;
  final VoidCallback onTap;

  const _ForecastDayTile({
    required this.dateText,
    required this.weatherIcon,
    required this.minTemp,
    required this.maxTemp,
    required this.description,
    required this.rainProbability,
    required this.dayItems,
    required this.unit,
    required this.isExpanded,
    required this.animation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          leading: Icon(
            WeatherIconHelper.getWeatherIcon(weatherIcon),
            color: WeatherIconHelper.getWeatherColor(weatherIcon, context),
            size: 32,
          ),
          title: Text(dateText, style: Theme.of(context).textTheme.titleMedium),
          subtitle: Text(description),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${UnitConverter.formatTemp(maxTemp, unit)}° / ${UnitConverter.formatTemp(minTemp, unit)}°',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 8),
              AnimatedRotation(
                turns: isExpanded ? 0.5 : 0,
                duration: const Duration(milliseconds: 300),
                child: Icon(
                  Icons.keyboard_arrow_down,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (animation != null)
          SizeTransition(
            sizeFactor: animation!,
            child: _ForecastDayDetails(
              dayItems: dayItems,
              unit: unit,
              rainProbability: rainProbability,
            ),
          ),
      ],
    );
  }
}

class _ForecastDayDetails extends StatelessWidget {
  final List<dynamic> dayItems;
  final String unit;
  final double rainProbability;

  const _ForecastDayDetails({
    required this.dayItems,
    required this.unit,
    required this.rainProbability,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .surfaceContainerHighest
            .withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Rain probability
          if (rainProbability > 0)
            Row(
              children: [
                Icon(Icons.water_drop, size: 16, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  '${(rainProbability * 100).toInt()}% chance of rain',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          if (rainProbability > 0) const SizedBox(height: 12),

          // Hourly breakdown
          Text(
            'Hourly breakdown',
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          ...dayItems.take(8).map((item) {
            final time = DateTime.tryParse(item.dtTxt ?? '') ?? DateTime.now();
            final timeText = DateFormat('HH:mm').format(time);
            final temp = item.main?.temp ?? 0.0;
            final icon = item.weather?.first.icon;
            final desc = item.weather?.first.description ?? '';

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  SizedBox(
                    width: 50,
                    child: Text(timeText,
                        style: Theme.of(context).textTheme.bodySmall),
                  ),
                  Icon(
                    WeatherIconHelper.getWeatherIcon(icon),
                    color: WeatherIconHelper.getWeatherColor(icon, context),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      desc,
                      style: Theme.of(context).textTheme.bodySmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '${UnitConverter.formatTemp(temp, unit)}°',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
