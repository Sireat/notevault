import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'notes_event.dart';
import 'notes_state.dart';
import '../repository/notes_repository.dart';
import '../model/note_model.dart';
import '../../../common/res/strings.dart';

class NotesBloc extends Bloc<NotesEvent, NotesState> {
  final NotesRepository _notesRepository;
  DocumentSnapshot? _lastDocument;
  bool _hasMore = false;

  NotesBloc({required NotesRepository notesRepository})
      : _notesRepository = notesRepository,
        super(const NotesInitial()) {
    on<LoadNotes>(_onLoadNotes);
    on<LoadMoreNotes>(_onLoadMoreNotes);
    on<CreateNote>(_onCreateNote);
    on<UpdateNote>(_onUpdateNote);
    on<DeleteNote>(_onDeleteNote);
  }

  Future<void> _onLoadNotes(
    LoadNotes event,
    Emitter<NotesState> emit,
  ) async {
    emit(const NotesLoading());
    try {
      final result = await _notesRepository.getNotesPaginated();
      _lastDocument = result.lastDocument;
      _hasMore = result.hasMore;
      emit(NotesLoaded(result.notes, hasMore: result.hasMore));
    } on FirebaseException catch (e) {
      // Handle index errors gracefully
      if (e.code == 'failed-precondition' && (e.message?.contains('index') ?? false)) {
        // Index not created yet - emit empty list
        _lastDocument = null;
        _hasMore = false;
        emit(const NotesLoaded([], hasMore: false));
      } else {
        emit(NotesError(e.toString()));
      }
    } catch (e) {
      emit(NotesError(e.toString()));
    }
  }

  Future<void> _onLoadMoreNotes(
    LoadMoreNotes event,
    Emitter<NotesState> emit,
  ) async {
    final currentState = state;
    if (currentState is! NotesLoaded || 
        currentState.isLoadingMore || 
        !_hasMore || 
        _lastDocument == null) {
      return;
    }

    emit(currentState.copyWith(isLoadingMore: true));
    
    try {
      final result = await _notesRepository.getNotesPaginated(
        startAfter: _lastDocument,
      );
      
      _lastDocument = result.lastDocument;
      _hasMore = result.hasMore;
      
      final updatedNotes = [...currentState.notes, ...result.notes];
      emit(NotesLoaded(
        updatedNotes,
        hasMore: result.hasMore,
        isLoadingMore: false,
      ));
    } on FirebaseException catch (e) {
      // Handle index errors gracefully
      if (e.code == 'failed-precondition' && (e.message?.contains('index') ?? false)) {
        emit(currentState.copyWith(isLoadingMore: false));
      } else {
        emit(NotesError(e.toString()));
      }
    } catch (e) {
      emit(NotesError(e.toString()));
    }
  }

  Future<void> _onCreateNote(
    CreateNote event,
    Emitter<NotesState> emit,
  ) async {
    try {
      // Create note in Firebase
      final newNote = await _notesRepository.createNote(
        title: event.title,
        content: event.content,
      );
      
      // Optimistically update the list if we have a loaded state
      final currentState = state;
      if (currentState is NotesLoaded) {
        final updatedNotes = [newNote, ...currentState.notes];
        // Sort by updated_at descending
        updatedNotes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        // Keep the loaded state - don't emit success separately
        emit(NotesLoaded(updatedNotes, hasMore: currentState.hasMore));
      } else {
        // If not loaded, reload first page without showing loading
        final result = await _notesRepository.getNotesPaginated();
        _lastDocument = result.lastDocument;
        _hasMore = result.hasMore;
        emit(NotesLoaded(result.notes, hasMore: result.hasMore));
      }
    } catch (e) {
      emit(NotesError(e.toString()));
    }
  }

  Future<void> _onUpdateNote(
    UpdateNote event,
    Emitter<NotesState> emit,
  ) async {
    try {
      // Update note in Firebase
      final updatedNote = await _notesRepository.updateNote(
        id: event.id,
        title: event.title,
        content: event.content,
      );
      
      // Optimistically update the list if we have a loaded state
      final currentState = state;
      if (currentState is NotesLoaded) {
        final updatedNotes = currentState.notes.map((note) {
          return note.id == event.id ? updatedNote : note;
        }).toList();
        // Sort by updated_at descending
        updatedNotes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        // Keep the loaded state - don't emit success separately
        emit(NotesLoaded(updatedNotes, hasMore: currentState.hasMore));
      } else {
        // If not loaded, reload first page without showing loading
        final result = await _notesRepository.getNotesPaginated();
        _lastDocument = result.lastDocument;
        _hasMore = result.hasMore;
        emit(NotesLoaded(result.notes, hasMore: result.hasMore));
      }
    } catch (e) {
      emit(NotesError(e.toString()));
    }
  }

  Future<void> _onDeleteNote(
    DeleteNote event,
    Emitter<NotesState> emit,
  ) async {
    try {
      await _notesRepository.deleteNote(event.id);
      // Reload first page after deleting note
      add(const LoadNotes());
    } catch (e) {
      emit(NotesError(e.toString()));
    }
  }
}

