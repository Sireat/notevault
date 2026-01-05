import 'package:equatable/equatable.dart';
import '../model/note_model.dart';

abstract class NotesState extends Equatable {
  const NotesState();

  @override
  List<Object> get props => [];
}

class NotesInitial extends NotesState {
  const NotesInitial();
}

class NotesLoading extends NotesState {
  const NotesLoading();
}

class NotesLoaded extends NotesState {
  final List<NoteModel> notes;
  final bool hasMore;
  final bool isLoadingMore;

  const NotesLoaded(
    this.notes, {
    this.hasMore = false,
    this.isLoadingMore = false,
  });

  NotesLoaded copyWith({
    List<NoteModel>? notes,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return NotesLoaded(
      notes ?? this.notes,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object> get props => [notes, hasMore, isLoadingMore];
}

class NotesError extends NotesState {
  final String message;

  const NotesError(this.message);

  @override
  List<Object> get props => [message];
}

class NoteOperationSuccess extends NotesState {
  final String message;

  const NoteOperationSuccess(this.message);

  @override
  List<Object> get props => [message];
}

