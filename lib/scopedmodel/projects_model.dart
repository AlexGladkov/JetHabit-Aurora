import 'package:scoped_model/scoped_model.dart';
import 'package:uuid/uuid.dart';
import '../db/db_provider.dart';
import '../model/project_model.dart';

class ProjectsScopedModel extends Model {
  final DbProvider _db;
  final _uuid = const Uuid();

  ProjectsScopedModel(this._db);

  List<ProjectModel> _projects = [];
  bool _isLoading = false;

  List<ProjectModel> get projects => _projects;
  bool get isLoading => _isLoading;

  Future<void> loadProjects() async {
    _isLoading = true;
    notifyListeners();

    final db = await _db.database;
    final rows = await db.query('ProjectEntity', orderBy: 'title ASC');
    _projects = rows.map(ProjectModel.fromMap).toList();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> createProject(String title, String colorHex) async {
    final db = await _db.database;
    final project = ProjectModel(
      id: _uuid.v4(),
      title: title,
      colorHex: colorHex,
    );
    await db.insert('ProjectEntity', project.toMap());
    await loadProjects();
  }

  Future<void> updateProject(ProjectModel project) async {
    final db = await _db.database;
    await db.update(
      'ProjectEntity',
      project.toMap(),
      where: 'id = ?',
      whereArgs: [project.id],
    );
    await loadProjects();
  }

  Future<void> deleteProject(String id) async {
    final db = await _db.database;
    await db.delete('ProjectEntity', where: 'id = ?', whereArgs: [id]);
    await loadProjects();
  }
}
