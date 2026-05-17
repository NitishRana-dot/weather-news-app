import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:weather_app/api/Api.dart';
import 'package:weather_app/models/currentweatherModel/currentweathermodel.dart';
import 'package:weather_app/models/foreestweatherModel/forestweathermodel_page.dart';

class AuthServices {
  Future<WeatherModel?> currentweather({required String city}) async {
    try {
      final response = await http.get(
        Uri.parse(
          '${Apicontants.baseUrl}${Apicontants.currentWeatherPath}?key=${Apicontants.apikey}&q=$city',
        ),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);
        return WeatherModel.fromJson(jsonData);
      } else {
        print('Error: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Exception: $e');
      return null;
    }
  }

  // ==========forest model here=============

  Future<ForecastWeatherModel?> forestcate({required String city}) async {
    try {
      final response = await http.get(
        Uri.parse(
          '${Apicontants.baseUrl}${Apicontants.forecastWeatherPath}?key=${Apicontants.apikey}&q=$city',
        ),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);
        return ForecastWeatherModel.fromJson(jsonData);
      } else {
        print('Error: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Exception: $e');
      return null;
    }
  }
}
