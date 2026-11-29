
import 'dart:convert';
import 'package:flutter/services.dart';

class AlgeriaLocations {
  // Singleton pattern.
  AlgeriaLocations._internal();

  static final AlgeriaLocations _instance =
      AlgeriaLocations._internal();

  static AlgeriaLocations getInstance() {
    return _instance;
  }

  final Map<String, List<String>> _locations = {};

  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;

  // Load locations from the local JSON file.
  Future<void> load() async {
    if (_isLoaded) return;

    final jsonString = await rootBundle.loadString(
      'assets/data/algeria_locations.json',
    );

    final List<dynamic> data =
        jsonDecode(jsonString) as List<dynamic>;

    final locations = <String, List<String>>{};

    for (final item in data) {
      final wilaya = item as Map<String, dynamic>;

      final name = (wilaya['name'] as String).trim();

      final communes =
          (wilaya['communes'] as List<dynamic>)
              .map(
                (commune) =>
                    (commune['name'] as String).trim(),
              )
              .where((name) => name.isNotEmpty)
              .toSet()
              .toList()
            ..sort();

      locations[name] = communes;
    }

    if (locations.isEmpty) {
      throw const FormatException(
        'The location dataset is empty.',
      );
    }

    _locations
      ..clear()
      ..addAll(locations);

    _isLoaded = true;
  }

  // Retrieve all wilayas in alphabetical order.
  List<String> getWilayas() {
    return _locations.keys.toList()..sort();
  }

  // Retrieve communes belonging to a wilaya.
  List<String> getCommunes(String? wilaya) {
    return List<String>.unmodifiable(
      _locations[wilaya] ?? [],
    );
  }

  // Check whether a wilaya exists.
  bool isValidWilaya(String wilaya) {
    return _locations.containsKey(wilaya);
  }

  // Check whether a commune belongs to a wilaya.
  bool isValidCommune({
    required String wilaya,
    required String commune,
  }) {
    return _locations[wilaya]?.contains(commune) ??
        false;
  }

  int get wilayaCount => _locations.length;

  int get communeCount => _locations.values.fold(
    0,
    (total, communes) => total + communes.length,
  );
}
