import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter/material.dart';

class WeatherService {
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';
  static final String _apiKey = dotenv.env['OPENWEATHER_API_KEY'] ?? '';

  // Get current location weather
  static Future<Map<String, dynamic>?> getCurrentLocationWeather() async {
    try {
      // Check permissions
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location services are disabled');
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permissions are denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are permanently denied');
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Fetch weather data
      return await _fetchWeatherByCoordinates(
        position.latitude,
        position.longitude,
      );
    } catch (e) {
      print('Error getting current location weather: $e');
      return null;
    }
  }

  // Get weather by city name
  static Future<Map<String, dynamic>?> getWeatherByCity(String cityName) async {
    try {
      final url = '$_baseUrl/weather?q=$cityName&appid=$_apiKey&units=metric';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _parseWeatherData(data);
      } else {
        throw Exception('Failed to load weather data');
      }
    } catch (e) {
      print('Error getting weather by city: $e');
      return null;
    }
  }

  // Fetch weather by coordinates
  static Future<Map<String, dynamic>?> _fetchWeatherByCoordinates(
    double lat,
    double lon,
  ) async {
    try {
      final url =
          '$_baseUrl/weather?lat=$lat&lon=$lon&appid=$_apiKey&units=metric';
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _parseWeatherData(data);
      } else {
        throw Exception('Failed to load weather data');
      }
    } catch (e) {
      print('Error fetching weather by coordinates: $e');
      return null;
    }
  }

  // Parse weather data from API response
  static Map<String, dynamic> _parseWeatherData(Map<String, dynamic> data) {
    final weatherList = data['weather'] as List?;
    final weather = (weatherList != null && weatherList.isNotEmpty)
        ? weatherList[0]
        : {};
    final main = data['main'] ?? {};
    final wind = data['wind'] ?? {};

    return {
      'location': data['name'] ?? 'Unknown',
      'temperature': main['temp']?.round().toString() ?? '--',
      'condition': weather['main'] ?? '--',
      'description': weather['description'] ?? '--',
      'icon': _getWeatherIcon(weather['main'] ?? ''),
      'humidity': main['humidity']?.toString() ?? '--',
      'windSpeed': wind['speed'] != null
          ? (wind['speed'] is num
                ? wind['speed'].toStringAsFixed(1)
                : wind['speed'].toString())
          : '--',
      'feelsLike': main['feels_like']?.round().toString() ?? '--',
      'pressure': main['pressure']?.toString() ?? '--',
      'visibility': data.containsKey('visibility')
          ? ((data['visibility'] ?? 0) / 1000).toStringAsFixed(1)
          : '--',
    };
  }

  // Get Flutter icon based on weather condition
  static IconData _getWeatherIcon(String condition) {
    switch (condition.toLowerCase()) {
      case 'clear':
        return Icons.wb_sunny;
      case 'clouds':
        return Icons.wb_cloudy;
      case 'rain':
      case 'drizzle':
        return Icons.grain;
      case 'thunderstorm':
        return Icons.flash_on;
      case 'snow':
        return Icons.ac_unit;
      case 'mist':
      case 'fog':
        return Icons.foggy;
      default:
        return Icons.wb_sunny;
    }
  }
}
