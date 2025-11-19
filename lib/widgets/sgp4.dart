import 'dart:math';

class TLE {
  final String line1;
  final String line2;

  late double inclination;
  late double raan;
  late double eccentricity;
  late double argPerigee;
  late double meanAnomaly;
  late double meanMotion;
  late double epoch;

  TLE(this.line1, this.line2) {
    epoch = double.parse(line1.substring(18, 32));
    inclination = double.parse(line2.substring(8, 16)) * pi / 180;
    raan = double.parse(line2.substring(17, 25)) * pi / 180;
    eccentricity = double.parse("0.${line2.substring(26, 33)}");
    argPerigee = double.parse(line2.substring(34, 42)) * pi / 180;
    meanAnomaly = double.parse(line2.substring(43, 51)) * pi / 180;
    meanMotion =
        double.parse(line2.substring(52, 63)) * 2 * pi / 1440; // rad/min
  }
}

class LatLon {
  final double lat;
  final double lon;

  LatLon(this.lat, this.lon);
}

class SGP4 {
  final TLE tle;

  SGP4(this.tle);

  static const mu = 398600.4418; // Earth gravitational constant
  static const earthRadius = 6378.137;

  LatLon propagate(DateTime target) {
    // Convert epoch to DateTime
    final year = 2000 + int.parse(tle.line1.substring(18, 20));
    final dayOfYear = double.parse(tle.line1.substring(20, 32));

    final epoch = DateTime(
      year,
    ).add(Duration(seconds: ((dayOfYear - 1) * 86400).round()));

    final dtMinutes = target.difference(epoch).inSeconds / 60.0;

    // Mean anomaly propagation
    final M = tle.meanAnomaly + tle.meanMotion * dtMinutes;

    // Solve Kepler
    double E = M;
    for (int i = 0; i < 10; i++) {
      E = M + tle.eccentricity * sin(E);
    }

    // Position in orbital plane
    final r = (tle.eccentricity * cos(E) - 1) * -1;
    final v =
        2 *
        atan2(
          sqrt(1 + tle.eccentricity) * sin(E / 2),
          sqrt(1 - tle.eccentricity) * cos(E / 2),
        );

    final xOrb = r * cos(v);
    final yOrb = r * sin(v);

    // Rotate to ECI
    final cosO = cos(tle.raan);
    final sinO = sin(tle.raan);
    final cosI = cos(tle.inclination);
    final sinI = sin(tle.inclination);
    final cosW = cos(tle.argPerigee);
    final sinW = sin(tle.argPerigee);

    final x =
        xOrb * (cosO * cosW - sinO * sinW * cosI) -
        yOrb * (cosO * sinW + sinO * cosW * cosI);

    final y =
        xOrb * (sinO * cosW + cosO * sinW * cosI) +
        yOrb * (cosI * cosW * sinO - cosO * sinW);

    final z = xOrb * (sinW * sinI) + yOrb * (cosW * sinI);

    // Convert ECI → lat/lon (simple rotation, good for visualization)
    final gmst = _gmst(target);
    final lon = atan2(y, x) - gmst;
    final hyp = sqrt(x * x + y * y);
    final lat = atan2(z, hyp);

    return LatLon(lat * 180 / pi, lon * 180 / pi);
  }

  double _gmst(DateTime t) {
    final jd = _julian(t);
    final d = jd - 2451545.0;
    return (280.46061837 + 360.98564736629 * d) * pi / 180;
  }

  double _julian(DateTime t) {
    return t.millisecondsSinceEpoch / 86400000 + 2440587.5;
  }
}
