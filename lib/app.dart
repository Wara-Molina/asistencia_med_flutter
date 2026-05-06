import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_colors.dart';

import 'features/auth/providers/auth_provider.dart';
import 'features/auth/screens/login_screen.dart';

import 'shared/widgets/app_scaffold.dart';
import 'shared/widgets/loading_widget.dart';

class MyApp extends ConsumerStatefulWidget {

  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() =>
      _MyAppState();
}

class _MyAppState
    extends ConsumerState<MyApp> {

  bool _checking = true;

  @override
  void initState() {

    super.initState();

    _init();
  }

  Future<void> _init() async {

    await ref
        .read(authProvider.notifier)
        .checkAuth();

    if (mounted) {

      setState(() {

        _checking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    final auth =
        ref.watch(authProvider);

    return MaterialApp(

      title: 'AsistenciaMed',

      debugShowCheckedModeBanner: false,

      theme: ThemeData(

        colorScheme: ColorScheme.fromSeed(

          seedColor:
              AppColors.primary500,
        ),

        scaffoldBackgroundColor:
            AppColors.background,

        fontFamily: 'Roboto',

        useMaterial3: true,
      ),

      home:

          _checking

              ? const Scaffold(

                  body: LoadingCenter(

                    mensaje:
                        'Inicializando...',
                  ),
                )

              : auth.isAuthenticated

                  ? const AppScaffold()

                  : const LoginScreen(),
    );
  }
}