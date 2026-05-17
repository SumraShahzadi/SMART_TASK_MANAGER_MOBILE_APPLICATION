import 'package:flutter/material.dart';
import '../models/note_model.dart';
import '../repositories/note_repository.dart';

class NoteProvider extends ChangeNotifier {
  final NoteRepository noteRepository;
  List<Note> _notes = [];
  bool _isLoading = false;

  List<Note> get notes => _notes;
  bool get isLoading => _isLoading;

  NoteProvider({required this.noteRepository});

  Future<void> loadNotes(int userId) async {
    _isLoading = true;
    notifyListeners();

    _notes = await noteRepository.fetchNotes(userId);

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addNote(Note note, int userId) async {
    final result = await noteRepository.addNote(note);

    if (result > 0) {
      await loadNotes(userId);
      return true;
    }
    return false;
  }

  Future<bool> updateNote(Note note, int userId) async {
    final result = await noteRepository.modifyNote(note);

    if (result > 0) {
      await loadNotes(userId);
      return true;
    }
    return false;
  }

  Future<bool> deleteNote(int noteId, int userId) async {
    final result = await noteRepository.removeNote(noteId);

    if (result > 0) {
      await loadNotes(userId);
      return true;
    }
    return false;
  }

  Future<void> searchNotes(int userId, String query) async {
    if (query.trim().isEmpty) {
      await loadNotes(userId);
      return;
    }

    _isLoading = true;
    notifyListeners();

    _notes = await noteRepository.queryNotes(userId, query);

    _isLoading = false;
    notifyListeners();
  }
}
