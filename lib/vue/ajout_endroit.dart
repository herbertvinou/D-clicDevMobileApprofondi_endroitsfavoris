import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../modele/endroit.dart';
import '../providers/endroits_provider.dart';
import '../widgets/image_prise.dart';
import '../widgets/localisation_prise.dart';

class AjoutEndroit extends StatefulWidget {
  const AjoutEndroit({super.key});

  @override
  State<AjoutEndroit> createState() =>
      _AjoutEndroitState();
}

class _AjoutEndroitState extends State<AjoutEndroit> {
  /// Contrôleur du champ nom.
  final TextEditingController _nomController =
  TextEditingController();

  /// Chemin de la photo.
  String? _imagePath;

  /// Latitude.
  double? _latitude;

  /// Longitude.
  double? _longitude;

  /// Adresse.
  String? _adresse;

  @override
  void dispose() {
    _nomController.dispose();
    super.dispose();
  }

  /// Récupère la photo prise.
  void _photoPrise(String chemin) {
    setState(() {
      _imagePath = chemin;
    });
  }

  /// Récupère la localisation.
  void _localisationPrise({
    required double latitude,
    required double longitude,
    required String adresse,
  }) {
    setState(() {
      _latitude = latitude;
      _longitude = longitude;
      _adresse = adresse;
    });
  }

  /// Enregistre l'endroit.
  void _enregistrerEndroit() {
    final nom = _nomController.text.trim();

    /// Vérification minimale du nom.
    if (nom.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez saisir le nom de l’endroit.',
          ),
        ),
      );

      return;
    }

    /// Création de l'objet Endroit.
    final endroit = Endroit(
      nom: nom,
      imagePath: _imagePath,
      latitude: _latitude,
      longitude: _longitude,
      adresse: _adresse,
    );

    /// Récupération du Provider.
    context
        .read<EndroitsProvider>()
        .ajouterEndroit(endroit);

    /// Retour vers l'écran principal.
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Ajout d’un nouvel endroit',
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,

          children: [
            /// -------------------------
            /// NOM DE L'ENDROIT
            /// -------------------------
            TextField(
              controller: _nomController,

              decoration: const InputDecoration(
                labelText: 'Nom de l’endroit',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 24),

            /// -------------------------
            /// PHOTO
            /// -------------------------
            const Text(
              'Photo',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            ImagePrise(
              imagePath: _imagePath,
              onImageTaken: _photoPrise,
            ),

            const SizedBox(height: 24),

            /// -------------------------
            /// LOCALISATION
            /// -------------------------
            const Text(
              'Localisation',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            LocalisationPrise(
              latitude: _latitude,
              longitude: _longitude,
              adresse: _adresse,
              onLocationTaken:
              _localisationPrise,
            ),

            const SizedBox(height: 25),

            /// -------------------------
            /// BOUTON ENREGISTRER
            /// -------------------------
            SizedBox(
              width: double.infinity,

              child: FilledButton.icon(
                onPressed: _enregistrerEndroit,

                icon: const Icon(
                  Icons.save,
                ),

                label: const Text(
                  'Enregistrer l’endroit',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}