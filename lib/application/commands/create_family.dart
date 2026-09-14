import '../../domain/entities/family.dart';
import '../services/family_service.dart';

class CreateFamily {
  final FamilyService service;

  CreateFamily(this.service);

  Future<void> execute(Family family) {
    return service.saveFamily(family);
  }
}
