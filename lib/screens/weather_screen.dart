import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/city.dart';
import '../models/weather.dart';
import '../providers/city_provider.dart';
import '../providers/weather_providers.dart';

class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weather = ref.watch(weatherProvider);
    final city = ref.watch(selectedCityProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Weather'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(weatherProvider),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const CityButtons(),
            const SizedBox(height: 40),
            Text(city.name, style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 24),
            Expanded(
              child: Center(
                child: weather.when(
                  skipLoadingOnRefresh: false,
                  skipLoadingOnReload: false,
                  loading: () => const CircularProgressIndicator(),
                  data: (data) => WeatherInfo(weather: data),
                  error: (error, _) => WeatherError(error: error),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CityButtons extends ConsumerWidget {
  const CityButtons({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedCityProvider);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        for (final city in City.all)
          ChoiceChip(
            label: Text(city.name),
            selected: city.name == selected.name,
            onSelected: (_) =>
                ref.read(selectedCityProvider.notifier).selectCity(city),
          ),
      ],
    );
  }
}

class WeatherInfo extends StatelessWidget {
  final Weather weather;

  const WeatherInfo({super.key, required this.weather});

  IconData get _icon {
    if (weather.temperature >= 30) return Icons.wb_sunny;
    if (weather.temperature >= 18) return Icons.wb_cloudy;
    return Icons.ac_unit;
  }

  Color get _color {
    if (weather.temperature >= 30) return Colors.orange;
    if (weather.temperature >= 18) return Colors.amber;
    return Colors.lightBlue;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(_icon, size: 80, color: _color),
        const SizedBox(height: 16),
        Text('${weather.temperature} °C', style: textTheme.displayMedium),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.air),
            const SizedBox(width: 8),
            Text('${weather.windSpeed} km/h', style: textTheme.titleLarge),
          ],
        ),
      ],
    );
  }
}

class WeatherError extends ConsumerWidget {
  final Object error;

  const WeatherError({super.key, required this.error});

  String get _message {
    if (error is DioException) {
      final type = (error as DioException).type;
      if (type == DioExceptionType.connectionError ||
          type == DioExceptionType.connectionTimeout) {
        return 'No internet connection.\nPlease check your network.';
      }
    }
    return 'Something went wrong while loading the weather.';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.wifi_off, size: 64, color: Colors.red),
        const SizedBox(height: 16),
        Text(
          _message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.red, fontSize: 18),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () => ref.invalidate(weatherProvider),
          icon: const Icon(Icons.refresh),
          label: const Text('Try again'),
        ),
      ],
    );
  }
}
