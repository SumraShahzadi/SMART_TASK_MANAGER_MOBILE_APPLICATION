import '../database/database_helper.dart';
import '../models/note_model.dart';

abstract class NoteRepository {
  Future<int> addNote(Note note);
  Future<List<Note>> fetchNotes(int userId);
  Future<int> modifyNote(Note note);
  Future<int> removeNote(int id);
  Future<List<Note>> queryNotes(int userId, String query);
}

class SqliteNoteRepository implements NoteRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  @override
  Future<int> addNote(Note note) => _dbHelper.insertNote(note);

  @override
  Future<List<Note>> fetchNotes(int userId) => _dbHelper.getNotes(userId);

  @override
  Future<int> modifyNote(Note note) => _dbHelper.updateNote(note);

  @override
  Future<int> removeNote(int id) => _dbHelper.deleteNote(id);

  @override
  Future<List<Note>> queryNotes(int userId, String query) => _dbHelper.searchNotes(userId, query);
}
