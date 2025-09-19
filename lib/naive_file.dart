import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

class UserScreen extends StatefulWidget {
  @override
  _UserScreenState createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  final dio = Dio();
  final String base =
      "https://68ccdbc7da4697a7f303c53a.mockapi.io/instant_flutter";
  List users = [];
  bool loading = false;

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    setState(() => loading = true);
    try {
      final res = await dio.get('$base/users');
      setState(() => users = res.data);
    } catch (e) {
      print("Error fetchUsers: $e");
    }
    setState(() => loading = false);
  }

  Future<void> createUser(
    String name,
    int age,
    String email,
    String password,
  ) async {
    try {
      await dio.post(
        '$base/users',
        data: {
          'name': name,
          'age': age,
          'email': email,
          'password': password,
          'createdAt': DateTime.now().toIso8601String(),
        },
      );
      fetchUsers();
    } catch (e) {
      print("Error createUser: $e");
    }
  }

  Future<void> updateUser(
    String id,
    String name,
    int age,
    String email,
    String password,
  ) async {
    try {
      await dio.put(
        '$base/users/$id',
        data: {'name': name, 'age': age, 'email': email, 'password': password},
      );
      fetchUsers();
    } catch (e) {
      print("Error updateUser: $e");
    }
  }

  Future<void> deleteUser(String id) async {
    try {
      await dio.delete('$base/users/$id');
      fetchUsers();
    } catch (e) {
      print("Error deleteUser: $e");
    }
  }

  void openForm({Map? user}) {
    final nameCtrl = TextEditingController(text: user?['name'] ?? "");
    final ageCtrl = TextEditingController(text: user?['age']?.toString() ?? "");
    final emailCtrl = TextEditingController(text: user?['email'] ?? "");
    final passCtrl = TextEditingController(text: user?['password'] ?? "");

    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: Text(user == null ? "Add User" : "Edit User"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(labelText: "Name"),
                  ),
                  TextField(
                    controller: ageCtrl,
                    decoration: InputDecoration(labelText: "Age"),
                    keyboardType: TextInputType.number,
                  ),
                  TextField(
                    controller: emailCtrl,
                    decoration: InputDecoration(labelText: "Email"),
                  ),
                  TextField(
                    controller: passCtrl,
                    decoration: InputDecoration(labelText: "Password"),
                    obscureText: true,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Cancel"),
              ),
              ElevatedButton(
                child: Text("Save"),
                onPressed: () async {
                  final name = nameCtrl.text.trim();
                  final email = emailCtrl.text.trim();
                  final pass = passCtrl.text.trim();
                  final age = int.tryParse(ageCtrl.text.trim()) ?? 0;

                  Navigator.pop(context);
                  if (user == null) {
                    await createUser(name, age, email, pass);
                  } else {
                    await updateUser(
                      user['id'].toString(),
                      name,
                      age,
                      email,
                      pass,
                    );
                  }
                },
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Users (MockAPI)")),
      body:
          loading
              ? Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                onRefresh: fetchUsers,
                child: ListView.builder(
                  itemCount: users.length,
                  itemBuilder: (_, i) {
                    final u = users[i];
                    return ListTile(
                      title: Text("${u['name']} (Age: ${u['age']})"),
                      subtitle: Text(
                        "Email: ${u['email']}\nPassword: ${u['password']}",
                      ),
                      isThreeLine: true,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.edit),
                            onPressed: () => openForm(user: u),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete),
                            onPressed: () => deleteUser(u['id'].toString()),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openForm(),
        child: Icon(Icons.add),
      ),
    );
  }
}
