import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:portfolio/core/data/firebase_paths.dart';

/// Source of one section's content. Cubits depend on this, not on Firestore,
/// so tests can hand them a fake.
abstract interface class ContentRepository<T> {
  Future<T> fetch();
}

/// Reads one Firestore document and parses it into [T].
final class FirestoreContentRepository<T> implements ContentRepository<T> {
  const FirestoreContentRepository(this._firestore, this._path, this._parse);

  final FirebaseFirestore _firestore;
  final DocPath _path;
  final T Function(Map<String, dynamic> json) _parse;

  @override
  Future<T> fetch() async {
    final snapshot =
        await _firestore.collection(_path.collection).doc(_path.document).get();
    final data = snapshot.data();
    if (data == null) throw ContentNotFound(_path);
    return _parse(data);
  }
}

class ContentNotFound implements Exception {
  const ContentNotFound(this.path);

  final DocPath path;

  @override
  String toString() =>
      'ContentNotFound: ${path.collection}/${path.document} does not exist';
}
