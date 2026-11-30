import 'package:flutter/material.dart';

const Map<String, String> pengajuanStatusLabel = {
  'diajukan': 'Menunggu Verifikasi',
  'disetujui': 'Disetujui',
  'ditolak': 'Ditolak',
};

Color pengajuanStatusColor(String? status) {
  switch (status) {
    case 'disetujui':
      return Colors.green.shade700;
    case 'ditolak':
      return Colors.red.shade700;
    default:
      return Colors.orange.shade800;
  }
}
