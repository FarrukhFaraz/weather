import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_info/presentation/weather/cubit/weather_cubit.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search City')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'City name',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (value) => _search(context),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => _search(context),
              child: const Text('Search'),
            ),
          ],
        ),
      ),
    );
  }

  void _search(BuildContext context) {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    context.read<WeatherCubit>().searchCity(text);
    Navigator.of(context).pop();
  }
}
