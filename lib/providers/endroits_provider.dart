import 'package:flutter/foundation.dart';

import '../modele/endroit.dart';

/// Provider responsable de la gestion des endroits préférés.
///
/// ChangeNotifier permet d'informer automatiquement
/// les widgets lorsque la liste est modifiée.
class EndroitsProvider extends ChangeNotifier {
  /// Liste privée des endroits.
  final List<Endroit> _endroits = [];

  /// Permet aux widgets de consulter la liste.
  List<Endroit> get endroits => List.unmodifiable(_endroits);

  /// Ajoute un nouvel endroit dans la liste.
  void ajouterEndroit(Endroit endroit) {
    _endroits.add(endroit);

    // Informe tous les widgets qui écoutent le Provider
    // qu'une modification vient d'avoir lieu.
    notifyListeners();
  }

  /// Supprime un endroit.
  void supprimerEndroit(Endroit endroit) {
    _endroits.remove(endroit);

    notifyListeners();
  }

  /// Retourne le nombre d'endroits enregistrés.
  int get nombreEndroits => _endroits.length;
}