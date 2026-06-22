import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_ucp/features/profile/domain/entities/profile_entity.dart';
import 'package:final_ucp/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:final_ucp/features/profile/presentation/bloc/profile_event.dart';
import 'package:final_ucp/features/profile/presentation/bloc/profile_state.dart';
import 'package:intl/intl.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _ageController = TextEditingController();
  final _dateOfBirthController = TextEditingController();
  DateTime? _selectedDateOfBirth;

  @override
  void initState() {
    super.initState();
    final state = context.read<ProfileBloc>().state;
    if (state is ProfileLoaded) {
      _fillForm(state.profile);
    } else if (state is ProfileUpdated) {
      _fillForm(state.profile);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _ageController.dispose();
    _dateOfBirthController.dispose();
    super.dispose();
  }

  void _fillForm(ProfileEntity profile) {
    _nameController.text = profile.name;
    _emailController.text = profile.email;
    _selectedDateOfBirth = profile.dateOfBirth;
    if (profile.dateOfBirth != null) {
      _dateOfBirthController.text = DateFormat(
        'dd MMM yyyy',
      ).format(profile.dateOfBirth!);
    }

    final age =
        profile.age ??
        (profile.dateOfBirth != null
            ? _calculateAge(profile.dateOfBirth!)
            : null);
    if (age != null) {
      _ageController.text = age.toString();
    }
  }

  int _calculateAge(DateTime dateOfBirth) {
    final today = DateTime.now();
    var age = today.year - dateOfBirth.year;
    final birthdayThisYear = DateTime(
      today.year,
      dateOfBirth.month,
      dateOfBirth.day,
    );
    if (today.isBefore(birthdayThisYear)) {
      age--;
    }
    return age;
  }

  Future<void> _pickDateOfBirth() async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDateOfBirth ?? DateTime(today.year - 20),
      firstDate: DateTime(today.year - 120),
      lastDate: today,
    );

    if (picked == null) return;

    setState(() {
      _selectedDateOfBirth = picked;
      _dateOfBirthController.text = DateFormat('dd MMM yyyy').format(picked);
      _ageController.text = _calculateAge(picked).toString();
    });
  }

  void _onSave() {
    if (_formKey.currentState?.validate() ?? false) {
      final dateOfBirth = _selectedDateOfBirth;
      if (dateOfBirth == null) return;

      context.read<ProfileBloc>().add(
        UpdateProfileRequested(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          age: int.parse(_ageController.text.trim()),
          dateOfBirth: dateOfBirth,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profil')),
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          } else if (state is ProfileUpdated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Profil berhasil diperbarui')),
            );
            Navigator.of(context).pop();
          }
        },
        builder: (context, state) {
          final isLoading = state is ProfileLoading;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Lengkap',
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nama wajib diisi';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Email wajib diisi';
                        }
                        if (!value.contains('@')) {
                          return 'Format email tidak valid';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _ageController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Usia',
                        prefixIcon: Icon(Icons.cake_outlined),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final age = int.tryParse(value?.trim() ?? '');
                        if (age == null) {
                          return 'Usia wajib diisi';
                        }
                        if (age < 1 || age > 120) {
                          return 'Usia harus antara 1 sampai 120 tahun';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _dateOfBirthController,
                      readOnly: true,
                      onTap: _pickDateOfBirth,
                      decoration: InputDecoration(
                        labelText: 'Tanggal Lahir',
                        prefixIcon: const Icon(Icons.calendar_today_outlined),
                        suffixIcon: IconButton(
                          onPressed: _pickDateOfBirth,
                          icon: const Icon(Icons.edit_calendar_outlined),
                        ),
                        border: const OutlineInputBorder(),
                      ),
                      validator: (_) {
                        if (_selectedDateOfBirth == null) {
                          return 'Tanggal lahir wajib diisi';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: isLoading ? null : _onSave,
                      child:
                          isLoading
                              ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                              : const Text('Simpan'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
