import 'package:flutter/material.dart';

import 'imports.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  // Create the controllers
  TextEditingController nameController = TextEditingController();
  TextEditingController bioController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController emailController = TextEditingController();

  // copies of the skill lists, so Cancel can throw the changes away
  List<String> offered = [];
  List<String> wanted = [];

  @override
  void initState() {
    super.initState();
    nameController.text = currentUser.name;
    bioController.text = currentUser.bio;
    phoneController.text = currentUser.phone;
    emailController.text = currentUser.email;
    offered = List<String>.from(currentUser.offered);
    wanted = List<String>.from(currentUser.wanted);
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> saveProfile() async {
    String email = emailController.text.trim();

    if (!email.contains('@') || !email.contains('.')) {
      showMessage('Please enter a valid email.');
      return;
    }

    // another account must not use the same email
    bool taken = await DatabaseHelper().emailExists(
      email,
      exceptUserId: currentUser.id,
    );
    if (!mounted) return;
    if (taken) {
      showMessage('This email is already registered.');
      return;
    }

    String name = nameController.text.trim();
    if (name.isNotEmpty) {
      currentUser.name = name;
    }
    currentUser.bio = bioController.text.trim();
    currentUser.phone = phoneController.text.trim();
    currentUser.email = email;
    currentUser.offered = offered;
    currentUser.wanted = wanted;

    // save the changes in the database
    await DatabaseHelper().updateProfile(currentUser);

    if (!mounted) return;

    Navigator.pop(context);
  }

  // shows a small dialog to type a new skill
  void addSkill(List<String> skills) {
    TextEditingController skillController = TextEditingController();

    showDialog(
      context: context,

      builder: (context) => AlertDialog(
        title: const Text('Add a skill'),

        content: TextField(
          controller: skillController,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Skill name'),
        ),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),

          TextButton(
            onPressed: () {
              String value = skillController.text.trim();
              if (value.isNotEmpty && !skills.contains(value)) {
                setState(() {
                  skills.add(value);
                });
              }
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  // a title, the removable chips of the skills, and a "+ Add" chip at the end
  Widget editableSkills(String title, List<String> skills) {
    List<Widget> chips = skills.map<Widget>((skill) {
      return InputChip(
        label: Text(skill, style: const TextStyle(fontSize: fsMedium)),
        backgroundColor: chipGrey,
        deleteIconColor: Colors.black54,
        onDeleted: () {
          setState(() {
            skills.remove(skill);
          });
        },
      );
    }).toList();

    chips.add(
      ActionChip(
        label: const Text('+ Add', style: TextStyle(fontSize: fsMedium)),
        backgroundColor: chipGrey,
        onPressed: () {
          addSkill(skills);
        },
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: fsMedium,
            fontWeight: FontWeight.w600,
            color: mutedText,
          ),
        ),

        const SizedBox(height: 8),

        Wrap(spacing: 8, runSpacing: 8, children: chips),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // no back arrow in the wireframe: the user leaves with Save or Cancel
      appBar: AppBar(
        title: const Text('Edit Profile'),
        automaticallyImplyLeading: false,
      ),

      body: ResponsiveBody(
        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      FieldLabel('Name', 'Your name', controller: nameController),

                      FieldLabel(
                        'Bio',
                        'Short intro about you',
                        maxLines: 4,
                        controller: bioController,
                      ),

                      FieldLabel(
                        'Phone',
                        '+974 0000 0000',
                        keyboardType: TextInputType.phone,
                        controller: phoneController,
                      ),

                      FieldLabel(
                        'Email',
                        'you@email.com',
                        keyboardType: TextInputType.emailAddress,
                        controller: emailController,
                      ),

                      editableSkills('Skills I offer', offered),

                      const SizedBox(height: 16),

                      editableSkills('Skills I want', wanted),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: saveProfile,
                      child: const Text('Save'),
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text('Cancel'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    bioController.dispose();
    phoneController.dispose();
    emailController.dispose();
    super.dispose();
  }
}
