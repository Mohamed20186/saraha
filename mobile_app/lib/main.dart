import 'package:flutter/material.dart';

import 'app.dart';
import 'core/di/injection.dart';
import 'features/auth/presentation/cubit/session_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  // Decide logged in / out from the stored tokens; the router reacts to it.
  sl<SessionCubit>().start();
  runApp(const SarahaApp());
}
