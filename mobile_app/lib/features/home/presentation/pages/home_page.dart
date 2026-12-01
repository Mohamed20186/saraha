import 'package:flutter/material.dart';
import '../../../../core/widgets/ambient_background.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../messages/presentation/cubit/inbox_cubit.dart';
import '../../../messages/presentation/pages/inbox_page.dart';
import '../../../profile/presentation/cubit/profile_cubit.dart';
import '../../../profile/presentation/pages/settings_page.dart';

/// Shell after login: two tabs (inbox, settings).
/// The cubits are created here, ABOVE the tabs, so both tabs share the same
/// ProfileCubit and each tab keeps its state when you switch.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<ProfileCubit>()..load()),
        BlocProvider(create: (_) => sl<InboxCubit>()..load()),
      ],
      child: Scaffold(
        body: AmbientBackground(
          child: SafeArea(
            // Cross-fade + slide when switching tabs. The cubits live above
            // (MultiBlocProvider), so no state is lost.
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOutCubic,
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, 0.03),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              ),
              child: KeyedSubtree(
                key: ValueKey(_index),
                child: _index == 0 ? const InboxPage() : const SettingsPage(),
              ),
            ),
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.inbox_outlined),
              selectedIcon: const Icon(Icons.inbox),
              label: context.tr('inbox'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings),
              label: context.tr('settings'),
            ),
          ],
        ),
      ),
    );
  }
}
