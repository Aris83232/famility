import '../services/person_service.dart';

class RestorePerson {
  final PersonService service;

  RestorePerson(this.service);

  Future<void> execute(String personId) {
    return service.restorePerson(personId);
  }
}
