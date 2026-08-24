/// Modèle représentant un endroit préféré.
///
/// Cette classe contient toutes les informations
/// nécessaires pour afficher et mémoriser un endroit.
class Endroit {
  /// Nom donné par l'utilisateur à l'endroit.
  final String nom;

  /// Chemin local de la photo prise avec l'appareil.
  ///
  /// Peut être null si aucune photo n'a encore été prise.
  final String? imagePath;

  /// Latitude GPS de l'endroit.
  final double? latitude;

  /// Longitude GPS de l'endroit.
  final double? longitude;

  /// Adresse ou description de la localisation.
  final String? adresse;

  Endroit({
    required this.nom,
    this.imagePath,
    this.latitude,
    this.longitude,
    this.adresse,
  });
}
