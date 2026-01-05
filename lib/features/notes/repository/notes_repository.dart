import 'dart:async';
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
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) {
        return <NoteModel>[];
      }
      
      final notes = snapshot.docs
          .map((doc) => NoteModel.fromFirestore(doc))
          .toList();
      
      // Sort by updated_at in descending order (most recent first)
      notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      
      return notes;
    }).handleError((error, stackTrace) {
      // Errors are handled in BLoC listener
      // This prevents the stream from crashing
    });
  }

  static const int _pageSize = 10;

  // Get notes with pagination (first page)
  Future<({List<NoteModel> notes, DocumentSnapshot? lastDocument, bool hasMore})> getNotesPaginated({
    DocumentSnapshot? startAfter,
  }) async {
    try {
      if (_userId.isEmpty) {
        return (notes: <NoteModel>[], lastDocument: null, hasMore: false);
      }

      Query query = _notesCollection
          .where('user_id', isEqualTo: _userId)
          .limit(_pageSize + 1); // Fetch one extra to check if there are more

      // If startAfter is provided, start from that document
      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      final snapshot = await query.get();

      if (snapshot.docs.isEmpty) {
        return (notes: <NoteModel>[], lastDocument: null, hasMore: false);
      }

      // Check if there are more documents
      final hasMore = snapshot.docs.length > _pageSize;
      final docs = hasMore 
          ? snapshot.docs.sublist(0, _pageSize)
          : snapshot.docs;

      final notes = docs
          .map((doc) => NoteModel.fromFirestore(doc))
          .toList();
      
      // Sort by updated_at in descending order (most recent first)
      notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      
      // Use the last document from the sorted list for pagination
      // But we need to find the actual last document from the original query
      final lastDocument = docs.isNotEmpty ? docs.last : null;
      
      return (notes: notes, lastDocument: lastDocument, hasMore: hasMore);
    } on FirebaseException catch (e) {
      // Handle index error gracefully
      if (e.code == 'failed-precondition' && (e.message?.contains('index') ?? false)) {
        // Index not created yet - fallback to fetching all and paginating in memory
        return _getNotesPaginatedFallback(startAfter);
      }
      throw _handleFirestoreException(e);
    } catch (e) {
      throw Exception('Failed to load notes: ${e.toString()}');
    }
  }

  // Fallback pagination when index is not available (fetch all, paginate in memory)
  Future<({List<NoteModel> notes, DocumentSnapshot? lastDocument, bool hasMore})> _getNotesPaginatedFallback(
    DocumentSnapshot? startAfter,
  ) async {
    try {
      if (_userId.isEmpty) {
        return (notes: <NoteModel>[], lastDocument: null, hasMore: false);
      }

      // Fetch all notes (without orderBy to avoid index requirement)
      final snapshot = await _notesCollection
          .where('user_id', isEqualTo: _userId)
          .get();

      if (snapshot.docs.isEmpty) {
        return (notes: <NoteModel>[], lastDocument: null, hasMore: false);
      }

      // Convert to models and sort
      final allNotes = snapshot.docs
          .map((doc) => NoteModel.fromFirestore(doc))
          .toList();
      
      allNotes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

      // Find start index if startAfter is provided
      int startIndex = 0;
      if (startAfter != null) {
        final startAfterId = startAfter.id;
        startIndex = allNotes.indexWhere((note) => note.id == startAfterId);
        if (startIndex == -1) {
          return (notes: <NoteModel>[], lastDocument: null, hasMore: false);
        }
        startIndex += 1; // Start after the found document
      }

      // Get the page
      final endIndex = (startIndex + _pageSize).clamp(0, allNotes.length);
      final pageNotes = allNotes.sublist(
        startIndex.clamp(0, allNotes.length),
        endIndex,
      );

      final hasMore = endIndex < allNotes.length;
      final lastDocument = pageNotes.isNotEmpty 
          ? snapshot.docs.firstWhere((doc) => doc.id == pageNotes.last.id)
          : null;

      return (notes: pageNotes, lastDocument: lastDocument, hasMore: hasMore);
    } catch (e) {
      return (notes: <NoteModel>[], lastDocument: null, hasMore: false);
    }
  }

  // Get all notes for the current user (kept for backward compatibility)
  Future<List<NoteModel>> getNotes() async {
    try {
      if (_userId.isEmpty) {
        return [];
      }

      final snapshot = await _notesCollection
          .where('user_id', isEqualTo: _userId)
          .get();

      if (snapshot.docs.isEmpty) {
        return [];
      }

      final notes = snapshot.docs
          .map((doc) => NoteModel.fromFirestore(doc))
          .toList();
      
      // Sort by updated_at in descending order (most recent first)
      notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      
      return notes;
    } on FirebaseException catch (e) {
      // Handle index error gracefully
      if (e.code == 'failed-precondition' && (e.message?.contains('index') ?? false)) {
        // Index not created yet - return empty list
        return [];
      }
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
      case 'failed-precondition':
        // Check if it's an index error
        if (e.message?.contains('index') ?? false) {
          return 'Firestore index required. Please create the index in Firebase Console. Check README for instructions.';
        }
        return 'Firestore error: ${e.message ?? 'Unknown error'}';
      default:
        return 'Firestore error: ${e.message ?? 'Unknown error'}';
    }
  }
}

