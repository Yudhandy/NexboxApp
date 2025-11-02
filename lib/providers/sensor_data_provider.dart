import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class SensorDataProvider with ChangeNotifier {
  final DatabaseReference _dbRef =
  FirebaseDatabase.instance.ref(); // root database

  double _ultrasonicValue = 0.0;
  double get ultrasonicValue => _ultrasonicValue;

  SensorDataProvider() {
    _listenUltrasonic();
  }

  void _listenUltrasonic() {
    _dbRef.child('sensor/ultrasonik').onValue.listen((event) {
      final data = event.snapshot.value;
      if (data != null) {
        _ultrasonicValue = double.tryParse(data.toString()) ?? 0.0;
        notifyListeners();
      }
    });
  }
}
