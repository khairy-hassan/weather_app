import 'package:dio/dio.dart';

import '../models/weather.dart';

class WeatherRepo {
  final Dio dio;

  const WeatherRepo(this.dio);

  static const _url = 'https://api.open-meteo.com/v1/forecast';

  Future<Weather> getWeather(double latitude, double longitude) async {
    final response = await dio.get(
      _url,
      queryParameters: {
        'latitude': latitude,
        'longitude': longitude,
        'current': 'temperature_2m,wind_speed_10m',
      },
    );
    return Weather.fromJson(response.data as Map<String, dynamic>);
  }
}
