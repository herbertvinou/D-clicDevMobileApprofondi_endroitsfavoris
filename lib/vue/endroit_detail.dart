import 'dart:io';

import 'package:flutter/material.dart';

import '../modele/endroit.dart';

class EndroitDetail extends StatelessWidget {
  final Endroit endroit;

  const EndroitDetail({
    super.key,
    required this.endroit,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          endroit.nom,
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,

          children: [
            /// PHOTO
            if (endroit.imagePath != null)
              ClipRRect(
                borderRadius:
                BorderRadius.circular(12),

                child: Image.file(
                  File(endroit.imagePath!),

                  width: double.infinity,
                  height: 230,

                  fit: BoxFit.cover,
                ),
              ),

            const SizedBox(height: 20),

            /// NOM
            Text(
              endroit.nom,

              style: Theme.of(context)
                  .textTheme
                  .headlineSmall!
                  .copyWith(
                fontWeight:
                FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            /// LOCALISATION
            if (endroit.adresse != null)
              ListTile(
                contentPadding:
                EdgeInsets.zero,

                leading: const Icon(
                  Icons.location_on,
                ),

                title: const Text(
                  'Localisation',
                ),

                subtitle: Text(
                  endroit.adresse!,
                ),
              ),

            /// COORDONNÉES
            if (endroit.latitude != null &&
                endroit.longitude != null)
              ListTile(
                contentPadding:
                EdgeInsets.zero,

                leading: const Icon(
                  Icons.gps_fixed,
                ),

                title: const Text(
                  'Coordonnées GPS',
                ),

                subtitle: Text(
                  '${endroit.latitude}, '
                      '${endroit.longitude}',
                ),
              ),
          ],
        ),
      ),
    );
  }
}