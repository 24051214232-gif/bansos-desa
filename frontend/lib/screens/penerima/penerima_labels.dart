import 'package:flutter/material.dart';

const Map<String, String> penerimaStatusLabel = {
  'aktif': 'Aktif',
  'selesai': 'Selesai',
  'dicabut': 'Dicabut',
};

Color penerimaStatusColor(String? status) {
  switch (status) {
    case 'aktif':
      return Colors.green.shade700;
    case 'selesai':
      return Colors.blue.shade700;
    default:
      return Colors.red.shade700;
  }
}
