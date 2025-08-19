import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/reader_cubit/reader_cubit.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late ReaderCubit _readerCubit;

  double _currentPower = 5.0;

  @override
  void initState() {
    super.initState();

    _readerCubit = context.read<ReaderCubit>();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _readerCubit.getPower(),
    );
  }

  void changePower(double value) {
    setState(() {
      _currentPower = value;
    });
  }

  Future<void> _setPower() async {
    await _readerCubit.setPower(_currentPower.toInt());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ReaderCubit, ReaderState>(
      listener: (BuildContext context, ReaderState state) {
        if (state is ReaderReadSettingState) {
          setState(() {
            _currentPower = state.power.toDouble();
          });
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Power: ${state.power}.")));
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text("Reader settings")),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Power (value: ${_currentPower.toInt()})'),
                Slider(
                  min: 0,
                  max: 33,
                  divisions: 33,
                  label: _currentPower.round().toString(),
                  value: _currentPower,
                  onChanged: changePower,
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: _setPower,
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.orange,
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.max,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.file_upload_outlined, size: 18),
                      SizedBox(width: 3),
                      Text('Set power'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
