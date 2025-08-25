import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_info/core/utils/unit_converter.dart';
import 'package:weather_info/presentation/weather/cubit/weather_cubit.dart';
import 'package:weather_info/presentation/weather/cubit/weather_state.dart';

class HourlyChart extends StatelessWidget {
  const HourlyChart({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WeatherCubit, WeatherState>(builder: (context, state) {
      final items = state.forecast?.forecastItem ?? [];
      if (items.isEmpty) return const SizedBox.shrink();
      final spots = <FlSpot>[];
      for (int i = 0; i < items.length && i < 12; i++) {
        final tK = items[i].main?.temp ?? 0.0;
        final t =
            double.tryParse(UnitConverter.formatTemp(tK, state.unit)) ?? 0;
        spots.add(FlSpot(i.toDouble(), t));
      }
      final color = Theme.of(context).colorScheme.primary;
      final fill = color.withValues(alpha: 0.2);
      return SizedBox(
        height: 180,
        child: LineChart(
          LineChartData(
            gridData: const FlGridData(show: false),
            titlesData: const FlTitlesData(show: false),
            borderData: FlBorderData(show: false),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                color: color,
                barWidth: 3,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(show: true, color: fill),
              ),
            ],
          ),
        ),
      );
    });
  }
}
