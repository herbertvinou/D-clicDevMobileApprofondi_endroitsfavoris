import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/endroits_provider.dart';
import '../vue/endroit_detail.dart';

class EndroitsList extends StatelessWidget {
  const EndroitsList({super.key});

  @override
  Widget build(BuildContext context) {
    /// On écoute le Provider.
    final provider = context.watch<EndroitsProvider>();

    /// Aucun endroit enregistré.
    if (provider.endroits.isEmpty) {
      return const _AucunEndroit();
    }

    /// Au moins un endroit existe.
    return ListView.builder(
      padding: const EdgeInsets.all(16),

      itemCount: provider.endroits.length,

      itemBuilder: (context, index) {
        final endroit = provider.endroits[index];

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(
            vertical: 6,
          ),

          /// Photo circulaire.
          leading: CircleAvatar(
            radius: 25,
            backgroundImage: endroit.imagePath != null
                ? FileImage(File(endroit.imagePath!))
                : null,
            child: endroit.imagePath == null
                ? const Icon(Icons.place)
                : null,
          ),

          title: Text(
            endroit.nom,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),

          subtitle: Text(
            endroit.adresse ??
                'Localisation non disponible',
          ),

          trailing: const Icon(
            Icons.chevron_right,
          ),

          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EndroitDetail(
                  endroit: endroit,
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// Widget affiché lorsqu'il n'existe aucun endroit.
class _AucunEndroit extends StatelessWidget {
  const _AucunEndroit();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment:
        MainAxisAlignment.center,

        children: [
          Icon(
            Icons.location_on_outlined,
            size: 55,
            color: Colors.grey.shade500,
          ),

          const SizedBox(height: 20),

          Text(
            'Aucun endroit favori pour le moment.',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Appuyez sur + pour en ajouter un.',
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}