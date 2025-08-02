import 'package:flutter/material.dart';
import 'package:formapp/pages/drawer_widget.dart';

class RichForm extends StatefulWidget {
  const RichForm({Key? key}) : super(key: key);

  @override
  _RichFormState createState() => _RichFormState();
}

class _RichFormState extends State<RichForm> {
  final _formKeyStep1 = GlobalKey<FormState>();
  final _formKeyStep2 = GlobalKey<FormState>();
  //step 1 feilds
  String? _fullName;
  String? _email;
  String? _password;
  DateTime? _selectedDate;
  // step 2 fields
  String? _favoriteColor;
  bool _acceptTerms = false;
  String _gender = 'male';
  double _satisfaction = 5.0;
  int _currentStep = 0;

  void _next() {
    if (_currentStep == 0) {
      if (_formKeyStep1.currentState!.validate()) {
        _formKeyStep1.currentState!.save();
        setState(() {
          _currentStep = 1;
        });
      }
    } else if (_currentStep == 1) {
      if (_formKeyStep2.currentState!.validate()) {
        // Submit the form or navigate to another page
        if (_acceptTerms) {
          _formKeyStep2.currentState!.save();
          // Here you can handle the form submission
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Form submitted successfully!')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('You must accept the terms and conditions')),
          );
        }
      }
    }
  }

  void _back() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }

  void submit() {
    final summary =
        '''
Nom complet: $_fullName
Email: $_email
Mot de passe: $_password
Date de naissance: ${_selectedDate?.toLocal().toIso8601String() ?? 'Not selected'}
Couleur préférée: $_favoriteColor
Accepter les termes: $_acceptTerms
''';
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Résumé de la soumission'),
          content: SingleChildScrollView(child: Text(summary)),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Fermer'),
            ),
          ],
        );
      },
    );
  }

  void _resetForm() {
    _formKeyStep1.currentState?.reset();
    _formKeyStep2.currentState?.reset();
    setState(() {
      _currentStep = 0;
      _fullName = null;
      _email = null;
      _password = null;
      _selectedDate = null;
      _favoriteColor = null;
      _acceptTerms = false;
      _gender = 'male';
      _satisfaction = 5.0;
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial =
        _selectedDate ?? DateTime(now.year - 20, now.month, now.day);
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (pickedDate != null && pickedDate != _selectedDate) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  Widget _step1() {
    return Form(
      key: _formKeyStep1,
      child: Column(
        children: [
          TextFormField(
            decoration: const InputDecoration(labelText: 'Full Name'),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your full name';
              }
              return null;
            },
            onSaved: (value) => _fullName = value,
          ),
          TextFormField(
            decoration: const InputDecoration(labelText: 'Email'),
            validator: (value) {
              if (value == null || value.isEmpty || !value.contains('@')) {
                return 'Please enter a valid email';
              }
              return null;
            },
            onSaved: (value) => _email = value,
          ),
          TextFormField(
            decoration: const InputDecoration(labelText: 'Password'),
            obscureText: true,
            validator: (value) {
              if (value == null || value.isEmpty || value.length < 6) {
                return 'Password must be at least 6 characters';
              }
              return null;
            },
            onSaved: (value) => _password = value,
          ),
          ListTile(
            title: const Text('Date of Birth'),
            subtitle: Text(
              _selectedDate != null
                  ? '${_selectedDate!.toLocal()}'.split(' ')[0]
                  : 'Not selected',
            ),
            trailing: IconButton(
              icon: const Icon(Icons.calendar_today),
              onPressed: _pickDate,
            ),
          ),
        ],
      ),
    );
  }

  Widget _step2() {
    return Form(
      key: _formKeyStep2,
      child: Column(
        children: [
          DropdownButtonFormField<String>(
            decoration: const InputDecoration(labelText: 'Favorite Color'),
            value: _favoriteColor,
            items: ['Red', 'Green', 'Blue', 'Yellow']
                .map(
                  (color) => DropdownMenuItem(value: color, child: Text(color)),
                )
                .toList(),
            onChanged: (value) => setState(() {
              _favoriteColor = value;
            }),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please select a color';
              }
              return null;
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Accept Terms and Conditions'),
              Checkbox(
                value: _acceptTerms,
                onChanged: (value) {
                  setState(() {
                    _acceptTerms = value ?? false;
                  });
                },
              ),
            ],
          ),
          ListTile(
            title: const Text('Gender'),
            subtitle: Text(_gender),
            trailing: DropdownButton<String>(
              value: _gender,
              items: ['male', 'female']
                  .map(
                    (gender) =>
                        DropdownMenuItem(value: gender, child: Text(gender)),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _gender = value ?? 'male';
                });
              },
            ),
          ),
          const SizedBox(height: 16),
          const Text('Satisfaction Level 0-5'),
          Slider(
            value: _satisfaction,
            min: 0,
            max: 5,
            divisions: 5,
            label: _satisfaction.toString(),
            onChanged: (value) {
              setState(() {
                _satisfaction = value;
              });
            },
          ),
          Text('Satisfaction: ${_satisfaction.toStringAsFixed(1)}'),
          const SizedBox(height: 16),
          CheckboxListTile(
            title: const Text('I agree to the terms and conditions'),
            value: _acceptTerms,
            onChanged: (value) {
              setState(() {
                _acceptTerms = value ?? false;
              });
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rich Form'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _resetForm),
        ],
      ),
      drawer: const DrawerWidget(),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _currentStep == 0 ? 'Step 1' : 'Step 2',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _currentStep == 0 ? _step1() : _step2(),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(onPressed: _back, child: const Text('Back')),
                ElevatedButton(onPressed: _next, child: const Text('Next')),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: submit, child: const Text('Submit')),
          ],
        ),
      ),
    );
  }
}
