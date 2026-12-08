import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Ubah nilai apa pun menjadi teks tampilan; kosong menjadi [fallback].
String str(dynamic value, [String fallback = '-']) {
  if (value == null) return fallback;
  final s = value.toString();
  return s.isEmpty ? fallback : s;
}

String formatRupiah(dynamic value) {
  final n = value is num ? value : num.tryParse(value?.toString() ?? '') ?? 0;
  return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)
      .format(n);
}

String formatTanggal(dynamic iso) {
  if (iso == null) return '-';
  final d = DateTime.tryParse(iso.toString());
  if (d == null) return '-';
  return DateFormat('d MMM yyyy', 'id_ID').format(d.toLocal());
}

const Map<String, String> statusEkonomiLabel = {
  'sangat_miskin': 'Sangat Miskin',
  'miskin': 'Miskin',
  'rentan': 'Rentan Miskin',
  'mampu': 'Mampu',
};

Color statusEkonomiColor(String? status) {
  switch (status) {
    case 'sangat_miskin':
      return Colors.red.shade700;
    case 'miskin':
      return Colors.orange.shade800;
    case 'rentan':
      return Colors.amber.shade800;
    default:
      return Colors.green.shade700;
  }
}

/// Label kecil berwarna untuk status.
class StatusChip extends StatelessWidget {
  final String label;
  final Color color;

  const StatusChip({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.8)),
      ),
      child: Text(
        label,
        style: TextStyle(
          // Dicerahkan agar terbaca jelas di latar gelap.
          color: Color.lerp(color, Colors.white, 0.55),
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

class EmptyView extends StatelessWidget {
  final String message;
  final IconData icon;

  const EmptyView({
    super.key,
    this.message = 'Belum ada data',
    this.icon = Icons.inbox_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: Colors.grey),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const ErrorView({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 56, color: Colors.redAccent),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba lagi'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Future<bool> showConfirm(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Ya',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

/// Ambil jam dan menit (`HH:mm`) dari nilai TIME Laravel (`HH:mm:ss`).
String formatJam(dynamic value) {
  final s = value?.toString() ?? '';
  return s.length >= 5 ? s.substring(0, 5) : '-';
}

/// Kolom pilih jam. Nilai berformat `HH:mm`.
class TimeField extends StatelessWidget {
  final String label;
  final String? value;
  final ValueChanged<String> onPicked;

  const TimeField({
    super.key,
    required this.label,
    required this.value,
    required this.onPicked,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final parts = (value ?? '').split(':');
        final initial = parts.length >= 2
            ? TimeOfDay(
                hour: int.tryParse(parts[0]) ?? 8,
                minute: int.tryParse(parts[1]) ?? 0,
              )
            : const TimeOfDay(hour: 8, minute: 0);
        final picked =
            await showTimePicker(context: context, initialTime: initial);
        if (picked != null) {
          final hh = picked.hour.toString().padLeft(2, '0');
          final mm = picked.minute.toString().padLeft(2, '0');
          onPicked('$hh:$mm');
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.access_time),
        ),
        child: Text(value == null || value!.isEmpty ? '-' : '$value WIB'),
      ),
    );
  }
}

/// Kolom pilih tanggal. Nilai berformat `yyyy-MM-dd`.
class DateField extends StatelessWidget {
  final String label;
  final String? value;
  final ValueChanged<String> onPicked;
  final DateTime? firstDate;
  final DateTime? lastDate;

  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onPicked,
    this.firstDate,
    this.lastDate,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final first = firstDate ?? DateTime(2020);
        final last = lastDate ?? DateTime(2100);
        var initial = DateTime.tryParse(value ?? '') ?? DateTime.now();
        if (initial.isBefore(first)) initial = first;
        if (initial.isAfter(last)) initial = last;
        final picked = await showDatePicker(
          context: context,
          initialDate: initial,
          firstDate: first,
          lastDate: last,
        );
        if (picked != null) onPicked(DateFormat('yyyy-MM-dd').format(picked));
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.calendar_today),
        ),
        child: Text(formatTanggal(value)),
      ),
    );
  }
}
