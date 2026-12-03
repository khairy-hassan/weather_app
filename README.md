# Live Weather App – Section 8

Flutter weather app using **Riverpod** + **Dio** and the free [Open-Meteo](https://open-meteo.com/) API.

## Features
- Real weather (temperature + wind speed) from Open-Meteo
- Choose a city (Cairo, Amman, Riyadh, Dubai, London) – weather reloads automatically because `weatherProvider` watches `selectedCityProvider`
- Loading / data / error states with `AsyncValue.when`
- Bonus: Refresh button (`ref.invalidate`), friendly offline error with "Try again", temperature icon (hot / mild / cold)
- No `setState` or `FutureBuilder` – everything is Riverpod

## Structure
```
lib/
  models/     weather.dart, city.dart
  repo/       weather_repo.dart
  providers/  dio_provider.dart, city_provider.dart, weather_providers.dart
  screens/    weather_screen.dart
```

## Screenshots
| Loading | Data |
|---|---|
| ![Loading](screenshots/loading_state.jpg) | ![Data](screenshots/data_state.jpg) |
