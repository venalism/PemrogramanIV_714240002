import 'package:flutter/material.dart';

import '../../model/contact_model.dart';

class ContactCard extends StatelessWidget {
  const ContactCard({
    super.key,
    required this.response,
    required this.onDismissed,
  });
  final ContactResponse response;
  final VoidCallback onDismissed;

  @override
  Widget build(BuildContext context) => Dismissible(
    key: ObjectKey(response),
    onDismissed: (_) => onDismissed(),
    child: Card(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: ListTile(
        title: Text(response.message),
        subtitle: Text(
          [
            if (response.insertedId != null) 'ID: ${response.insertedId}',
            'Status: ${response.status}',
          ].join('\n'),
        ),
        trailing: IconButton(
          tooltip: 'Tutup respons',
          icon: const Icon(Icons.close),
          onPressed: onDismissed,
        ),
      ),
    ),
  );
}
