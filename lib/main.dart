import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'pages/reader_wrapper.dart';
import 'pages/inventory_page.dart';
import 'pages/settings_page.dart';
import 'cubits/reader_cubit/reader_cubit.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

final GoRouter _router = GoRouter(
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (BuildContext context, GoRouterState state) {
        return const ReaderWrapper(child: InventoryPage());
      },
      routes: [
        GoRoute(
          path: 'settings',
          builder: (BuildContext context, GoRouterState state) {
            return const ReaderWrapper(child: SettingsPage());
          },
        ),
      ],
    ),
  ],
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ReaderCubit()..init(),
      child: MaterialApp.router(
        theme: ThemeData(useMaterial3: false),
        routerConfig: _router,
      ),
    );
  }
}
