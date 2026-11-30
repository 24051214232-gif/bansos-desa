import 'package:flutter/material.dart';

const Map<String, String> jenisBantuanLabel = {
  'tunai': 'Bantuan Tunai',
  'sembako': 'Sembako',
  'pendidikan': 'Pendidikan',
  'kesehatan': 'Kesehatan',
  'lainnya': 'Lainnya',
};

const Map<String, String> programStatusLabel = {
  'draft': 'Draft',
  'dibuka': 'Dibuka',
  'ditutup': 'Ditutup',
};

Color programStatusColor(String? status) {
  switch (status) {
    case 'dibuka':
      return Colors.green.shade700;
    case 'ditutup':
      return Colors.red.shade700;
    default:
      return Colors.blueGrey;
  }
}

IconData jenisBantuanIcon(String? jenis) {
  switch (jenis) {
    case 'tunai':
      return Icons.payments;
    case 'sembako':
      return Icons.shopping_basket;
    case 'pendidikan':
      return Icons.school;
    case 'kesehatan':
      return Icons.medical_services;
    default:
      return Icons.volunteer_activism;
  }
}
