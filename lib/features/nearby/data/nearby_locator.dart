import 'dart:async';

import 'package:geolocator/geolocator.dart';

import 'capiz_area_centers.dart';

enum NearbyFailure {
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  unavailable,
  outsideCapiz,
}

sealed class NearbyOutcome {
  const NearbyOutcome();
}

class NearbyAreaFound extends NearbyOutcome {
  const NearbyAreaFound(this.nearest);

  final NearestArea nearest;
}

class NearbyAreaFailure extends NearbyOutcome {
  const NearbyAreaFailure(this.failure);

  final NearbyFailure failure;
}

abstract class NearbyLocator {
  Future<NearbyOutcome> detect();
}

class DeviceNearbyLocator implements NearbyLocator {
  const DeviceNearbyLocator();

  /// A user farther than this from every Capiz town center is treated as
  /// outside the province instead of being assigned a misleading area.
  static const outsideThresholdKm = 75.0;

  @override
  Future<NearbyOutcome> detect() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const NearbyAreaFailure(NearbyFailure.serviceDisabled);
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      return const NearbyAreaFailure(NearbyFailure.permissionDeniedForever);
    }
    if (permission == LocationPermission.denied) {
      return const NearbyAreaFailure(NearbyFailure.permissionDenied);
    }

    Position? position;
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 15),
        ),
      );
    } on TimeoutException {
      position = await Geolocator.getLastKnownPosition();
    } on LocationServiceDisabledException {
      return const NearbyAreaFailure(NearbyFailure.serviceDisabled);
    } on PermissionDeniedException {
      return const NearbyAreaFailure(NearbyFailure.permissionDenied);
    } on Object {
      return const NearbyAreaFailure(NearbyFailure.unavailable);
    }

    if (position == null) {
      return const NearbyAreaFailure(NearbyFailure.unavailable);
    }

    final nearest = nearestAreaCenter(position.latitude, position.longitude);
    if (nearest == null || nearest.distanceKm > outsideThresholdKm) {
      return const NearbyAreaFailure(NearbyFailure.outsideCapiz);
    }
    return NearbyAreaFound(nearest);
  }
}
