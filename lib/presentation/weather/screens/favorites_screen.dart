import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_info/presentation/weather/cubit/weather_cubit.dart';
import 'package:weather_info/presentation/weather/cubit/weather_state.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: BlocBuilder<WeatherCubit, WeatherState>(builder: (context, state) {
        final favorites = state.favorites;
        if (favorites.isEmpty) {
          return const Center(child: Text('No favorites yet'));
        }
        return ListView.separated(
          itemCount: favorites.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final city = favorites[index];
            return ListTile(
              title: Text(city),
              onTap: () {
                context.read<WeatherCubit>().searchCity(city);
                Navigator.of(context).pop();
              },
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () =>
                    context.read<WeatherCubit>().removeFavorite(city),
              ),
            );
          },
        );
      }),
    );
  }
}
