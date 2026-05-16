import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../models/goal.dart';
import '../models/ride.dart';
import '../repositories/fitness_repository.dart';
import '../services/location_service.dart';

class FitnessProvider extends ChangeNotifier {
  FitnessProvider(this._repo, this._location);
  final FitnessRepository _repo;
  final LocationService _location;

  int? activeRideId;
  StreamSubscription<Position>? _subscription;
  List<LatLng> route = [];
  List<RideSummary> rides = [];
  List<GoalItem> goals = [];
  bool tracking = false;
  String? error;

  Future<void> startRide() async {
    if (!await _location.ensurePermission()) {
      error = 'Location permission is required';
      notifyListeners();
      return;
    }
    activeRideId = await _repo.startRide();
    tracking = true;
    route.clear();
    notifyListeners();
    _subscription = _location.positionStream().listen((position) async {
      route.add(LatLng(position.latitude, position.longitude));
      notifyListeners();
      await _repo.syncLocation(
        rideId: activeRideId!,
        latitude: position.latitude,
        longitude: position.longitude,
        speed: position.speed,
        altitude: position.altitude,
      );
    });
  }

  Future<void> stopRide() async {
    if (activeRideId == null) return;
    await _subscription?.cancel();
    await _repo.stopRide(activeRideId!);
    tracking = false;
    activeRideId = null;
    await loadHistory();
    notifyListeners();
  }

  Future<void> loadHistory() async {
    rides = await _repo.rideHistory();
    goals = await _repo.goalProgress();
    notifyListeners();
  }

  Future<void> syncSteps(int steps) => _repo.syncSteps(steps, DateTime.now());

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
