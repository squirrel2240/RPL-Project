import 'package:flutter/material.dart';

import '../services/api_service.dart';

class Sensor {
  final String id;
  final String name;
  double value;
  final String unit;
  String state; // OK, WARNING, DANGER

  Sensor({
    required this.id,
    required this.name,
    required this.value,
    required this.unit,
    required this.state,
  });

  // Konversi JSON BFF Mobile { id, v, u, st, batt } menjadi model Sensor
  factory Sensor.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? '-';
    final rawState = json['st']?.toString() ?? 'OK';
    return Sensor(
      id: id,
      name: json['name']?.toString() ?? 'Sensor $id',
      value: (json['v'] as num?)?.toDouble() ?? 0.0,
      unit: json['u']?.toString() ?? '°C',
      state: rawState == 'WARN' ? 'DANGER' : rawState,
    );
  }
}

class SensorProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  // Simulasi data awal (Initial State) sebelum data server dimuat
  List<Sensor> _sensors = [
    Sensor(
      id: 'S1',
      name: 'Ambient Temp',
      value: 24.5,
      unit: '°C',
      state: 'OK',
    ),
    Sensor(id: 'S2', name: 'Core Heat', value: 30.2, unit: '°C', state: 'OK'),
  ];

  // State kendali lampu
  bool _isLightOn = false;
  int _brightness = 80;
  bool _isLoading = false;
  bool _isAuthenticated = false;
  String? _errorMessage;

  List<Sensor> get sensors => _sensors;
  bool get isLightOn => _isLightOn;
  int get brightness => _brightness;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get errorMessage => _errorMessage;

  // --- Metode Lokal (Modul 5) ---

  // Memperbarui suhu secara reaktif
  void updateTemperature(String id, double newValue) {
    final index = _sensors.indexWhere((s) => s.id == id);
    if (index != -1) {
      _sensors[index].value = newValue;

      // Logika Bisnis: 15–35 OK, >35 s.d. 40 WARNING, >40 atau <15 DANGER
      if (newValue > 40 || newValue < 15) {
        _sensors[index].state = 'DANGER';
      } else if (newValue > 35) {
        _sensors[index].state = 'WARNING';
      } else {
        _sensors[index].state = 'OK';
      }

      notifyListeners(); // Memberitahu UI untuk menggambar ulang
    }
  }

  // Mengubah status saklar lampu (lokal)
  void toggleLight() {
    _isLightOn = !_isLightOn;
    notifyListeners();
  }

  // Mengatur kecerahan lampu (0–100)
  void setBrightness(int value) {
    _brightness = value.clamp(0, 100);
    notifyListeners();
  }

  // --- Metode Autentikasi JWT (Modul 7) ---

  // Cek token tersimpan saat aplikasi dibuka
  Future<void> checkSession() async {
    _isAuthenticated = await _apiService.hasToken();
    notifyListeners();
  }

  // Login dengan kredensial dinamis dari form, token disimpan terenkripsi
  Future<void> login(String username, String password) async {
    await _apiService.login(username, password);
    _isAuthenticated = true;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> logout() async {
    await _apiService.logout();
    _isAuthenticated = false;
    notifyListeners();
  }

  // --- Metode Remote API (Modul 6 & 7) ---

  // Memuat data sensor & status lampu dari server BFF NestJS
  Future<void> fetchAndSyncData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final sensorData = await _apiService.fetchMobileDashboard();
      final lightOn = await _apiService.fetchLightStatus();

      _sensors = sensorData.map(Sensor.fromJson).toList();
      _isLightOn = lightOn;
    } on UnauthorizedException catch (e) {
      _isAuthenticated = false;
      _errorMessage = e.toString();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Mengubah status lampu di server agar sinkron dengan Web
  Future<void> toggleLightRemote() async {
    try {
      final res = await _apiService.toggleLight();
      _isLightOn = res['isOn'] == true;
      _brightness = (res['brightness'] as num?)?.toInt() ?? _brightness;
      notifyListeners();
    } on UnauthorizedException catch (e) {
      _isAuthenticated = false;
      _errorMessage = e.toString();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
