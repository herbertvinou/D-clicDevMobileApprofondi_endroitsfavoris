import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class LocalisationPrise extends StatefulWidget {
  /// Latitude de la localisation déjà sélectionnée.
  final double? latitude;

  /// Longitude de la localisation déjà sélectionnée.
  final double? longitude;

  /// Adresse correspondant aux coordonnées GPS.
  final String? adresse;

  /// Fonction appelée lorsque la localisation est obtenue.
  final void Function({
  required double latitude,
  required double longitude,
  required String adresse,
  }) onLocationTaken;

  const LocalisationPrise({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.adresse,
    required this.onLocationTaken,
  });

  @override
  State<LocalisationPrise> createState() =>
      _LocalisationPriseState();
}

class _LocalisationPriseState extends State<LocalisationPrise> {
  // ============================================================
  // ÉTAT
  // ============================================================

  bool _chargement = false;

  // ------------------------------------------------------------
  // On conserve les coordonnées localement.
  //
  // C'est important :
  // après avoir récupéré le GPS, la carte doit pouvoir
  // s'afficher immédiatement sans attendre que le parent
  // reconstruise ce widget.
  // ------------------------------------------------------------

  double? _latitude;
  double? _longitude;
  String? _adresse;

  // ============================================================
  // GEOCODING
  // ============================================================

  final Geocoding _geocoding = Geocoding();

  // ============================================================
  // GOOGLE MAPS
  // ============================================================

  GoogleMapController? _mapController;

  // ============================================================
  // INITIALISATION
  // ============================================================

  @override
  void initState() {
    super.initState();

    _latitude = widget.latitude;
    _longitude = widget.longitude;
    _adresse = widget.adresse;
  }

  // ============================================================
  // SI LE PARENT MODIFIE LES COORDONNÉES
  // ============================================================

