import 'package:latlong2/latlong.dart';
import '../models/request_model.dart';

class TspSolverService {
  final Distance _distanceCalculator = const Distance();

  Future<List<RequestModel>> solve(List<RequestModel> requests) async {
    if (requests.length < 2) return requests;

    List<RequestModel> unvisited = List.from(requests);
    List<RequestModel> route = [];

    RequestModel currentLocation = unvisited.removeAt(0);
    route.add(currentLocation);

    while (unvisited.isNotEmpty) {
      RequestModel? nearest;
      double minDistance = double.infinity;

      LatLng currentCoords = LatLng(currentLocation.latitude, currentLocation.longitude);

      for (RequestModel potentialNext in unvisited) {
        LatLng nextCoords = LatLng(potentialNext.latitude, potentialNext.longitude);
        double dist = _distanceCalculator.as(LengthUnit.Kilometer, currentCoords, nextCoords);
        if (dist < minDistance) {
          minDistance = dist;
          nearest = potentialNext;
        }
      }

      if (nearest != null) {
        currentLocation = nearest;
        route.add(currentLocation);
        unvisited.remove(currentLocation);
      } else {
        break;
      }
    }
    return route;
  }
}
