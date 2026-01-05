import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../common/res/colors.dart';
import '../../../../common/res/strings.dart';
import '../../../../common/utils/validators.dart';
import '../../bloc/notes_bloc.dart';
import '../../bloc/notes_event.dart';
import '../../bloc/notes_state.dart';
import '../../model/note_model.dart';

class NoteEditScreen extends StatefulWidget {
  final NoteModel? note;

  const NoteEditScreen({super.key, this.note});

  @override
  State<NoteEditScreen> createState() => _NoteEditScreenState();
}

class _NoteEditScreenState extends State<NoteEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  final FocusNode _titleFocusNode = FocusNode();
  final FocusNode _contentFocusNode = FocusNode();
  bool _isSaving = false;
  static const int _maxTitleLength = 100;
  static const int _maxContentLength = 5000;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _contentController = TextEditingController(text: widget.note?.content ?? '');
    
    // Add listeners for character count updates
    _titleController.addListener(() => setState(() {}));
    _contentController.addListener(() => setState(() {}));
    
    // Auto-focus title field when creating new note
    if (widget.note == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _titleFocusNode.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _titleFocusNode.dispose();
    _contentFocusNode.dispose();
    super.dispose();
  }

  void _handleSave() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSaving = true;
      });

      if (widget.note == null) {
        // Create new note
        context.read<NotesBloc>().add(
              CreateNote(
                title: _titleController.text.trim(),
                content: _contentController.text.trim(),
              ),
            );
      } else {
        // Update existing note
        context.read<NotesBloc>().add(
              UpdateNote(
                id: widget.note!.id,
                title: _titleController.text.trim(),
                content: _contentController.text.trim(),
              ),
            );
      }

      // Navigation will be handled by success state listener
    }
  }

  @override
  Widget build(BuildContext context) {
    final titleLength = _titleController.text.length;
    final contentLength = _contentController.text.length;
    final isTitleValid = titleLength > 0 && titleLength <= _maxTitleLength;
    final isContentValid = contentLength > 0 && contentLength <= _maxContentLength;
    final canSave = isTitleValid && isContentValid && !_isSaving;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            Icon(
              widget.note == null ? Icons.note_add : Icons.edit_note,
              size: 24,
            ),
            const SizedBox(width: 12),
            Text(
              widget.note == null ? AppStrings.createNote : AppStrings.editNote,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.textOnPrimary),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: ElevatedButton.icon(
                onPressed: canSave ? _handleSave : null,
                icon: const Icon(Icons.save, size: 20),
                label: const Text(AppStrings.save),
                style: ElevatedButton.styleFrom(
                  backgroundColor: canSave ? AppColors.textOnPrimary : AppColors.textOnPrimary.withOpacity(0.5),
                  foregroundColor: canSave ? AppColors.primary : AppColors.textSecondary,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
              ),
            ),
        ],
      ),
      body: BlocListener<NotesBloc, NotesState>(
        listener: (context, state) {
          if (state is NotesError && _isSaving) {
            setState(() {
              _isSaving = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
              ),
            );
          } else if (state is NotesLoaded && _isSaving) {
            // Successfully saved - show success and navigate immediately
            setState(() {
              _isSaving = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: AppColors.textOnPrimary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.note == null 
                            ? AppStrings.noteCreated 
                            : AppStrings.noteUpdated,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                backgroundColor: AppColors.success,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                duration: const Duration(seconds: 1),
              ),
            );
            // Navigate back immediately - don't wait
            Navigator.of(context).pop();
          }
        },
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title Section
                      Row(
                        children: [
                          Icon(
                            Icons.title,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            AppStrings.noteTitle,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _titleController,
                        focusNode: _titleFocusNode,
                        decoration: InputDecoration(
                          hintText: 'Give your note a title...',
                          hintStyle: TextStyle(
                            color: AppColors.textSecondary.withOpacity(0.6),
                          ),
                          prefixIcon: Icon(
                            Icons.text_fields,
                            color: AppColors.primary.withOpacity(0.7),
                          ),
                          suffixIcon: titleLength > 0
                              ? Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Text(
                                    '$titleLength/$_maxTitleLength',
                                    style: TextStyle(
                                      color: titleLength > _maxTitleLength
                                          ? AppColors.error
                                          : AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                )
                              : null,
                          filled: true,
                          fillColor: AppColors.surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: AppColors.border,
                              width: 1.5,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: AppColors.border,
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: AppColors.primary,
                              width: 2,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: AppColors.error,
                              width: 1.5,
                            ),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: AppColors.error,
                              width: 2,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return AppStrings.emptyTitle;
                          }
                          if (value.length > _maxTitleLength) {
                            return 'Title must be less than $_maxTitleLength characters';
                          }
                          return null;
                        },
                        textCapitalization: TextCapitalization.sentences,
                        maxLength: _maxTitleLength,
                        buildCounter: (context, {required currentLength, required isFocused, maxLength}) => null,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                        onFieldSubmitted: (_) {
                          _contentFocusNode.requestFocus();
                        },
                      ),
                      const SizedBox(height: 32),
                      // Content Section
                      Row(
                        children: [
                          Icon(
                            Icons.description,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            AppStrings.noteContent,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _contentController,
                        focusNode: _contentFocusNode,
                        decoration: InputDecoration(
                          hintText: 'Start writing your note...\n\nYou can write as much as you want here. Express your thoughts, ideas, or anything important to remember.',
                          hintStyle: TextStyle(
                            color: AppColors.textSecondary.withOpacity(0.6),
                            height: 1.5,
                          ),
                          filled: true,
                          fillColor: AppColors.surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: AppColors.border,
                              width: 1.5,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: AppColors.border,
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: AppColors.primary,
                              width: 2,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: AppColors.error,
                              width: 1.5,
                            ),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: AppColors.error,
                              width: 2,
                            ),
                          ),
                          contentPadding: const EdgeInsets.all(20),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return AppStrings.emptyContent;
                          }
                          if (value.length > _maxContentLength) {
                            return 'Content must be less than $_maxContentLength characters';
                          }
                          return null;
                        },
                        maxLines: null,
                        minLines: 15,
                        maxLength: _maxContentLength,
                        buildCounter: (context, {required currentLength, required isFocused, maxLength}) => null,
                        textCapitalization: TextCapitalization.sentences,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.6,
                        ),
                        textInputAction: TextInputAction.newline,
                      ),
                      // Character count for content
                      if (contentLength > 0) ...[
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            '$contentLength / $_maxContentLength characters',
                            style: TextStyle(
                              color: contentLength > _maxContentLength
                                  ? AppColors.error
                                  : AppColors.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      // Info Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.primary.withOpacity(0.2),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: AppColors.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Tip: Use a clear title and detailed content to make your notes easy to find and understand.',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

