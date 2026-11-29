import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/contact.dart';
import 'contact_avatar.dart';

class ContactCard extends StatelessWidget {
  const ContactCard({
    super.key,
    required this.contact,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleFavorite,
    required this.onCall,
  });

  final Contact contact;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleFavorite;
  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final initials = [
      if (contact.prenom.isNotEmpty) contact.prenom[0],
      if (contact.nom.isNotEmpty) contact.nom[0],
    ].join().toUpperCase();
    return Semantics(
      container: true,
      label: l10n.contactAccessibleLabel(
        '${contact.prenom} ${contact.nom}',
        contact.telephone,
      ),
      child: Card(
        margin: const EdgeInsets.only(bottom: 10),
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
        child: ListTile(
          contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
          onTap: onTap,
          leading: ContactAvatar(
            photoData: contact.photoData,
            initials: initials.isEmpty ? '?' : initials,
          ),
          title: Text(
            '${contact.prenom} ${contact.nom}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.phone_outlined,
                      size: 15,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        contact.telephone,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (contact.email?.isNotEmpty == true)
                  Text(
                    contact.email!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          isThreeLine: contact.email?.isNotEmpty == true,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: l10n.callContact,
                onPressed: onCall,
                style: IconButton.styleFrom(
                  foregroundColor: colorScheme.primary,
                  backgroundColor: colorScheme.primaryContainer,
                ),
                icon: const Icon(Icons.call_rounded),
              ),
              IconButton(
                tooltip: contact.isFavorite
                    ? l10n.removeFavorite
                    : l10n.markFavorite,
                onPressed: onToggleFavorite,
                icon: Icon(contact.isFavorite ? Icons.star : Icons.star_border),
              ),
              PopupMenuButton<String>(
                onSelected: (choice) {
                  if (choice == 'edit') onEdit();
                  if (choice == 'delete') onDelete();
                },
                itemBuilder: (context) => [
                  PopupMenuItem(value: 'edit', child: Text(l10n.edit)),
                  PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
