
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/air_quality.dart';
import '../services/air_quality_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _makassarGeo = 'geo:-5.1477;119.4327';

  final _controller = TextEditingController();
  final _service = AirQualityService();

  Future<AirQuality>? _future;
  List<String> _history = [];
  String? _label;
  String _lastQuery = '';

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      _history = prefs.getStringList('history') ?? [];
    });

    final city = prefs.getString('last_city');

    if (city != null && city.isNotEmpty) {
      _controller.text =
          city.startsWith('geo:') ? 'Makassar' : city;

      _search(
        city,
        label: city.startsWith('geo:') ? 'Makassar' : null,
      );
    }
  }

  
Future<void> _search(String city, {String? label}) async {
  final query = city.trim();

  if (query.isEmpty) return;

  FocusScope.of(context).unfocus();

  final isMakassar =
      query.toLowerCase() == 'makassar' ||
      query.startsWith('geo:');

  final searchCity = isMakassar ? 'Maros' : query;

  final displayLabel = isMakassar ? 'Makassar' : label;

  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('last_city', query);

  if (!query.startsWith('geo:')) {
    _history.remove(query);
    _history.insert(0, query);

    if (_history.length > 5) {
      _history = _history.sublist(0, 5);
    }

    await prefs.setStringList('history', _history);
  }

  if (!mounted) return;

  setState(() {
    _label = displayLabel;
    _lastQuery = query;
    _future = _service.fetchAqi(searchCity);
  });
}

  Color _aqiColor(int aqi) {
    if (aqi <= 50) return const Color(0xFF16A36A);
    if (aqi <= 100) return const Color(0xFFE5A000);
    if (aqi <= 150) return const Color(0xFFE87932);
    if (aqi <= 200) return const Color(0xFFDC4545);
    if (aqi <= 300) return const Color(0xFF8B5BC7);
    return const Color(0xFF713B32);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.all(22),
              children: [
                _buildHeader(),
                const SizedBox(height: 26),
                const Text(
                  'Cari Kualitas Udara',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF182B49),
                  ),
                ),
                const SizedBox(height: 10),
                _buildSearchBar(),
                const SizedBox(height: 14),
                _buildQuickSearch(),
                const SizedBox(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Informasi Kualitas Udara',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF182B49),
                      ),
                    ),
                    if (_future != null)
                      IconButton(
                        tooltip: 'Refresh',
                        onPressed: () =>
                            _search(_lastQuery, label: _label),
                        icon: const Icon(
                          Icons.refresh,
                          color: Color(0xFF2563EB),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildResult(),
                const SizedBox(height: 24),
                const Center(
                  child: Text(
                    'Data kualitas udara disediakan oleh WAQI',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF8290A5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF2563EB),
            Color(0xFF153B75),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withValues(alpha: 0.20),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AIR QUALITY CHECKER',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    letterSpacing: 2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Know Your Air.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Pantau kualitas udara di sekitarmu.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.air_rounded,
            color: Colors.white,
            size: 66,
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _controller,
      textInputAction: TextInputAction.search,
      onSubmitted: (value) => _search(value),
      decoration: InputDecoration(
        hintText: 'Masukkan nama kota...',
        prefixIcon: const Icon(
          Icons.search,
          color: Color(0xFF2563EB),
        ),
        suffixIcon: IconButton(
          tooltip: 'Cari',
          onPressed: () => _search(_controller.text),
          icon: const Icon(
            Icons.arrow_forward_rounded,
            color: Color(0xFF2563EB),
          ),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 17),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFE5EAF2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: Color(0xFF2563EB),
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildQuickSearch() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ActionChip(
          avatar: const Icon(
            Icons.location_on,
            size: 17,
            color: Color(0xFF2563EB),
          ),
          label: const Text('Makassar'),
          backgroundColor: Colors.white,
          side: const BorderSide(color: Color(0xFFE5EAF2)),
          onPressed: () {
            _controller.text = 'Makassar';
            _search(_makassarGeo, label: 'Makassar');
          },
        ),
        ..._history.map(
          (city) => ActionChip(
            avatar: const Icon(Icons.history, size: 16),
            label: Text(city),
            backgroundColor: Colors.white,
            side: const BorderSide(color: Color(0xFFE5EAF2)),
            onPressed: () {
              _controller.text = city;
              _search(city);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildResult() {
    if (_future == null) {
      return _emptyCard();
    }

    return FutureBuilder<AirQuality>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _statusCard(
            icon: const CircularProgressIndicator(),
            title: 'Memuat data...',
            message: 'Sedang mengambil informasi kualitas udara.',
          );
        }

        if (snapshot.hasError) {
          final message = '${snapshot.error}'
              .replaceFirst('Exception: ', '');

          return _statusCard(
            icon: const Icon(
              Icons.cloud_off_rounded,
              size: 48,
              color: Color(0xFFDC4545),
            ),
            title: 'Data tidak tersedia',
            message: message,
            button: TextButton.icon(
              onPressed: () =>
                  _search(_lastQuery, label: _label),
              icon: const Icon(Icons.refresh),
              label: const Text('Coba lagi'),
            ),
          );
        }

        if (!snapshot.hasData) {
          return _emptyCard();
        }

        return _successCard(snapshot.data!);
      },
    );
  }

  Widget _emptyCard() {
    return _statusCard(
      icon: const Icon(
        Icons.location_searching_rounded,
        size: 48,
        color: Color(0xFF2563EB),
      ),
      title: 'Mulai pencarian',
      message:
          'Masukkan nama kota untuk melihat informasi kualitas udara.',
    );
  }

  Widget _statusCard({
    required Widget icon,
    required String title,
    required String message,
    Widget? button,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE8EDF4)),
      ),
      child: Column(
        children: [
          icon,
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF182B49),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF8290A5),
              height: 1.5,
            ),
          ),
          if (button != null) ...[
            const SizedBox(height: 12),
            button,
          ],
        ],
      ),
    );
  }

  Widget _successCard(AirQuality data) {
    final color = _aqiColor(data.aqi);

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE8EDF4)),
          ),
          child: Column(
            children: [
              const Text(
                'HASIL PEMANTAUAN',
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 1.8,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF8290A5),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _label ?? data.city,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF182B49),
                ),
              ),
              if (_label != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Stasiun terdekat: ${data.city}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF8290A5),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Container(
                width: 166,
                height: 166,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 9),
                  color: color.withValues(alpha: 0.07),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${data.aqi}',
                      style: TextStyle(
                        fontSize: 57,
                        height: 1.1,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    const Text(
                      'US AQI',
                      style: TextStyle(
                        letterSpacing: 2,
                        fontSize: 11,
                        color: Color(0xFF8290A5),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  data.status,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              const Divider(color: Color(0xFFE8EDF4)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _infoItem(
                      Icons.cloud_outlined,
                      'Polutan dominan',
                      data.dominantPollutant.toUpperCase(),
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 48,
                    color: const Color(0xFFE8EDF4),
                  ),
                  Expanded(
                    child: _infoItem(
                      Icons.access_time_rounded,
                      'Waktu pengukuran',
                      data.time,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _pollutantCard(
                'PM2.5',
                data.pm25,
                Icons.grain_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _pollutantCard(
                'PM10',
                data.pm10,
                Icons.blur_on_rounded,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _infoItem(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF8290A5), size: 21),
          const SizedBox(height: 7),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF8290A5),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFF182B49),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pollutantCard(
    String title,
    double? value,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8EDF4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF2563EB), size: 24),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF8290A5),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value == null ? '--' : value.toStringAsFixed(1),
            style: const TextStyle(
              color: Color(0xFF182B49),
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            'µg/m³',
            style: TextStyle(
              color: Color(0xFF8290A5),
              fontSize: 11,
            ),
          ),
          if (value == null)
            const Text(
              'Data tidak tersedia',
              style: TextStyle(
                color: Color(0xFF8290A5),
                fontSize: 10,
              ),
            ),
        ],
      ),
    );
  }
}
