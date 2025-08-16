import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite/sqflite.dart';

class QuaryHelper {
  //create table
  static Future<void> createTable(sqflite.Database database) async {
    await database.execute("""
    CREATE TABLE note(
    id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
    title TEXT,
    description TEXT,
    time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
    )
    """);
  }

//create database
  static Future<sqflite.Database> db() async {
    return sqflite.openDatabase("note_database.db", version: 1,
        onCreate: (sqflite.Database database, int version) async {
      await createTable(database);
    });
  }

  //insert value in table
  static Future<int> createNote(String title, String? description,) async {
    final db = await QuaryHelper.db();
    final dataNote = {"title": title, "description": description};
    final id = await db.insert("note", dataNote,
        conflictAlgorithm: sqflite.ConflictAlgorithm.replace);
    return id;
  }

  // get all notes
  static Future<List<Map<String, dynamic>>> getAllNote() async {
    final db = await QuaryHelper.db();
    return db.query("note", orderBy: "id");
  }

  // get a single note
  static Future<List<Map<String, dynamic>>> getNote(int id) async {
    final db = await QuaryHelper.db();
    return db.query("note", where: "id = ?", whereArgs: [id], limit: 1);
  }

  //update
  static Future<int> updateNote(
      int id, String title, String description) async {
    final db = await QuaryHelper.db();
    final dataNote = {
      "title": title,
      "description": description,
      "time": DateTime.now().toString()
    };
    final result= await db.update("note", dataNote,where: "id = ?",whereArgs: [id]);
    return result;
  }

  //delet
   static Future<void> deletNote(int id)async{
    final db= await QuaryHelper.db();
    try{
    await db.delete("note",where: "id = ?",whereArgs: [id]);
    }
    catch(e){
     e.toString();
    }
   }
   //delet all note
   static Future<void> deletAllNote()async{
    final db= await QuaryHelper.db();
    try{
    await db.delete("note");
    }
    catch(e){
   print(e.toString());
    }
   }

  static Future<int> getcount() async {
  final db = await QuaryHelper.db(); 
  try {
    final result = await db.rawQuery("SELECT COUNT(*) as count FROM note");
    return Sqflite.firstIntValue(result) ?? 0;
  } catch (e) {
    print("Error in getcount(): $e");
    return 0;
  }
}


}
