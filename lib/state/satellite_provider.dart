import 'package:flutter/foundation.dart';
import '../models/satellite.dart';

class SatelliteProvider extends ChangeNotifier {
  List<SatelliteModel> satellites = [
    SatelliteModel(
      id: "1",
      name: "CONNECTA T1.1",
      noradId: "52739",
      tleLine1:
          "1 52739U 22057H   25317.19587935  .00224056  00000-0  13837-2 0  9990",
      tleLine2:
          "2 52739  97.6211 108.5972 0001030 151.0262 209.1060 15.76485825193560",
      description: "A communication satellite for IoT connectivity.",
    ),
  ];

  void addSatellite(SatelliteModel sat) {
    satellites.add(sat);
    notifyListeners();
  }

  void updateSatellite(String id, SatelliteModel updated) {
    final index = satellites.indexWhere((s) => s.id == id);
    if (index != -1) {
      satellites[index] = updated;
      notifyListeners();
    }
  }

  void deleteSatellite(String id) {
    satellites.removeWhere((s) => s.id == id);
    notifyListeners();
  }
}
