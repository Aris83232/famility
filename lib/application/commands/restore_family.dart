import '../services/family_service.dart';

class RestoreFamily {
  final FamilyService service;

  RestoreFamily(this.service);

  Future<void> execute(String familyId) {
    return service.restoreFamily(familyId);
  }
}
