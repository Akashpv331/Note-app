import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:note_app/service/database_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';


class Home extends StatefulWidget {
   final Function(bool) onThemeChanged;
  
  const Home({super.key,required this.onThemeChanged});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  bool isDarkMode=false;

  Future<void> _loadThemePreference()async{
SharedPreferences pre= await SharedPreferences.getInstance();

setState(() {
     isDarkMode=pre.getBool("isDark")??false;
});


  }


void _toggleTheme(bool value){

setState(() {
 isDarkMode=value;
 widget.onThemeChanged(isDarkMode);
});}


  List<Map<String, dynamic>> allnote = [];
  bool isloadingNote = true;
  TextEditingController _notetitlecontroller = TextEditingController();
  TextEditingController _notedescriptioncontroller = TextEditingController();
  void reloadnote() async {
    final note = await QuaryHelper.getAllNote();
    setState(() {
      allnote = note;
      isloadingNote = false;
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    reloadnote();
    _loadThemePreference();
  }

  Future<void> addNote() async {
    await QuaryHelper.createNote(
        _notetitlecontroller.text, _notedescriptioncontroller.text);
    reloadnote();
  }

  Future<void> updateNote(int id) async {
    await QuaryHelper.updateNote(
        id, _notetitlecontroller.text, _notedescriptioncontroller.text);
    reloadnote();
  }

  void deletnote(int id) async {
    await QuaryHelper.deletNote(id);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("note has been deleted")));
    reloadnote();
  }

  





void deleteAllNotes() async {
  try {
    final noteCount = await QuaryHelper.getcount();
    if (noteCount > 0) {
      await QuaryHelper.deletAllNote(); // Ensure this method exists and works
      reloadnote(); // Refresh the UI
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("All notes deleted")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No notes to delete")),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Error deleting notes: $e")),
    );
  }
}

  void bottomSheetContent([int? id]) async {
    if (id != null) {
      final currentNote = allnote.firstWhere(
        (element) => element["id"] == id,
      );
      _notetitlecontroller.text = currentNote["title"];
      _notedescriptioncontroller.text = currentNote["description"];
    }
    showModalBottomSheet(
        isScrollControlled: true,
        context: context,
        builder: (_) => Container(
              padding: EdgeInsets.only(
                  top: 15,
                  left: 15,
                  right: 15,
                  bottom: MediaQuery.of(context).viewInsets.bottom),
              child: SafeArea(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: _notetitlecontroller,
                        decoration: InputDecoration(
                            border: OutlineInputBorder(),
                            hintText: "note title"),
                      ),
                      TextField(
                        controller: _notedescriptioncontroller,
                        decoration: InputDecoration(
                            border: OutlineInputBorder(),
                            hintText: "note description"),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      OutlinedButton(
                          onPressed: () async {
                            if (id == null) {
                              await addNote();
                            }
                            if (id != null) {
                              await updateNote(id);
                            }
                            _notedescriptioncontroller.clear();
                            _notedescriptioncontroller.clear();
                            Navigator.of(context).pop();
                          },
                          child: Text(id == null ? "Add" : "Update"))
                    ],
                  ),
                ),
              ),
            ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Note App",style: GoogleFonts.indieFlower(),),
        actions: [
          IconButton(
              onPressed: () {
                deleteAllNotes();
              },
              icon: Icon(Icons.delete_forever)),
              Transform.scale(scale: 0.7,
                child: Switch(value: isDarkMode, onChanged: (value){
                  _toggleTheme(value);
                }),
              )
        ],
      ),
      body: SafeArea(
          child: isloadingNote
              ? Center(
                  child: CircularProgressIndicator(),
                )
              : ListView.builder(
                  itemCount: allnote.length,
                  itemBuilder: (context, index) => Card(
                        child: ListTile(
                          title: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(allnote[index]["title"]),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                        onPressed: () {
                                          bottomSheetContent(
                                              allnote[index]["id"]);
                                        },
                                        icon: Icon(Icons.edit)),
                                    IconButton(
                                        onPressed: () {
                                          deletnote(allnote[index]["id"]);
                                        },
                                        icon: Icon(Icons.delete))
                                  ],
                                )
                              ],
                            ),
                          ),
                          subtitle: Text(allnote[index]["description"]),
                        ),
                      ))),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          bottomSheetContent(null);
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
