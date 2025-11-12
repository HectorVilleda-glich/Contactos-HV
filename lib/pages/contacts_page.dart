import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../Firestone_service.dart';



class ContactsPage extends StatefulWidget {
  const ContactsPage({super.key});

  @override
  State<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {
  final FirestoreService _service = FirestoreService();

  Future<void> _addOrEditContact({DocumentSnapshot? doc}) async {
    final nameCtrl = TextEditingController(text: doc?['name'] ?? '');
    final phoneCtrl = TextEditingController(text: doc?['phone'] ?? '');
    final emailCtrl = TextEditingController(text: doc?['email'] ?? '');
    bool favorite = doc?['favorite'] ?? false;

    final isEditing = doc != null;

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(isEditing ? 'Editar contacto' : 'Nuevo contacto'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nombre')),
              TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Teléfono')),
              TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Correo')),
              Row(
                children: [
                  Checkbox(
                    value: favorite,
                    onChanged: (val) => setState(() => favorite = val!),
                  ),
                  const Text('Favorito'),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                final phone = phoneCtrl.text.trim();
                final email = emailCtrl.text.trim();
                if (name.isEmpty || phone.isEmpty || email.isEmpty) return;

                if (isEditing) {
                  await _service.updateContact(doc!.id, name, phone, email, favorite);
                } else {
                  await _service.addContact(name, phone, email, favorite);
                }
                if (context.mounted) Navigator.pop(context);
              },
              child: Text(isEditing ? 'Guardar' : 'Agregar'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteContact(String id) async {
    await _service.deleteContact(id);
  }

  String _formatDate(Timestamp ts) {
    final date = ts.toDate();
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis Contactos')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addOrEditContact(),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _service.getContactsStream(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final contacts = snapshot.data!.docs;
          if (contacts.isEmpty) {
            return const Center(child: Text('No hay contactos aún.'));
          }

          return ListView.builder(
            itemCount: contacts.length,
            itemBuilder: (_, i) {
              final doc = contacts[i];
              final name = doc['name'];
              final favorite = doc['favorite'] ?? false;

              return ListTile(
                title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                leading: Icon(
                  favorite ? Icons.star : Icons.star_border,
                  color: favorite ? Colors.amber : Colors.grey,
                ),
                onTap: () {
                  // Mostrar detalles
                  showModalBottomSheet(
                    context: context,
                    builder: (_) => Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('📞 Teléfono: ${doc['phone']}'),
                          Text('📧 Email: ${doc['email']}'),
                          Text('🕒 Creado: ${_formatDate(doc['createdAt'])}'),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () {
                                  Navigator.pop(context);
                                  _addOrEditContact(doc: doc);
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () {
                                  Navigator.pop(context);
                                  _deleteContact(doc.id);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
