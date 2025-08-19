import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/reader_cubit/reader_cubit.dart';

class ReaderWrapper extends StatefulWidget {
  final Widget child;
  const ReaderWrapper({super.key, required this.child});

  @override
  State<ReaderWrapper> createState() => _ReaderWrapperState();
}

class _ReaderWrapperState extends State<ReaderWrapper> {
  @override
  Widget build(BuildContext context) {
    return BlocListener<ReaderCubit, ReaderState>(
      listener: (BuildContext context, ReaderState state) {
        if (state is ReaderFailedState) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(state.message),
            backgroundColor: Colors.red,
          ));
        }
      },
      child: widget.child,
    );
  }
}
