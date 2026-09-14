import '../../domain/entities/family.dart';
import '../services/family_service.dart';

class GetFamily {
  final FamilyService service;

  GetFamily(this.service);

  Future<Family?> execute(String familyId, {bool includeDeleted = false}) {
    return service.getFamily(familyId, includeDeleted: includeDeleted);
  }
}
