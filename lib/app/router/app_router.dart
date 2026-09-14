import 'package:flutter/material.dart';

import '../../presentation/screens/create_family_screen.dart';
import '../../presentation/screens/home_screen.dart';

abstract final class AppRouter {
  static const home = '/';
  static const createFamily = '/create-family';

  static final routes = <String, WidgetBuilder>{
    home: (_) => const HomeScreen(),
    createFamily: (_) => const CreateFamilyScreen(),
  };
}
