import 'package:flutter/material.dart';
import 'data/local/db_helper.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  TextEditingController titleController = TextEditingController();
  TextEditingController descController = TextEditingController();
  List<Map<String, dynamic>> allNotes = [];
  DBHelper? dbRef;
  int? selectedSno;

  @override
  void initState() {
    super.initState();
    dbRef = DBHelper.getInstance;
    getNotes();
  }

  Future<void> getNotes() async {
    final notes = await dbRef!.getAllNotes();
    setState(() {
      allNotes = notes;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Center(
          child: Text(
            'Notes',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),
        ),
        backgroundColor: Colors.blueAccent,
      ),

      body: allNotes.isNotEmpty
          ? ListView.builder(
              itemCount: allNotes.length,
              itemBuilder: (_, index) {
                return ListTile(
                  leading: Container(
                    color: Colors.black45,
                      child: Text('${allNotes[index][DBHelper.COLUMN_NOTE_SNO]}')),
                  title: Text(allNotes[index][DBHelper.COLUMN_NOTE_TITLE], style: TextStyle(fontSize: 20),),
                  subtitle: Text(allNotes[index][DBHelper.COLUMN_NOTE_DESC],style: TextStyle(fontSize: 15),),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      InkWell(
                        onTap: () {
                          titleController.text = allNotes[index][DBHelper.COLUMN_NOTE_TITLE];
                          descController.text = allNotes[index][DBHelper.COLUMN_NOTE_DESC];
                          selectedSno = allNotes[index][DBHelper.COLUMN_NOTE_SNO];

                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            builder: (context) {
                              return Padding(
                                padding: EdgeInsets.only(
                                  bottom: MediaQuery.of(context).viewInsets.bottom,
                                ),
                                child: getBottomSheetWidget(isUpdate: true),
                              );
                            },
                          );
                        },
                        child: Icon(Icons.edit),
                      ),
                      SizedBox(width: 8),
                      InkWell(
                        onTap: () async {
                          bool check = await dbRef!.deleteNote(
                            sno: allNotes[index][DBHelper.COLUMN_NOTE_SNO],
                          );
                          if (check) getNotes();
                        },
                        child: Icon(Icons.delete, color: Colors.red),
                      ),
                    ],
                  ),


                );
              },
            )
          : Center(child: Text('No notes yet!!',style: TextStyle(fontSize: 25,fontWeight: FontWeight.bold,color:Colors.pinkAccent),)),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          /* bool check = await dbRef!.addNote(mTitle: 'Daily work ', mDesc: 'My name is aditya mulik.');
       if(check){
         getNotes();    //call the notes after clicking

       }*/
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (context) {
              return getBottomSheetWidget();
            },
          );
        },
        child: Icon(Icons.add),
      ),
    );
  }

  Widget getBottomSheetWidget({bool isUpdate = false}) {
    return Container(
      padding: EdgeInsets.all(11),
      width: double.infinity,
      child: Column(
        children: [
          Text(
            isUpdate ? 'Upadate Note' : 'Add Note',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 11),
          TextField(
            controller: titleController,
            decoration: InputDecoration(
              hintText: "Enter Title Here ",
              label: Text('Title*'),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),

              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
          ),
          SizedBox(height: 11),
          TextField(
            controller: descController,
            maxLines: 5,

            decoration: InputDecoration(
              hintText: "Enter Description ",
              label: Text('Desc*'),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
          ),
          SizedBox(height: 15,),
          Row(
            children: [
              Padding(padding: EdgeInsets.all(12)),
              Expanded(

                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                      side: BorderSide(width: 1),
                    ),
                  ),
                  onPressed: () async {
                    String title = titleController.text.trim();
                    String desc = descController.text.trim();

                    if (title.isNotEmpty && desc.isNotEmpty) {
                      bool check = isUpdate
                          ? await dbRef!.updateNote(
                              title: title,
                              desc: desc,
                              sno: selectedSno!,
                            )
                          : await dbRef!.addNote(mTitle: title, mDesc: desc);

                      if (check) {
                        getNotes();
                        Navigator.pop(context);
                      }
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Please fill all the required fields"),
                        ),
                      );
                    }

                    titleController.clear();
                    descController.clear();
                  },
                  child: Text(isUpdate ? 'Update Note' : "Add Note"),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                      side: BorderSide(width: 1),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text("Cancel"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/*  //using bottom class for more feature

class BottomSheetView extends StatefulWidget{
  final TextEditingController titleController;
  final TextEditingController descController;
  final DBHelper dbRef;
  final Function onNoteAdded;

  const BottomSheetView({
    super.key,
    required this.titleController,
    required this.descController,
    required this.dbRef,
    required this.onNoteAdded,
})

  @override
  State<StatefulWidget> createState() => _BottomSheetViewState();
  }


class _BottomSheetViewState extends State<BottomSheetView>{
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(11),
      width: double.infinity,
      child: Column(
        children: [
          Text(
            'Add Note',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 11),
          TextField(
            controller: titleController,
            decoration: InputDecoration(
              hintText: "Enter Title Here ",
              label: Text('Title*'),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
          ),
          SizedBox(height: 11),
          TextField(
            controller: descController,
            maxLines: 5,

            decoration: InputDecoration(
              hintText: "Enter Description ",
              label: Text('Desc*'),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                      side: BorderSide(width: 1),
                    ),
                  ),
                  onPressed: () async {
                    var Title = titleController.text;
                    var Desc = descController.text;

                    if (Title.isNotEmpty && Desc.isNotEmpty) {
                      bool check = await dbRef!.addNote(
                        mTitle: Title,
                        mDesc: Desc,
                      );
                      if (check) {
                        getNotes();
                      }

                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content : Text("please fill all the required blanks ") ));
                      setState(() {});
                    }
                    titleController.clear();

                    descController.clear();
                    Navigator.pop(context);

                  },

                  child: Text("Add Note"),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                      side: BorderSide(width: 1),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text("Cancel"),
                ),
              ),

            ],
          ),
        ],
      ),
    );

 }
} */
