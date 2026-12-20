import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/materi_model.dart';

class MateriService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<MateriModel>> getMateriList() {
    return _db.collection('materi').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => MateriModel.fromMap(doc.id, doc.data()))
          .toList();
    });
  }
}
