import 'package:flutter/material.dart';

const Map<String, String> jadwalStatusLabel = {
  'terjadwal': 'Terjadwal',
  'berlangsung': 'Berlangsung',
  'selesai': 'Selesai',
  'dibatalkan': 'Dibatalkan',
};

Color jadwalStatusColor(String? status) {
  switch (status) {
    case 'berlangsung':
      return Colors.orange.shade800;
    case 'selesai':
      return Colors.green.shade700;
    case 'dibatalkan':
      return Colors.red.shade700;
    default:
      return Colors.blue.shade700;
  }
}
