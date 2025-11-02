// lib/utils/date_time_utils.dart
import 'dart:async';
import 'package:intl/intl.dart';

class DateTimeUtils {
  // Private static variables untuk menyimpan data realtime
  static String _currentTime = '';
  static String _currentDate = '';
  static String _currentDateTime = '';
  static Timer? _timer;
  static bool _isInitialized = false;

  // Stream controllers untuk broadcasting data
  static final StreamController<String> _timeController = StreamController<String>.broadcast();
  static final StreamController<String> _dateController = StreamController<String>.broadcast();
  static final StreamController<String> _dateTimeController = StreamController<String>.broadcast();

  // Getters untuk mengakses data realtime
  static String get currentTime => _currentTime;
  static String get currentDate => _currentDate;
  static String get currentDateTime => _currentDateTime;

  // Streams untuk listening
  static Stream<String> get timeStream => _timeController.stream;
  static Stream<String> get dateStream => _dateController.stream;
  static Stream<String> get dateTimeStream => _dateTimeController.stream;

  // Initialize realtime data
  static void initialize() {
    if (_isInitialized) return;

    _updateData();
    _startTimer();
    _isInitialized = true;
  }

  // Start timer untuk update data setiap detik
  static void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateData();
    });
  }

  // Update semua data waktu
  static void _updateData() {
    final now = DateTime.now();
    _currentTime = DateFormat('HH:mm:ss').format(now);
    _currentDate = DateFormat('dd MMM yyyy').format(now);
    _currentDateTime = "${DateFormat('dd MMM yyyy').format(now)} · ${DateFormat('HH:mm:ss').format(now)}";

    // Broadcast ke streams
    _timeController.add(_currentTime);
    _dateController.add(_currentDate);
    _dateTimeController.add(_currentDateTime);
  }

  // Stop realtime updates
  static void dispose() {
    _timer?.cancel();
    _timer = null;
    _isInitialized = false;
    _timeController.close();
    _dateController.close();
    _dateTimeController.close();
  }

  // Static methods untuk mendapatkan waktu sekali saja (non-realtime)
  static String getCurrentDateTime() {
    final now = DateTime.now();
    return "${DateFormat('dd MMM yyyy').format(now)} · ${DateFormat('HH:mm:ss').format(now)}";
  }

  static String getCurrentTime() {
    final now = DateTime.now();
    return DateFormat('HH:mm:ss').format(now);
  }

  static String getCurrentDate() {
    final now = DateTime.now();
    return DateFormat('dd MMM yyyy').format(now);
  }

  // Format duration since last update
  static String getTimeSinceUpdate(DateTime lastUpdate) {
    final now = DateTime.now();
    final difference = now.difference(lastUpdate);

    if (difference.inSeconds < 60) {
      return '${difference.inSeconds}s ago';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  // Get chart time labels
  static String getChartTimeLabel(double value) {
    switch (value.toInt()) {
      case 0:
        return '00:00';
      case 4:
        return '04:00';
      case 8:
        return '08:00';
      case 12:
        return '12:00';
      case 16:
        return '16:00';
      case 20:
        return '20:00';
      case 24:
        return '24:00';
      default:
        return '';
    }
  }
}