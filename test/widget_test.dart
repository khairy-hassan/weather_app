import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/models/weather.dart';
import 'package:weather_app/repo/weather_repo.dart';
import 'package:weather_app/providers/weather_providers.dart';
import 'package:weather_app/screens/weather_screen.dart';

class FakeWeatherRepo extends WeatherRepo {
  FakeWeatherRepo() : super(Dio());

  final calls = <double>[];

  @override
  Future<Weather> getWeather(double latitude, double longitude) async {
    calls.add(latitude);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return Weather(temperature: latitude, windSpeed: 5);
  }
}

void main() {
  test('Weather.fromJson reads values from "current"', () {
    final weather = Weather.fromJson({
      'current': {'temperature_2m': 22, 'wind_speed_10m': 11.2},
    });
    expect(weather.temperature, 22.0);
    expect(weather.windSpeed, 11.2);
  });

  testWidgets('shows loading, then data, and reloads on city change', (
    tester,
  ) async {
    final repo = FakeWeatherRepo();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [weatherRepoProvider.overrideWithValue(repo)],
        child: const MaterialApp(home: WeatherScreen()),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('30.04 °C'), findsOneWidget);

    await tester.tap(find.text('London'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('51.51 °C'), findsOneWidget);
    expect(repo.calls, [30.04, 51.51]);
  });
}
