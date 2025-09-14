import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crud_firebase_flutter/firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  //firestore
  final FirestoreServices firestoreServices = FirestoreServices();

  //text controller
  final TextEditingController textController = TextEditingController();

  // open a dialog box to add a note
  void openNoteBox({String? docId})
  {
    showDialog(context: context, builder: (context) => AlertDialog(
      //text user input
      content: TextField(
        controller: textController,
      ),
      actions: [
        //button to save
        ElevatedButton(onPressed: () {
          //add a new note
          if(docId == null){
            firestoreServices.addNote(textController.text);
          }
          else{
            firestoreServices.updateNote(docId, textController.text);
          }

          //clear the box
          textController.clear();

          //close the dialog box
          Navigator.pop(context);
        }, child: Text("Add"))
      ],
    ),);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Notes"),),
      floatingActionButton: FloatingActionButton(onPressed: openNoteBox,
        child: Icon(Icons.add),),
      body: StreamBuilder(stream: firestoreServices.getNotesStream(), builder: (context, snapshot) {
        //if we have data, get all docs
        if(snapshot.hasData){
          List notesList = snapshot.data!.docs;

          return ListView.builder(
            itemCount: notesList.length,
            itemBuilder: (context, index) {
            DocumentSnapshot document = notesList[index];
            String docId = document.id;
            Map<String, dynamic> data = document.data() as Map<String, dynamic>;
            String noteText = data['note'];
            return ListTile(
              title: Text(noteText),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                      onPressed: () => openNoteBox(docId: docId),
                      icon: const Icon(Icons.settings)),
                  IconButton(
                      onPressed: () => firestoreServices.deleteNote(docId),
                      icon: const Icon(Icons.delete)),
                ],
              ),
            );
          },);
        }
        else{
          return const Text("No notes found...");
        }
      },),
    );
  }
}
