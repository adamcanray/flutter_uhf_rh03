import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:developer';

import '../cubits/reader_cubit/reader_cubit.dart';

class ReaderWrapper extends StatefulWidget {
  final Widget child;
  const ReaderWrapper({super.key, required this.child});

  @override
  State<ReaderWrapper> createState() => _ReaderWrapperState();
}

class _ReaderWrapperState extends State<ReaderWrapper>
    with WidgetsBindingObserver {
  late ReaderCubit _readerCubit;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _readerCubit = BlocProvider.of<ReaderCubit>(context);

    // Display a reminder about native implementation
    Future.delayed(const Duration(seconds: 1), () {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Remember to implement the native setIsMoreTag method on the Android side',
          ),
          backgroundColor: Colors.blue,
          duration: const Duration(seconds: 8),
          action: SnackBarAction(
            label: 'Dismiss',
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
            },
          ),
        ),
      );
    });

    // Automatically connect to reader when app starts
    _readerCubit.ensureConnected();
  }

  @override
  void dispose() {
    log('ReaderWrapper.dispose: Cleaning up reader resources');
    WidgetsBinding.instance.removeObserver(this);
    // Call dispose instead of close to allow reuse
    _readerCubit.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    log('App lifecycle state changed to: $state');
    switch (state) {
      case AppLifecycleState.resumed:
        // App is in the foreground and visible to the user
        _readerCubit.ensureConnected();
        break;
      case AppLifecycleState.inactive:
        // App is in an inactive state and not receiving user input
        // This happens when the app is in multi-window view or during transitions
        break;
      case AppLifecycleState.paused:
        // App is not visible to the user but still running in the background
        // Stop inventory if it's running
        if (_readerCubit.isScanning) {
          _readerCubit.startStopInventory();
        }
        break;
      case AppLifecycleState.detached:
        // Application is detached from the Flutter engine
        // This is the final state before the app is terminated
        // Just call dispose instead of close to avoid closing the Cubit permanently
        _readerCubit.dispose();
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ReaderCubit, ReaderState>(
      listener: (BuildContext context, ReaderState state) {
        if (state is ReaderFailedState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      child: widget.child,
    );
  }
}
