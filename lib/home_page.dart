import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomePage extends StatelessWidget {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  void addData() {
    db.collection("database").add({
      "name": "Flutter User",
      "email": "flutter@test.com"
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Firestore Demo")),
      floatingActionButton: FloatingActionButton(
        onPressed: addData,
        child: Icon(Icons.add),
      ),
        body: StreamBuilder<QuerySnapshot>(
          stream: db.collection("database").snapshots(),
          builder: (context, snapshot) {

            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Center(child: Text("No Data Found"));
            }

            var docs = snapshot.data!.docs;

            return ListView.builder(
              itemCount: docs.length,
              itemBuilder: (context, index) {

                var data = docs[index].data() as Map<String, dynamic>;

                return ListTile(
                  title: Text(data["name"] ?? ""),
                  subtitle: Text(data["email"] ?? ""),
                );
              },
            );
          },
        ),
    );
  }
}