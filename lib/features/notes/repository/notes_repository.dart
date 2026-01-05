import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../model/note_model.dart';

class NotesRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _userId => _auth.currentUser?.uid ?? '';

  // Collection reference
  CollectionReference get _notesCollection => _firestore.collection('notes');

  // Stream of notes for the current user (real-time updates)
  Stream<List<NoteModel>> getNotesStream() {
    if (_userId.isEmpty) {
      return Stream.value([]);
    }

    return _notesCollection
        .where('user_id', isEqualTo: _userId)
        .orderBy('updated_at', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => NoteModel.fromFirestore(doc))
          .toList();
    });
  }

  // Get all notes for the current user
  Future<List<NoteModel>> getNotes() async {
    try {
      if (_userId.isEmpty) {
        throw Exception('User not authenticated');
      }

      final snapshot = await _notesCollection
          .where('user_id', isEqualTo: _userId)
          .orderBy('updated_at', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => NoteModel.fromFirestore(doc))
          .toList();
    } on FirebaseException catch (e) {
      throw _handleFirestoreException(e);
    } catch (e) {
      throw Exception('Failed to load notes: ${e.toString()}');
    }
  }

  // Create a new note
  Future<NoteModel> createNote({
    required String title,
    required String content,
  }) async {
    try {
      if (_userId.isEmpty) {
        throw Exception('User not authenticated');
      }

      final now = DateTime.now();
      final noteData = {
        'title': title,
        'content': content,
        'user_id': _userId,
        'created_at': Timestamp.fromDate(now),
        'updated_at': Timestamp.fromDate(now),
      };

      final docRef = await _notesCollection.add(noteData);
      final doc = await docRef.get();

      return NoteModel.fromFirestore(doc);
    } on FirebaseException catch (e) {
      throw _handleFirestoreException(e);
    } catch (e) {
      throw Exception('Failed to create note: ${e.toString()}');
    }
  }

  // Update an existing note
  Future<NoteModel> updateNote({
    required String id,
    required String title,
    required String content,
  }) async {
    try {
      if (_userId.isEmpty) {
        throw Exception('User not authenticated');
      }

      final noteRef = _notesCollection.doc(id);
      final noteDoc = await noteRef.get();

      if (!noteDoc.exists) {
        throw Exception('Note not found');
      }

      final noteData = noteDoc.data() as Map<String, dynamic>;
      if (noteData['user_id'] != _userId) {
        throw Exception('Unauthorized: You can only update your own notes');
      }

      await noteRef.update({
        'title': title,
        'content': content,
        'updated_at': Timestamp.fromDate(DateTime.now()),
      });

      final updatedDoc = await noteRef.get();
      return NoteModel.fromFirestore(updatedDoc);
    } on FirebaseException catch (e) {
      throw _handleFirestoreException(e);
    } catch (e) {
      throw Exception('Failed to update note: ${e.toString()}');
    }
  }

  // Delete a note
  Future<void> deleteNote(String id) async {
    try {
      if (_userId.isEmpty) {
        throw Exception('User not authenticated');
      }

      final noteRef = _notesCollection.doc(id);
      final noteDoc = await noteRef.get();

      if (!noteDoc.exists) {
        throw Exception('Note not found');
      }

      final noteData = noteDoc.data() as Map<String, dynamic>;
      if (noteData['user_id'] != _userId) {
        throw Exception('Unauthorized: You can only delete your own notes');
      }

      await noteRef.delete();
    } on FirebaseException catch (e) {
      throw _handleFirestoreException(e);
    } catch (e) {
      throw Exception('Failed to delete note: ${e.toString()}');
    }
  }

  // Handle Firestore exceptions
  String _handleFirestoreException(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'Permission denied. Please check your authentication.';
      case 'unavailable':
        return 'Service unavailable. Please check your connection.';
      case 'deadline-exceeded':
        return 'Request timeout. Please try again.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      default:
        return 'Firestore error: ${e.message ?? 'Unknown error'}';
    }
  }
}

