import '../services/family_service.dart';

class DeleteFamily {
  final FamilyService service;

  DeleteFamily(this.service);

  Future<void> execute(String familyId) {
    return service.deleteFamily(familyId);
  }
}
