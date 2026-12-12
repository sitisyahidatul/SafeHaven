import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../database/database_helper.dart';
import '../models/shelter.dart';

enum LocationStatus { idle, loading, ready, failed }

/// Device feature: LOCATION.
/// Wraps the geolocator plugin: checks that GPS is on, asks permission,
/// reads the position and exposes it to the UI. If anything fails, the app
/// falls back to a default point (central Kuala Lumpur) so it still works.
///
/// It also sits between the screens and the database: screens call the shelter
/// methods below, which call DatabaseHelper (the only place that has SQL) and
/// then tell every open screen to reload by bumping [dataVersion].
class ShelterStore extends ChangeNotifier {
  ShelterStore._();
  static final ShelterStore instance = ShelterStore._();

  static const double _fallbackLat = 3.1390;
  static const double _fallbackLon = 101.6869;

  final DatabaseHelper _db = DatabaseHelper.instance;

  /// Increases after every create / update / delete. Screens listen to this
  /// and reload their FutureBuilder.
  final ValueNotifier<int> dataVersion = ValueNotifier<int>(0);

  LocationStatus status = LocationStatus.idle;
  String message = 'Location not requested yet.';
  double userLat = _fallbackLat;
  double userLon = _fallbackLon;
  bool get usingGps => status == LocationStatus.ready;

  // ---------- location ----------
  Future<void> refreshLocation() async {
    status = LocationStatus.loading;
    message = 'Finding your location...';
    notifyListeners();

    try {
      final serviceOn = await Geolocator.isLocationServiceEnabled();
      if (!serviceOn) {
        return _fail('Location is switched off. Turn on GPS to see distances.');
      }

      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied) {
        return _fail('Location permission denied. Showing central KL instead.');
      }
      if (perm == LocationPermission.deniedForever) {
        return _fail(
            'Permission blocked. Enable it in phone Settings > Apps > Permissions.');
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      userLat = pos.latitude;
      userLon = pos.longitude;
      status = LocationStatus.ready;
      message = 'Using your live location.';
      notifyListeners();
    } catch (e) {
      _fail('Could not get a GPS fix. Showing central KL instead.');
    }
  }

  void _fail(String msg) {
    status = LocationStatus.failed;
    message = msg;
    userLat = _fallbackLat;
    userLon = _fallbackLon;
    notifyListeners();
  }

  double distanceKm(Shelter s) =>
      Geolocator.distanceBetween(userLat, userLon, s.lat, s.lon) / 1000;

  // ---------- data (all storage goes through DatabaseHelper) ----------
  Future<List<Shelter>> loadShelters() => _db.readShelters();

  /// Nearest first, using the current (GPS or fallback) position.
  List<Shelter> sortNearest(List<Shelter> shelters) {
    final list = List<Shelter>.from(shelters);
    list.sort((a, b) => distanceKm(a).compareTo(distanceKm(b)));
    return list;
  }

  Future<void> addShelter(Shelter s) async {
    await _db.createShelter(s);
    dataVersion.value++;
  }

  Future<void> updateShelter(Shelter s) async {
    await _db.updateShelter(s);
    dataVersion.value++;
  }

  Future<void> deleteShelter(int id) async {
    await _db.deleteShelter(id);
    dataVersion.value++;
  }

  Future<int> countSheltersByUser(int userId) =>
      _db.countSheltersByUser(userId);
}
