import 'package:flutter/material.dart';

/// Static description of a single sensor in the Smart Thermal Sock.
///
/// IMPORTANT:
/// - [alignment] is an INITIAL placeholder for UI layout only.
/// - The final anatomical positions will be reviewed after the plantar foot
///   illustration is designed in Phase 6.
/// - Do not treat these coordinates as clinically validated positions.
class SensorDefinition {
  final String id;
  final String firebaseKey;
  final String label;
  final String location;
  final Alignment alignment;

  const SensorDefinition({
    required this.id,
    required this.firebaseKey,
    required this.label,
    required this.location,
    required this.alignment,
  });
}

const List<SensorDefinition> sensorDefinitions = [
  SensorDefinition(
    id: 'NTC1',
    firebaseKey: 'ntc1',
    label: 'Heel',
    location: 'Heel',
    alignment: Alignment(0, 0.82),
  ),
  SensorDefinition(
    id: 'NTC2',
    firebaseKey: 'ntc2',
    label: 'Big Toe',
    location: 'Big Toe',
    alignment: Alignment(-0.15, -0.88),
  ),
  SensorDefinition(
    id: 'NTC3',
    firebaseKey: 'ntc3',
    label: 'Forefoot',
    location: 'Forefoot',
    alignment: Alignment(0.05, -0.45),
  ),
  SensorDefinition(
    id: 'NTC4',
    firebaseKey: 'ntc4',
    label: 'Inner Midfoot',
    location: 'Inner Midfoot',
    alignment: Alignment(-0.35, 0.15),
  ),
  SensorDefinition(
    id: 'NTC5',
    firebaseKey: 'ntc5',
    label: 'Outer Midfoot',
    location: 'Outer Midfoot',
    alignment: Alignment(0.35, 0.15),
  ),
  SensorDefinition(
    id: 'NTC6',
    firebaseKey: 'ntc6',
    label: 'Metatarsal',
    location: 'Metatarsal',
    alignment: Alignment(0.05, -0.1),
  ),
];
