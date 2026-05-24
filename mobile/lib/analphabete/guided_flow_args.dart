import '../citoyen/citoyen_models.dart';

class GuidedFlowArgs {
  const GuidedFlowArgs({required this.demarche, this.demandeId, this.centreId});

  final Demarche demarche;
  final int? demandeId;
  final int? centreId;

  GuidedFlowArgs copyWith({int? demandeId, int? centreId}) {
    return GuidedFlowArgs(
      demarche: demarche,
      demandeId: demandeId ?? this.demandeId,
      centreId: centreId ?? this.centreId,
    );
  }
}
