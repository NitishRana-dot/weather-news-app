import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:weather_app/api/Api.dart';
import 'package:weather_app/models/currentweatherModel/currentweathermodel.dart';
import 'package:weather_app/models/foreestweatherModel/forestweathermodel_page.dart';
import 'package:weather_app/models/searchModel/search_Model.dart';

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
          '${Apicontants.baseUrl}${Apicontants.forecastWeatherPath}?key=${Apicontants.apikey}&q=$city&days=7',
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

  // ==========search model here=============

  Future<List<SearchModel>> searchCity({required String query}) async {
    try {
      final response = await http.get(
        Uri.parse(
          '${Apicontants.baseUrl}${Apicontants.searchWeatherPath}?key=${Apicontants.apikey}&q=$query',
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = jsonDecode(response.body);
        return jsonData.map((json) => SearchModel.fromJson(json)).toList();
      } else {
        print('Error: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Exception: $e');
      return [];
    }
  }

  // ==========marine weather here=============

  Future<Map<String, dynamic>?> marineWeather({required String city}) async {
    try {
      final response = await http.get(
        Uri.parse(
          '${Apicontants.baseUrl}${Apicontants.marineWeatherPath}?key=${Apicontants.apikey}&q=$city&days=1',
        ),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print('Marine Error: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Marine Exception: $e');
      return null;
    }
  }
}
