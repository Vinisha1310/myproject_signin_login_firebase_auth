import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/personal_data.dart';
import '../services/firestore_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final User? _user = FirebaseAuth.instance.currentUser;

  void _logout() async {
    await FirebaseAuth.instance.signOut();
  }

  void _showDataDialog({PersonalData? data}) {
    final formKey = GlobalKey<FormState>();
    final usernameController = TextEditingController(text: data?.username ?? '');
    final phoneController = TextEditingController(text: data?.phoneNumber ?? '');
    final emailController = TextEditingController(text: data?.email ?? '');
    final imageUrlController = TextEditingController(text: data?.imageUrl ?? '');
    bool isLoading = false;

    String? validateUsername(String? value) {
      if (value == null || value.isEmpty) return 'Username is required';
      final regex = RegExp(r'^[a-zA-Z]+$');
      if (!regex.hasMatch(value)) return 'Username must contain only alphabetic characters';
      return null;
    }

    String? validatePhone(String? value) {
      if (value == null || value.isEmpty) return 'Phone number is required';
      final regex = RegExp(r'^\d{10}$');
      if (!regex.hasMatch(value)) return 'Phone number must be exactly 10 digits';
      return null;
    }

    String? validateEmail(String? value) {
      if (value == null || value.isEmpty) return 'Email is required';
      final email = value.toLowerCase();
      final emailRegex = RegExp(r'^[a-z0-9.]+@gmail\.com$');
      if (!emailRegex.hasMatch(email)) {
        return 'Email must be lowercase, contain only letters, numbers, periods, and end with @gmail.com';
      }
      return null;
    }

    Future<void> save() async {
      if (!formKey.currentState!.validate()) return;
      setState(() => isLoading = true);
      try {
        final newData = PersonalData(
          id: data?.id ?? '',
          username: usernameController.text,
          phoneNumber: phoneController.text,
          email: emailController.text.toLowerCase(),
          imageUrl: imageUrlController.text,
        );
        if (data == null) {
          await _firestoreService.addPersonalData(newData);
        } else {
          await _firestoreService.updatePersonalData(data.id, newData);
        }
        Navigator.of(context).pop();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      } finally {
        setState(() => isLoading = false);
      }
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(data == null ? 'Add Data' : 'Edit Data'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: usernameController,
                  decoration: const InputDecoration(labelText: 'Username'),
                  validator: validateUsername,
                ),
                TextFormField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                  keyboardType: TextInputType.number,
                  validator: validatePhone,
                ),
                TextFormField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                  validator: validateEmail,
                  onChanged: (value) => emailController.text = value.toLowerCase(),
                ),
                TextFormField(
                  controller: imageUrlController,
                  decoration: const InputDecoration(labelText: 'Image URL'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
          isLoading
              ? const CircularProgressIndicator()
              : ElevatedButton(onPressed: save, child: const Text('Save')),
        ],
      ),
    );
  }

  void _deleteData(String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this entry?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              try {
                await _firestoreService.deletePersonalData(id);
                Navigator.of(context).pop();
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text('User ID: ${_user?.uid ?? 'N/A'}'),
          ),
          Expanded(
            child: StreamBuilder<List<PersonalData>>(
              stream: _firestoreService.getPersonalData(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final data = snapshot.data ?? [];
                return ListView.builder(
                  itemCount: data.length,
                  itemBuilder: (context, index) {
                    final item = data[index];
                    return Card(
                      child: ListTile(
                        leading: item.imageUrl.isNotEmpty
                            ? Image.network(item.imageUrl, width: 50, height: 50, fit: BoxFit.cover)
                            : const Icon(Icons.person),
                        title: Text(item.username),
                        subtitle: Text('${item.phoneNumber}\n${item.email}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => _showDataDialog(data: item),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => _deleteData(item.id),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showDataDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}