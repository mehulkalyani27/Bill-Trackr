import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class LiveDateTimeRow extends StatefulWidget {
  const LiveDateTimeRow({super.key});

  @override
  State<LiveDateTimeRow> createState() => _LiveDateTimeRowState();
}

class _LiveDateTimeRowState extends State<LiveDateTimeRow> {
  late Stream<DateTime> _timeStream;

  @override
  void initState() {
    super.initState();
    _timeStream = Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    // Detect device's 24h format setting
    final bool is24HourFormat = MediaQuery.of(context).alwaysUse24HourFormat;

    return StreamBuilder<DateTime>(
      stream: _timeStream,
      builder: (context, snapshot) {
        final now = snapshot.data ?? DateTime.now();

        // Format Date
        final dateString = DateFormat('EEEE dd\'${_getDaySuffix(now.day)}\' MMMM yyyy')
            .format(now);

        // Format Time according to device settings
        final timeFormat = is24HourFormat ? DateFormat('HH:mm:ss') : DateFormat('hh:mm:ss a');
        final timeString = timeFormat.format(now);

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(dateString,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(timeString,
                style: const TextStyle(fontSize: 18, color: Colors.grey)),
          ],
        );
      },
    );
  }

  /// Helper to get ordinal suffix for day
  String _getDaySuffix(int day) {
    if (day >= 11 && day <= 13) return 'th';
    switch (day % 10) {
      case 1:
        return 'st';
      case 2:
        return 'nd';
      case 3:
        return 'rd';
      default:
        return 'th';
    }
  }
}
