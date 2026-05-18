import 'dart:async';
import 'package:flutter/material.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:weather_app/auth/auth_service.dart';
import 'package:weather_app/models/foreestweatherModel/forestweathermodel_page.dart';

class ForestcastPages extends StatefulWidget {
  final String? city;
  const ForestcastPages({super.key, this.city});

  @override
  State<ForestcastPages> createState() => _ForestcastPagesState();
}

class _ForestcastPagesState extends State<ForestcastPages>
    with TickerProviderStateMixin {
  final AuthServices _authServices = AuthServices();
  ForecastWeatherModel? _forecastData;
  bool _isLoading = false;
  String _city = 'Ranchi';
  late AnimationController _fadeController;
  late AnimationController _slideController;
  int _selectedDayIndex = 0;

  @override
  void initState() {
    super.initState();
    _city = widget.city ?? _city;
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeController.forward();
    _slideController.forward();
    _fetchForecast();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  Future<void> _fetchForecast() async {
    setState(() {
      _isLoading = true;
    });

    final forecast = await _authServices.forestcate(city: _city);

    setState(() {
      _forecastData = forecast;
      _isLoading = false;
    });
  }

  String _getWeatherIcon(String? condition) {
    if (condition == null) return '☀️';
    final text = condition.toLowerCase();
    if (text.contains('sunny') || text.contains('clear')) return '☀️';
    if (text.contains('cloud')) return '☁️';
    if (text.contains('rain') || text.contains('drizzle')) return '🌧️';
    if (text.contains('snow')) return '❄️';
    if (text.contains('thunder')) return '⛈️';
    if (text.contains('fog') || text.contains('mist')) return '🌫️';
    return '🌤️';
  }

  Color _getWeatherColor(String? condition) {
    if (condition == null) return Colors.blue;
    final text = condition.toLowerCase();
    if (text.contains('sunny') || text.contains('clear')) return Colors.orange;
    if (text.contains('cloud')) return Colors.grey;
    if (text.contains('rain') || text.contains('drizzle')) return Colors.blue;
    if (text.contains('snow')) return Colors.cyan;
    if (text.contains('thunder')) return Colors.purple;
    return Colors.blue;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              _getBackgroundColor(),
              _getBackgroundColor().withOpacity(0.7),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildSearchBar(),
              Expanded(
                child: _isLoading
                    ? _buildLoadingWidget()
                    : _forecastData == null
                    ? _buildErrorWidget()
                    : _buildForecastContent(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getBackgroundColor() {
    if (_forecastData?.current?.isDay == 0) {
      return Colors.indigo.shade900;
    }
    final condition =
        _forecastData?.current?.condition?.text?.toLowerCase() ?? '';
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
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
            onPressed: () => Navigator.pop(context),
          ),
          if (_forecastData?.location?.name != null)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    _forecastData!.location!.name!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (_forecastData?.location?.country != null)
                    Text(
                      _forecastData!.location!.country!,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 14,
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Icon(Icons.search, color: Colors.white),
            ),
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search city...',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                  border: InputBorder.none,
                ),
                style: const TextStyle(color: Colors.white),
                onSubmitted: (query) {
                  if (query.isNotEmpty) {
                    setState(() {
                      _city = query;
                    });
                    _fetchForecast();
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: Colors.white),
          const SizedBox(height: 20),
          AnimatedTextKit(
            animatedTexts: [
              TypewriterAnimatedText(
                'Loading forecast...',
                textStyle: const TextStyle(color: Colors.white, fontSize: 18),
                speed: const Duration(milliseconds: 100),
              ),
            ],
            totalRepeatCount: 1,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.white, size: 60),
          const SizedBox(height: 20),
          const Text(
            'Failed to load forecast',
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _fetchForecast,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.blue,
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildForecastContent() {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildCurrentWeather(),
          const SizedBox(height: 20),
          _buildHourlyForecast(),
          const SizedBox(height: 20),
          _buildDailyForecast(),
        ],
      ),
    );
  }

  Widget _buildCurrentWeather() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_forecastData?.current?.tempC != null)
                    Text(
                      '${_forecastData!.current!.tempC!.toInt()}°C',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  if (_forecastData?.current?.condition?.text != null)
                    Text(
                      _forecastData!.current!.condition!.text!,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 20,
                      ),
                    ),
                ],
              ),
              Text(
                _getWeatherIcon(_forecastData?.current?.condition?.text),
                style: const TextStyle(fontSize: 64),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildWeatherDetail(
                Icons.water_drop,
                'Humidity',
                '${_forecastData?.current?.humidity ?? 0}%',
              ),
              _buildWeatherDetail(
                Icons.air,
                'Wind',
                '${_forecastData?.current?.windKph?.toInt() ?? 0} km/h',
              ),
              _buildWeatherDetail(
                Icons.visibility,
                'Visibility',
                '${_forecastData?.current?.visKm ?? 0} km',
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms).slideY();
  }

  Widget _buildWeatherDetail(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildHourlyForecast() {
    final hours = _forecastData?.forecast?.forecastday?.first?.hour ?? [];
    return Container(
      height: 120,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: hours.length > 24 ? 24 : hours.length,
        itemBuilder: (context, index) {
          final hour = hours[index];
          return Container(
            width: 70,
            margin: const EdgeInsets.only(right: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _formatTime(hour.time),
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
                const SizedBox(height: 5),
                Text(
                  _getWeatherIcon(hour.condition?.text),
                  style: const TextStyle(fontSize: 28),
                ),
                const SizedBox(height: 5),
                Text(
                  '${hour.tempC?.toInt() ?? 0}°',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ).animate().fadeIn(duration: 600.ms, delay: 200.ms).slideX();
  }

  String _formatTime(String? time) {
    if (time == null) return '';
    try {
      final dateTime = DateTime.parse(time);
      return '${dateTime.hour}:00';
    } catch (e) {
      return '';
    }
  }

  Widget _buildDailyForecast() {
    final days = _forecastData?.forecast?.forecastday ?? [];
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '7-Day Forecast',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 15),
          ...days.asMap().entries.map((entry) {
            final index = entry.key;
            final day = entry.value;
            return _buildDayItem(day, index);
          }),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms, delay: 400.ms).slideY();
  }

  Widget _buildDayItem(ForecastDay day, int index) {
    final isSelected = _selectedDayIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedDayIndex = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isSelected
                ? [Colors.white.withOpacity(0.4), Colors.white.withOpacity(0.2)]
                : [Colors.white.withOpacity(0.15), Colors.white.withOpacity(0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? Colors.white.withOpacity(0.6)
                : Colors.white.withOpacity(0.1),
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _formatDate(day.date),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isSelected ? 18 : 16,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                  if (isSelected && day.day?.condition?.text != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      day.day!.condition!.text!,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 12,
                      ),
                    ),
                  ]
                ],
              ),
            ),
            Expanded(
              child: Text(
                _getWeatherIcon(day.day?.condition?.text),
                style: TextStyle(fontSize: isSelected ? 40 : 32),
                textAlign: TextAlign.center,
              ).animate(target: isSelected ? 1 : 0).scale(duration: 200.ms),
            ),
            Expanded(
              flex: 2,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${day.day?.maxtempC?.toInt() ?? 0}°',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isSelected ? 22 : 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${day.day?.mintempC?.toInt() ?? 0}°',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: isSelected ? 18 : 16,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(
                    Icons.water_drop,
                    color: Colors.blue.shade200,
                    size: isSelected ? 20 : 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${day.day?.dailyChanceOfRain ?? 0}%',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: isSelected ? 16 : 14,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ).animate().fadeIn(duration: 400.ms, delay: (index * 100).ms).slideX(begin: 0.2, end: 0),
    );
  }

  String _formatDate(String? date) {
    if (date == null) return '';
    try {
      final dateTime = DateTime.parse(date);
      final now = DateTime.now();
      final difference = dateTime.difference(now);

      if (difference.inDays == 0) return 'Today';
      if (difference.inDays == 1) return 'Tomorrow';

      return '${dateTime.day}/${dateTime.month}';
    } catch (e) {
      return date;
    }
  }
}
