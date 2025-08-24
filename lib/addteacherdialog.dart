
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AddTeacherDialog extends StatefulWidget {
  const AddTeacherDialog({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _AddTeacherDialogState createState() => _AddTeacherDialogState();
}

class _AddTeacherDialogState extends State<AddTeacherDialog> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Teacher'),
      content: 
      Form(
        key: formKey,
        child: 
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
                        controller: phoneController,
                        decoration: const InputDecoration(labelText: 'Enter Name'),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Please Enter Name';
                          }
                          return null;
                        },
                      ),
         TextFormField(
                        controller: phoneController,
                        decoration: const InputDecoration(labelText: 'Enter Email'),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Please enter an email';
                          }
                          return null;
                        },
                      ),
           TextFormField(
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        controller: phoneController,
                        decoration: const InputDecoration(labelText: 'Enter Phone Number'),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Please Phone Number';
                          }
                          return null;
                        },
                      ),
        ],
      ),),
      actions: [
        TextButton(
          child: const Text('Cancel'),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
       ElevatedButton(
                    onPressed: () {
                      if (formKey.currentState!.validate()) {
                    

                        Navigator.pop(context);
                      }
                    },
                    child: const Text('Add'),
                  ),
      ],

    );
  }
}