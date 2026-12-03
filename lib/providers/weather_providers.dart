import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/weather.dart';
import '../repo/weather_repo.dart';
import 'city_provider.dart';
import 'dio_provider.dart';

final weatherRepoProvider = Provider<WeatherRepo>((ref) {
  final dio = ref.watch(dioProvider);
  return WeatherRepo(dio);
});

final weatherProvider = FutureProvider<Weather>((ref) {
  final repo = ref.watch(weatherRepoProvider);
  // Watching the selected city makes Riverpod reload the weather
  // automatically whenever the city changes.
  final city = ref.watch(selectedCityProvider);
  return repo.getWeather(city.latitude, city.longitude);
});
