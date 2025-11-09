import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';

class DBHelper {

  //private constructor
  DBHelper._();

  //singleton instance
  static final DBHelper getInstance = DBHelper._();
  static final String TABLE_NOTE = "note";
  static final String COLUMN_NOTE_SNO = "sno";
  static final String COLUMN_NOTE_TITLE = "title";
  static final String COLUMN_NOTE_DESC = "desc";

  Database? myDB;

  //get database
  Future<Database> getDB() async {
    if (myDB != null) {
      return myDB!;
    } else {
      myDB = await openDB();
      return myDB!;
    }
  }

  //open database
  Future<Database> openDB() async {
    Directory appDir = await getApplicationDocumentsDirectory();
    String dbpath = join(appDir.path, 'roleDB.db');

    //open or create database
    return await openDatabase(
      dbpath,
      version: 1,
      onCreate: (Database db, int version) async {
        //create all table  your tables here .
        await db.execute(
          "CREATE TABLE $TABLE_NOTE("
              "$COLUMN_NOTE_SNO INTEGER PRIMARY KEY AUTOINCREMENT, "
              "$COLUMN_NOTE_TITLE TEXT, "
              "$COLUMN_NOTE_DESC TEXT"
              ")",
        );
      },
    );
  }

  //insert function
  Future<bool> addNote({required String mTitle, required String mDesc}) async {
    var db = await getDB();
    int rows = await db.insert(TABLE_NOTE, {
      COLUMN_NOTE_TITLE: mTitle,
      COLUMN_NOTE_DESC: mDesc,
    });
    print("Inserted rows : $rows");
    return rows > 0;
  }

  Future<List<Map<String, dynamic>>> getAllNotes() async {
    var db = await getDB();

    //select * from note

    List<Map<String, dynamic>> mdata = await db.query(TABLE_NOTE);
    print('fetched notes : $mdata');
    return mdata;
  }

  //update data
Future<bool> updateNote({
  required String title,
  required String desc,
  required int sno})
async{
  var db = await getDB();
  int rowsEffected= await db.update(TABLE_NOTE, {
     COLUMN_NOTE_TITLE: title,
   COLUMN_NOTE_DESC:desc,
     },
  where: '$COLUMN_NOTE_SNO=$sno');
  return rowsEffected>0;
}


//delete data
  Future<bool> deleteNote({required int sno}) async{
    var db = await getDB();
 int rowsEffected= await  db.delete(
     TABLE_NOTE,
     where: '$COLUMN_NOTE_SNO=?',
     whereArgs: ['$sno']);

 return rowsEffected>0;
  }



}


