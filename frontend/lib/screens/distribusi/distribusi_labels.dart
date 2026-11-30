import 'package:flutter/material.dart';

const Map<String, String> distribusiStatusLabel = {
  'diterima': 'Diterima',
  'diwakilkan': 'Diwakilkan',
};

Color distribusiStatusColor(String? status) {
  return status == 'diwakilkan' ? Colors.orange.shade800 : Colors.green.shade700;
}
