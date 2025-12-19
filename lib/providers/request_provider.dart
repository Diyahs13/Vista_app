import 'package:flutter/material.dart';
import '../models/request_model.dart';

class RequestProvider with ChangeNotifier {
  List<RequestModel> _requests = [];
  List<RequestModel> get requests => _requests;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> loadRequests() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1)); // Simulate network call

    // Sample Data with Latitude and Longitude for locations in Mangaluru
    _requests = [
      RequestModel(
        id: 'R01',
        title: 'A.J. Hospital, Bejai',
        address: 'Kuntikana, Bejai, Mangaluru',
        status: RequestStatus.inProgress,
        updatedAt: DateTime.now(),
        latitude: 12.9039, // Latitude for A.J. Hospital
        longitude: 74.8519, // Longitude for A.J. Hospital
      ),
      RequestModel(
        id: 'R02',
        title: 'Car Street',
        address: 'Car Street, Hampankatta, Mangaluru',
        status: RequestStatus.inProgress,
        updatedAt: DateTime.now(),
        latitude: 12.8711, // Latitude for Car Street area
        longitude: 74.8422, // Longitude for Car Street area
      ),
      RequestModel(
        id: 'R03',
        title: 'Vamanjoor',
        address: 'Vamanjoor Junction, Mangaluru',
        status: RequestStatus.inProgress,
        updatedAt: DateTime.now(),
        latitude: 12.9234, // Latitude for Vamanjoor
        longitude: 74.9143, // Longitude for Vamanjoor
      ),
      RequestModel(
        id: 'R04',
        title: 'City Centre Mall',
        address: 'Hampankatta, Mangaluru',
        status: RequestStatus.completed, // This one is already completed
        updatedAt: DateTime.now().subtract(const Duration(days: 1)),
        latitude: 12.8698, // Latitude for City Centre Mall
        longitude: 74.8436, // Longitude for City Centre Mall
      ),
      RequestModel(
        id: 'R05',
        title: 'Kadri Park',
        address: 'Kadri Hills, Mangaluru',
        status: RequestStatus.inProgress,
        updatedAt: DateTime.now(),
        latitude: 12.8887, // Latitude for Kadri Park
        longitude: 74.8550, // Longitude for Kadri Park
      ),
    ];

    _isLoading = false;
    notifyListeners();
  }
}
