import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationService {
  Future<bool> ensurePermission() async {
    final location = await Permission.locationWhenInUse.request();
    return location.isGranted;
  }

  Stream<Position> positionStream() {
    const settings = LocationSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: 8,
    );
    return Geolocator.getPositionStream(locationSettings: settings);
  }

  Future<Position> current() => Geolocator.getCurrentPosition();
}
