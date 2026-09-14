import '../../domain/entities/family.dart';
import '../services/family_service.dart';

class GetFamilies {
  final FamilyService service;

  GetFamilies(this.service);

  Future<List<Family>> execute({bool includeDeleted = false}) {
    return service.getFamilies(includeDeleted: includeDeleted);
  }
}
