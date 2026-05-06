import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';

import '../../features/asistencia/screens/marcar_screen.dart';
import '../../features/historial/screens/historial_screen.dart';
import '../../features/perfil/screens/perfil_screen.dart';

final navIndexProvider =
    StateProvider<int>((ref) => 0);

class AppScaffold extends ConsumerWidget {

  const AppScaffold({super.key});

  @override
  Widget build(
    BuildContext context,
    WidgetRef ref,
  ) {

    final idx =
        ref.watch(navIndexProvider);

    final screens = [

      const MarcarScreen(),

      const HistorialScreen(),

      const PerfilScreen(),
    ];

    return Scaffold(

      resizeToAvoidBottomInset: false,

      body: IndexedStack(

        index: idx,

        children: screens,
      ),

      bottomNavigationBar: BottomNavigationBar(

        currentIndex: idx,

        onTap: (i) {

          ref
              .read(navIndexProvider.notifier)
              .state = i;
        },

        selectedItemColor:
            AppColors.primary500,

        unselectedItemColor:
            AppColors.textMuted,

        items: const [

          BottomNavigationBarItem(

            icon:
                Icon(Icons.fingerprint),

            label: 'Marcar',
          ),

          BottomNavigationBarItem(

            icon:
                Icon(Icons.history),

            label: 'Historial',
          ),

          BottomNavigationBarItem(

            icon:
                Icon(Icons.person),

            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}