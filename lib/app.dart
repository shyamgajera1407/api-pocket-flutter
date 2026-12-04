import 'package:api_pocket/core/di/service_locator.dart';
import 'package:api_pocket/core/router/app_router.dart';
import 'package:api_pocket/core/theme/app_theme.dart';
import 'package:api_pocket/core/theme/theme_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Root widget configuring routing and reactive light/dark Material 3 theming.
class ApiPocketApp extends StatelessWidget {
  const ApiPocketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ThemeCubit>(
      create: (_) => sl<ThemeCubit>()..loadTheme(),
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp.router(
            title: 'API Pocket',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeState.themeMode,
            routerConfig: AppRouter.router,
          );
        },
      ),
    );
  }
}
