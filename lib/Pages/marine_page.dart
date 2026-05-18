import 'package:flutter/material.dart';
import 'package:weather_app/auth/auth_service.dart';
import 'package:flutter_animate/flutter_animate.dart';

class MarinePage extends StatefulWidget {
  final String city;
  const MarinePage({super.key, required this.city});

  @override
  State<MarinePage> createState() => _MarinePageState();
}

class _MarinePageState extends State<MarinePage> {
  final AuthServices _authServices = AuthServices();
  Map<String, dynamic>? _marineData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMarineData();
  }

  Future<void> _fetchMarineData() async {
    final data = await _authServices.marineWeather(city: widget.city);
    setState(() {
      _marineData = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.teal.shade900,
              Colors.blue.shade900,
              Colors.indigo.shade900,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: Colors.white))
                    : _marineData == null
                        ? _buildError()
                        : _buildMarineContent(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Marine & Sailing',
                  style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                ),
                Text(
                  widget.city,
                  style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 16),
                ),
              ],
            ),
          ),
          const Icon(Icons.sailing, color: Colors.white, size: 30),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.sailing_outlined, color: Colors.white54, size: 60),
          const SizedBox(height: 16),
          const Text(
            'Marine data not available\nfor this location.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white.withOpacity(0.2)),
            child: const Text('Go Back', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildMarineContent() {
    final forecast = _marineData?['forecast']?['forecastday'] as List?;
    if (forecast == null || forecast.isEmpty) return _buildError();
    
    final day = forecast[0]['day'];
    final hourList = forecast[0]['hour'] as List?;
    if (hourList == null || hourList.isEmpty) return _buildError();
    
    // Fallback to 0 if current hour is somehow out of bounds
    int currentHourIndex = DateTime.now().hour;
    if (currentHourIndex >= hourList.length) currentHourIndex = 0;
    final hourData = hourList[currentHourIndex];
    
    final waterTemp = hourData['water_temp_c'] ?? 0.0;
    final swellHeight = hourData['swell_ht_mt'] ?? 0.0;
    final waveHeight = hourData['sig_ht_mt'] ?? 0.0;
    final swellDir = hourData['swell_dir_16_point'] ?? '--';
    
    final tidesList = day['tides']?[0]?['tide'] as List? ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMainCard(waterTemp, waveHeight, swellHeight, swellDir),
          const SizedBox(height: 24),
          if (tidesList.isNotEmpty) ...[
            const Text(
              'Tides Today',
              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildTidesList(tidesList),
          ] else ...[
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text('No tide data available for this location.', style: TextStyle(color: Colors.white.withOpacity(0.6))),
              ),
            )
          ]
        ],
      ),
    );
  }

  Widget _buildMainCard(var waterTemp, var waveHeight, var swellHeight, String swellDir) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 15, spreadRadius: 2),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMarineItem(Icons.waves, 'Wave Height', '${waveHeight}m'),
              _buildMarineItem(Icons.thermostat, 'Water Temp', '${waterTemp}°C'),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(color: Colors.white24),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMarineItem(Icons.pool, 'Swell Height', '${swellHeight}m'),
              _buildMarineItem(Icons.explore, 'Swell Dir', swellDir),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.3, end: 0);
  }

  Widget _buildMarineItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.cyanAccent, size: 36),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildTidesList(List tides) {
    return Column(
      children: tides.map((tide) {
        final tideType = tide['tide_type'] ?? 'Unknown';
        final tideTime = tide['tide_time'] ?? '--:--';
        final tideHeight = tide['tide_height_mt'] ?? '0.0';
        
        final isHigh = tideType.toString().toLowerCase().contains('high');

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    isHigh ? Icons.arrow_upward : Icons.arrow_downward,
                    color: isHigh ? Colors.greenAccent : Colors.redAccent,
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tideType, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      Text(tideTime, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14)),
                    ],
                  ),
                ],
              ),
              Text('${tideHeight}m', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
        ).animate().fadeIn().slideX();
      }).toList(),
    );
  }
}
