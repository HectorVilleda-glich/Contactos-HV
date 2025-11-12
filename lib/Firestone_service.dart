import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Crear contacto
  Future<void> addContact(String name, String phone, String email, bool favorite) async {
    await _db.collection('contacts').add({
      'name': name,
      'phone': phone,
      'email': email,
      'favorite': favorite,
      'createdAt': DateTime.now(),
    });
  }

  // Leer contactos en tiempo real
  Stream<QuerySnapshot> getContactsStream() {
    return _db.collection('contacts').orderBy('createdAt', descending: true).snapshots();
  }

  // Actualizar contacto
  Future<void> updateContact(String id, String name, String phone, String email, bool favorite) async {
    await _db.collection('contacts').doc(id).update({
      'name': name,
      'phone': phone,
      'email': email,
      'favorite': favorite,
    });
  }

  // Eliminar contacto
  Future<void> deleteContact(String id) async {
    await _db.collection('contacts').doc(id).delete();
  }
}