  @override
  void didUpdateWidget(
      covariant LocalisationPrise oldWidget,
      ) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.latitude != widget.latitude ||
        oldWidget.longitude != widget.longitude ||
        oldWidget.adresse != widget.adresse) {
      setState(() {
        _latitude = widget.latitude;
        _longitude = widget.longitude;
        _adresse = widget.adresse;
      });
    }
  }

  // ============================================================
  // OBTENIR LA LOCALISATION
  // ============================================================

  Future<void> _obtenirLocalisation() async {
    if (_chargement) return;

    setState(() {
      _chargement = true;
    });

    try {
      // ==========================================================
      // 1. VÉRIFIER LE SERVICE GPS
      // ==========================================================

      final bool serviceActive =
      await Geolocator.isLocationServiceEnabled();

      if (!serviceActive) {
        throw Exception(
          'La localisation est désactivée. '
              'Veuillez activer le GPS.',
        );
      }

      // ==========================================================
      // 2. VÉRIFIER LES PERMISSIONS
      // ==========================================================

      LocationPermission permission =
      await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission =
        await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        throw Exception(
          'La permission de localisation a été refusée.',
        );
      }

      if (permission ==
          LocationPermission.deniedForever) {
        throw Exception(
          'La permission de localisation a été '
              'définitivement refusée. '
              'Veuillez l\'activer dans les paramètres.',
        );
      }

      // ==========================================================
      // 3. RÉCUPÉRER LA POSITION GPS
      // ==========================================================

      final Position position =
      await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      // ==========================================================
      // 4. RÉCUPÉRER L'ADRESSE
      // ==========================================================

      String adresse = '';

      try {
        final List<Placemark> placemarks =
        await _geocoding.placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isNotEmpty) {
          final Placemark placemark =
              placemarks.first;

          final List<String> elements = [];

          // Rue
          if (placemark.street != null &&
              placemark.street!.isNotEmpty) {
            elements.add(
              placemark.street!,
            );
          }

          // Ville
          if (placemark.locality != null &&
              placemark.locality!.isNotEmpty) {
            elements.add(
              placemark.locality!,
            );
          }

          // Pays
          if (placemark.country != null &&
              placemark.country!.isNotEmpty) {
            elements.add(
              placemark.country!,
            );
          }

          adresse = elements.join(', ');
        }
      } catch (e) {
        debugPrint(
          'Erreur de géocodage : $e',
        );
      }

      // ==========================================================
      // 5. SI L'ADRESSE N'EST PAS DISPONIBLE
      // ==========================================================

      if (adresse.isEmpty) {
        adresse =
        'Latitude : '
            '${position.latitude.toStringAsFixed(5)}\n'
            'Longitude : '
            '${position.longitude.toStringAsFixed(5)}';
      }

      // ==========================================================
      // 6. CONSTRUIRE LA POSITION GOOGLE MAPS
      // ==========================================================

      final LatLng nouvellePosition = LatLng(
        position.latitude,
        position.longitude,
      );

      // ==========================================================
      // 7. METTRE À JOUR L'ÉTAT LOCAL
      //
      // La carte va apparaître immédiatement.
      // ==========================================================

      if (!mounted) return;

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _adresse = adresse;
      });

      // ==========================================================
      // 8. INFORMER LE WIDGET PARENT
      // ==========================================================

      widget.onLocationTaken(
        latitude: position.latitude,
        longitude: position.longitude,
        adresse: adresse,
      );

      // ==========================================================
      // 9. CENTRER LA CARTE SUR LA POSITION
      // ==========================================================

      if (_mapController != null) {
        await _mapController!.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: nouvellePosition,
              zoom: 16,
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst(
              'Exception: ',
              '',
            ),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _chargement = false;
        });
      }
    }
  }

  // ============================================================
  // GOOGLE MAPS
  // ============================================================

  void _onMapCreated(
      GoogleMapController controller,
      ) {
    _mapController = controller;

    // Si une position existe déjà,
    // on centre la carte dessus.
    if (_latitude != null &&
        _longitude != null) {
      controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(
              _latitude!,
              _longitude!,
            ),
            zoom: 16,
          ),
        ),
      );
    }
  }

  // ============================================================
  // LIBÉRATION
  // ============================================================

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  // ============================================================
  // CARTE GOOGLE MAPS
  // ============================================================

  Widget _buildCarte() {
    if (_latitude == null ||
        _longitude == null) {
      return const SizedBox.shrink();
    }

    final LatLng position = LatLng(
      _latitude!,
      _longitude!,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: double.infinity,

        // Hauteur similaire à l'aperçu
        // de ta capture d'écran.
        height: 180,

        child: GoogleMap(
          // ------------------------------------------------------
          // CONTRÔLEUR
          // ------------------------------------------------------

          onMapCreated: _onMapCreated,

          // ------------------------------------------------------
          // POSITION DE LA CAMÉRA
          // ------------------------------------------------------

          initialCameraPosition: CameraPosition(
            target: position,
            zoom: 16,
          ),

          // ------------------------------------------------------
          // MARQUEUR ROUGE
          //
          // C'est le marqueur rouge Google Maps.
          // ------------------------------------------------------

          markers: {
            Marker(
              markerId: const MarkerId(
                'localisation_endroit',
              ),
              position: position,
              infoWindow: InfoWindow(
                title: 'Endroit sélectionné',
                snippet: _adresse,
              ),
            ),
          },

          // ------------------------------------------------------
          // APPARENCE / COMPORTEMENT
          // ------------------------------------------------------

          // Pas de bouton + / -
          zoomControlsEnabled: false,

          // Pas de bouton "ma position"
          myLocationButtonEnabled: false,

          // Pas de barre supplémentaire
          mapToolbarEnabled: false,

          // ------------------------------------------------------
          // ON TRANSFORME LA CARTE EN APERÇU
          //
          // Comme sur ta capture d'écran :
          // l'utilisateur voit la carte mais ne la manipule pas.
          // ------------------------------------------------------

          scrollGesturesEnabled: false,
          zoomGesturesEnabled: false,
          rotateGesturesEnabled: false,
          tiltGesturesEnabled: false,

          // Pas de bouton de boussole.
          compassEnabled: false,

          // Pas de localisation bleue.
          //
          // On veut uniquement le marqueur rouge.
          myLocationEnabled: false,
        ),
      ),
    );
  }

  // ============================================================
  // INTERFACE
  // ============================================================

  @override
  Widget build(BuildContext context) {
    // ============================================================
    // AUCUNE LOCALISATION
    // ============================================================

    if (_latitude == null ||
        _longitude == null) {
      return SizedBox(
        width: double.infinity,
        child: _chargement
            ? const Center(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: CircularProgressIndicator(),
          ),
        )
            : TextButton.icon(
          onPressed: _obtenirLocalisation,
          icon: const Icon(
            Icons.location_on,
          ),
          label: const Text(
            'Obtenir ma localisation',
          ),
        ),
      );
    }

    // ============================================================
    // LOCALISATION DISPONIBLE
    // ============================================================

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ========================================================
        // TITRE
        // ========================================================


        const Text(
          'Votre endroit est marqué sur la carte par un point rouge.',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 8),

        // ========================================================
        // APERÇU GOOGLE MAPS
        // ========================================================

        _buildCarte(),

        const SizedBox(height: 8),

        // ========================================================
        // ADRESSE
        // ========================================================

        Row(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.location_on,
              size: 19,
              color: Colors.red,
            ),

            const SizedBox(width: 5),

            Expanded(
              child: Text(
                _adresse ??
                    'Localisation obtenue',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 5),

        // ========================================================
        // COORDONNÉES
        //
        // Tu peux supprimer ce bloc si tu ne veux pas
        // afficher les coordonnées à l'utilisateur.
        // ========================================================

        Text(
          'Lat: ${_latitude!.toStringAsFixed(5)}, '
              'Lng: ${_longitude!.toStringAsFixed(5)}',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),

        const SizedBox(height: 5),

        // ========================================================
        // ACTUALISER
        // ========================================================

        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _chargement
                ? null
                : _obtenirLocalisation,
            icon: const Icon(
              Icons.refresh,
              size: 18,
            ),
            label: const Text(
              'Actualiser la localisation',
            ),
          ),
        ),
      ],
    );
  }
}