import 'package:flutter/material.dart';

import '../../presentation/screens/activity_history_screen.dart';
import '../../presentation/screens/create_family_screen.dart';
import '../../presentation/screens/create_person_screen.dart';
import '../../presentation/screens/edit_person_screen.dart';
import '../../presentation/screens/family_home_screen.dart';
import '../../presentation/screens/family_tree_screen.dart';
import '../../presentation/screens/home_screen.dart';
import '../../presentation/screens/person_profile_screen.dart';

class PersonHistoryArguments {
  final String personId;
  final String personName;

  const PersonHistoryArguments({
    required this.personId,
    required this.personName,
  });
}

abstract final class AppRouter {
  static const home = '/';
  static const createFamily = '/create-family';
  static const family = '/family';
  static const familyTree = '/family/tree';
  static const createPerson = '/create-person';
  static const personProfile = '/person';
  static const editPerson = '/person/edit';
  static const activityHistory = '/family/history';
  static const personActivityHistory = '/person/history';

  static final routes = <String, WidgetBuilder>{
    home: (_) => const HomeScreen(),
    createFamily: (_) => const CreateFamilyScreen(),
  };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case family:
        final familyId = settings.arguments;

        if (familyId is! String || familyId.isEmpty) {
          return _errorRoute('Invalid family ID.');
        }

        return MaterialPageRoute(
          builder: (_) => FamilyHomeScreen(familyId: familyId),
          settings: settings,
        );

      case familyTree:
        final familyId = settings.arguments;

        if (familyId is! String || familyId.trim().isEmpty) {
          return _errorRoute('Invalid family ID.');
        }

        return MaterialPageRoute(
          builder: (_) => FamilyTreeScreen(familyId: familyId),
          settings: settings,
        );

      case createPerson:
        final familyId = settings.arguments;

        if (familyId is! String || familyId.isEmpty) {
          return _errorRoute('Invalid family ID.');
        }

        return MaterialPageRoute(
          builder: (_) => CreatePersonScreen(familyId: familyId),
          settings: settings,
        );

      case personProfile:
        final personId = settings.arguments;

        if (personId is! String || personId.isEmpty) {
          return _errorRoute('Invalid person ID.');
        }

        return MaterialPageRoute(
          builder: (_) => PersonProfileScreen(personId: personId),
          settings: settings,
        );

      case editPerson:
        final personId = settings.arguments;

        if (personId is! String || personId.isEmpty) {
          return _errorRoute('Invalid person ID.');
        }

        return MaterialPageRoute(
          builder: (_) => EditPersonScreen(personId: personId),
          settings: settings,
        );

      case activityHistory:
        final familyId = settings.arguments;

        if (familyId is! String || familyId.isEmpty) {
          return _errorRoute('Invalid family ID.');
        }

        return MaterialPageRoute(
          builder: (_) => ActivityHistoryScreen(familyId: familyId),
          settings: settings,
        );

      case personActivityHistory:
        final arguments = settings.arguments;

        if (arguments is! PersonHistoryArguments ||
            arguments.personId.isEmpty) {
          return _errorRoute('Invalid person history arguments.');
        }

        return MaterialPageRoute(
          builder: (_) => ActivityHistoryScreen(
            personId: arguments.personId,
            personName: arguments.personName,
          ),
          settings: settings,
        );

      default:
        return null;
    }
  }

  static MaterialPageRoute<dynamic> _errorRoute(String message) {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(child: Text(message)),
      ),
    );
  }
}
