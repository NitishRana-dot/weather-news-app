import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:weather_app/auth/auth_service.dart';
import 'package:weather_app/models/currentweatherModel/currentweathermodel.dart';
import 'package:weather_app/Pages/forestcast_pages.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage>
    with TickerProviderStateMixin {
  final AuthServices _authServices = AuthServices();
  WeatherModel? _weatherData;
  bool _isLoading = false;
  String _city = 'Ranchi';
  String _searchQuery = '';
  Position? _currentPosition;
  MapController _mapController = MapController();
  late AnimationController _cloudController;
  late AnimationController _sunController;
  int _selectedTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _cloudController = AnimationController(
      duration: Duration(seconds: 30),
      vsync: this,
    )..repeat();
    _sunController = AnimationController(
      duration: Duration(seconds: 15),
      vsync: this,
    )..repeat();
    // Don't auto-fetch location on init to avoid errors
    _fetchWeather();
  }

  @override
  void dispose() {
    _cloudController.dispose();
    _sunController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isLoading = true;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await Geolocator.openLocationSettings();
        if (!serviceEnabled) {
          setState(() {
            _isLoading = false;
          });
          _fetchWeather();
          return;
        }
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _isLoading = false;
          });
          _fetchWeather();
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _isLoading = false;
        });
        _fetchWeather();
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _currentPosition = position;
      });

      // Reverse geocoding to get city name
      await _fetchWeatherByCoordinates(position.latitude, position.longitude);
    } catch (e) {
      print('Error getting location: $e');
      setState(() {
        _isLoading = false;
      });
      // Fallback to default city
      _fetchWeather();
    }
  }

  Future<void> _fetchWeatherByCoordinates(double lat, double lon) async {
    final weather = await _authServices.currentweather(city: '$lat,$lon');
    setState(() {
      _weatherData = weather;
      _isLoading = false;
      if (weather?.location?.name != null) {
        _city = weather!.location!.name!;
      }
    });
  }

  Future<void> _fetchWeather() async {
    setState(() {
      _isLoading = true;
    });

    final weather = await _authServices.currentweather(city: _city);

    setState(() {
      _weatherData = weather;
      _isLoading = false;
    });
  }

  void _onSearch(String query) {
    if (query.isNotEmpty) {
      setState(() {
        _city = query;
        _searchQuery = query;
      });
      _fetchWeather();
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                _getGradientColor(),
                _getGradientColor().withOpacity(0.7),
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                _buildSearchBar(),
                _buildTabBar(),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildWeatherTab(),
                      _buildMapTab(),
                      _buildSearchTab(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getGradientColor() {
    if (_weatherData?.current?.isDay == 0) {
      return Colors.indigo.shade900;
    }
    final condition =
        _weatherData?.current?.condition?.text?.toLowerCase() ?? '';
    if (condition.contains('rain') || condition.contains('drizzle')) {
      return Colors.blueGrey.shade800;
    } else if (condition.contains('cloud') || condition.contains('overcast')) {
      return Colors.blue.shade700;
    } else if (condition.contains('sunny') || condition.contains('clear')) {
      return Colors.orange.shade400;
    }
    return Colors.blue.shade600;
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_weatherData?.location?.name != null)
                Text(
                  _weatherData!.location!.name!,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              if (_weatherData?.location?.country != null)
                Text(
                  _weatherData!.location!.country!,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 16,
                  ),
                ),
            ],
          ),
          IconButton(
            icon: Icon(Icons.my_location, color: Colors.white, size: 30),
            onPressed: _getCurrentLocation,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Icon(Icons.search, color: Colors.white),
            ),
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search city or state...',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                  border: InputBorder.none,
                ),
                style: TextStyle(color: Colors.white),
                onSubmitted: _onSearch,
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Icon(Icons.mic, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return TabBar(
      indicatorColor: Colors.white,
      labelColor: Colors.white,
      unselectedLabelColor: Colors.white.withOpacity(0.6),
      tabs: [
        Tab(text: 'Weather'),
        Tab(text: 'Map'),
        Tab(text: 'Search'),
      ],
    );
  }

  Widget _buildWeatherTab() {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 20),
            Text('Loading weather...', style: TextStyle(color: Colors.white)),
          ],
        ),
      );
    }

    if (_weatherData == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 60, color: Colors.white),
            SizedBox(height: 20),
            Text(
              'Failed to load weather',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _fetchWeather,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.blue,
              ),
              child: Text('Retry'),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            _buildAnimatedClouds(),
            SizedBox(height: 30),
            _buildTemperatureDisplay(),
            SizedBox(height: 30),
            _buildWeatherCondition(),
            SizedBox(height: 30),
            _buildWeatherDetails(),
            SizedBox(height: 30),
            _buildHourlyForecast(),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedClouds() {
    return Container(
      height: 150,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 10,
            left: -50,
            child: AnimatedBuilder(
              animation: _cloudController,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(_cloudController.value * 300, 0),
                  child: Icon(
                    Icons.cloud,
                    size: 80,
                    color: Colors.white.withOpacity(0.3),
                  ),
                );
              },
            ),
          ),
          Positioned(
            top: 40,
            right: -50,
            child: AnimatedBuilder(
              animation: _cloudController,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(-_cloudController.value * 250, 0),
                  child: Icon(
                    Icons.cloud,
                    size: 60,
                    color: Colors.white.withOpacity(0.2),
                  ),
                );
              },
            ),
          ),
          Positioned(
            top: 80,
            left: -30,
            child: AnimatedBuilder(
              animation: _cloudController,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(_cloudController.value * 200, 0),
                  child: Icon(
                    Icons.cloud,
                    size: 50,
                    color: Colors.white.withOpacity(0.15),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTemperatureDisplay() {
    return Center(
      child: Column(
        children: [
          Image.network(
            'https:${_weatherData!.current?.condition?.icon ?? ''}',
            width: 120,
            height: 120,
            errorBuilder: (context, error, stackTrace) {
              return Icon(Icons.cloud, size: 100, color: Colors.white);
            },
          ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
          SizedBox(height: 20),
          AnimatedTextKit(
            animatedTexts: [
              ScaleAnimatedText(
                '${_weatherData!.current?.tempC?.toStringAsFixed(1)}°C',
                textStyle: TextStyle(
                  color: Colors.white,
                  fontSize: 80,
                  fontWeight: FontWeight.bold,
                ),
                scalingFactor: 0.5,
              ),
            ],
            totalRepeatCount: 1,
          ),
          SizedBox(height: 10),
          Text(
            'Feels like ${_weatherData!.current?.feelslikeC?.toStringAsFixed(1)}°C',
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherCondition() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildConditionItem(
            Icons.water_drop,
            'Humidity',
            '${_weatherData!.current?.humidity}%',
          ),
          _buildConditionItem(
            Icons.air,
            'Wind',
            '${_weatherData!.current?.windKph?.toStringAsFixed(1)} km/h',
          ),
          _buildConditionItem(
            Icons.visibility,
            'Visibility',
            '${_weatherData!.current?.visKm?.toStringAsFixed(1)} km',
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.3, end: 0);
  }

  Widget _buildConditionItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 30),
        SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12),
        ),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildWeatherDetails() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          _buildDetailRow(
            'Pressure',
            '${_weatherData!.current?.pressureMb?.toStringAsFixed(0)} mb',
          ),
          Divider(color: Colors.white.withOpacity(0.2)),
          _buildDetailRow(
            'UV Index',
            '${_weatherData!.current?.uv?.toStringAsFixed(1)}',
          ),
          Divider(color: Colors.white.withOpacity(0.2)),
          _buildDetailRow('Cloud Cover', '${_weatherData!.current?.cloud}%'),
          Divider(color: Colors.white.withOpacity(0.2)),
          _buildDetailRow(
            'Dew Point',
            '${_weatherData!.current?.dewpointC?.toStringAsFixed(1)}°C',
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.3, end: 0);
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 16,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHourlyForecast() {
    return Container(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 8,
        itemBuilder: (context, index) {
          final hour = (DateTime.now().hour + index) % 24;
          return Container(
            width: 70,
            margin: EdgeInsets.only(right: 12),
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(
                  '${hour.toString().padLeft(2, '0')}:00',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
                Icon(Icons.cloud, color: Colors.white, size: 24),
                Text(
                  '${(_weatherData!.current?.tempC ?? 0 + index * 0.5).toStringAsFixed(1)}°',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
              ],
            ),
          );
        },
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.3, end: 0);
  }

  Widget _buildMapTab() {
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: LatLng(
              _weatherData?.location?.lat ?? 23.35,
              _weatherData?.location?.lon ?? 85.33,
            ),
            initialZoom: 10.0,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.weather_app',
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: LatLng(
                    _weatherData?.location?.lat ?? 23.35,
                    _weatherData?.location?.lon ?? 85.33,
                  ),
                  width: 40,
                  height: 40,
                  child: Icon(Icons.location_on, color: Colors.red, size: 40),
                ),
              ],
            ),
          ],
        ),
        Positioned(
          bottom: 20,
          left: 20,
          right: 20,
          child: Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _weatherData?.location?.name ?? 'Location',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${_weatherData?.location?.lat?.toStringAsFixed(4)}, ${_weatherData?.location?.lon?.toStringAsFixed(4)}',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchTab() {
    final cities = [
      'Ranchi',
      'Delhi',
      'Mumbai',
      'Kolkata',
      'Chennai',
      'Bangalore',
      'Hyderabad',
      'Pune',
    ];

    return ListView.builder(
      padding: EdgeInsets.all(16),
      itemCount: cities.length,
      itemBuilder: (context, index) {
        final city = cities[index];
        return Card(
          margin: EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Icon(Icons.location_city),
            title: Text(city),
            trailing: Icon(Icons.arrow_forward_ios),
            onTap: () {
              setState(() {
                _city = city;
              });
              _fetchWeather();
              DefaultTabController.of(context)?.animateTo(0);
            },
          ),
        ).animate().fadeIn(duration: 300.ms).slideX(begin: 0.3, end: 0);
      },
    );
  }
}
