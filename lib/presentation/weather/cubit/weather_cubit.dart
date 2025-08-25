import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:weather_info/core/network/api_error.dart';
import 'package:weather_info/presentation/weather/cubit/weather_state.dart';
import 'package:weather_info/presentation/weather/model/current_weather_model.dart';
import 'package:weather_info/presentation/weather/repository/weather_repository.dart';

enum LocationPermissionStatus {
  granted,
  denied,
  permanentlyDenied,
  unableToDetermine,
}

class WeatherCubit extends Cubit<WeatherState> {
  WeatherCubit(this._repository) : super(WeatherState.initial());

  final WeatherRepository _repository;

  Future<LocationPermissionStatus> checkLocationPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      emit(state.copyWith(
          errorMessage:
              'Location services are disabled. Please enable location services.'));
      return LocationPermissionStatus.unableToDetermine;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        emit(state.copyWith(
            errorMessage:
                'Location permission denied. Please grant location permission to get weather for your current location.'));
        return LocationPermissionStatus.denied;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      emit(state.copyWith(
          errorMessage:
              'Location permission permanently denied. Please enable location permission in settings to get weather for your current location.'));
      return LocationPermissionStatus.permanentlyDenied;
    }

    if (permission == LocationPermission.unableToDetermine) {
      emit(state.copyWith(
          errorMessage: 'Unable to determine location permission status.'));
      return LocationPermissionStatus.unableToDetermine;
    }

    return LocationPermissionStatus.granted;
  }

  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }

  Future<void> openAppSettings() async {
    await Geolocator.openAppSettings();
  }

  Future<void> initialize() async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    final unit = await _repository.loadUnit();
    final favorites = await _repository.loadFavorites();

    try {
      final permissionStatus = await checkLocationPermission();

      if (permissionStatus == LocationPermissionStatus.granted) {
        final position = await _determinePosition();
        final current = await _repository.getCurrentByCoords(
            position.latitude, position.longitude);
        final forecast = await _repository.get7DayForecast(
            current.coord?.lat ?? 0.0, current.coord?.lon ?? 0.0);
        emit(state.copyWith(
          isLoading: false,
          currentWeather: current,
          forecast: forecast,
          favorites: favorites,
          unit: unit,
          errorMessage: null,
        ));
      } else {
        // If no location permission, show error but don't fail completely
        emit(state.copyWith(
          isLoading: false,
          favorites: favorites,
          unit: unit,
          errorMessage: state.errorMessage,
        ));
      }
    } on ApiError catch (e) {
      emit(state.copyWith(
          isLoading: false,
          favorites: favorites,
          unit: unit,
          errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(
          isLoading: false,
          favorites: favorites,
          unit: unit,
          errorMessage: e.toString()));
    }
  }

  Future<void> searchCity(String city) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final CurrentWeatherModel current =
          await _repository.getCurrentByCity(city);
      final forecast = await _repository.get7DayForecast(
          current.coord?.lat ?? 0.0, current.coord?.lon ?? 0.0);
      emit(state.copyWith(
          isLoading: false,
          currentWeather: current,
          forecast: forecast,
          errorMessage: null));
    } on ApiError catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> retryWithLocation() async {
    await initialize();
  }

  Future<Position> _determinePosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
          'Location permissions are permanently denied, we cannot request permissions.');
    }

    return await Geolocator.getCurrentPosition();
  }

  Future<void> addFavorite(String city) async {
    final favorites = List<String>.from(state.favorites);
    if (!favorites.contains(city)) {
      favorites.add(city);
      await _repository.saveFavorites(favorites);
      emit(state.copyWith(favorites: favorites));
    }
  }

  Future<void> removeFavorite(String city) async {
    final favorites = List<String>.from(state.favorites);
    favorites.remove(city);
    await _repository.saveFavorites(favorites);
    emit(state.copyWith(favorites: favorites));
  }

  Future<void> toggleUnit() async {
    final newUnit = state.unit == 'C' ? 'F' : 'C';
    await _repository.saveUnit(newUnit);
    emit(state.copyWith(unit: newUnit));
  }

  void clearError() {
    emit(state.copyWith(errorMessage: null));
  }
}
