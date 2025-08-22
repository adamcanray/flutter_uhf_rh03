import 'package:flutter/material.dart';

class ReaderInfo {
  final String model;
  final String serialNumber;
  final String firmwareVersion;
  final String protocol;
  final String frequencyRange;
  final String maxPower;
  final String currentPower;
  final String temperature;
  final String interface;
  final String apiVersion;
  final String appVersion;
  final bool connected;

  ReaderInfo({
    required this.model,
    required this.serialNumber,
    required this.firmwareVersion,
    required this.protocol,
    required this.frequencyRange,
    required this.maxPower,
    required this.currentPower,
    required this.temperature,
    required this.interface,
    required this.apiVersion,
    required this.appVersion,
    required this.connected,
  });
}

class InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const InfoRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
