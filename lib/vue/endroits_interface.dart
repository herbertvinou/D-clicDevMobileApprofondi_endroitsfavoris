import 'package:flutter/material.dart';

import '../widgets/endroits_list.dart';
import 'ajout_endroit.dart';

/// Écran principal de l'application.
///
/// Il correspond à :
///
/// A : aucun endroit enregistré
/// F : liste des endroits enregistrés
class EndroitsInterface extends StatelessWidget {
  const EndroitsInterface({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mes endroits préférés',
        ),

        /// Bouton + visible en haut à droite.
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Ajouter un endroit',

            onPressed: () {
              /// Navigation vers l'écran B.
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AjoutEndroit(),
                ),
              );
            },
          ),
        ],
      ),

      /// Notre widget s'occupe de la liste.
      body: const EndroitsList(),
    );
  }
}