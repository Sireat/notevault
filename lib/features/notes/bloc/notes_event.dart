import 'package:equatable/equatable.dart';

abstract class NotesEvent extends Equatable {
  const NotesEvent();

  @override
  List<Object> get props => [];
}

class LoadNotes extends NotesEvent {
  const LoadNotes();
}

class LoadMoreNotes extends NotesEvent {
  const LoadMoreNotes();
}

class CreateNote extends NotesEvent {
  final String title;
  final String content;

  const CreateNote({
    required this.title,
    required this.content,
  });

  @override
  List<Object> get props => [title, content];
}

class UpdateNote extends NotesEvent {
  final String id;
  final String title;
  final String content;

  const UpdateNote({
    required this.id,
    required this.title,
    required this.content,
  });

  @override
  List<Object> get props => [id, title, content];
}

class DeleteNote extends NotesEvent {
  final String id;

  const DeleteNote(this.id);

  @override
  List<Object> get props => [id];
}

