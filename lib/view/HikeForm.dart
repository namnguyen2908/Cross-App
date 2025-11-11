import 'package:flutter/material.dart';
import '../model/Hike.dart';
import '../database/DatabaseHelper.dart';

class HikeForm extends StatefulWidget {
  final Hike? hike;
  final VoidCallback onSubmit;

  const HikeForm({Key? key, this.hike, required this.onSubmit})
      : super(key: key);

  @override
  State<HikeForm> createState() => _HikeFormState();
}

class _HikeFormState extends State<HikeForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _locationController;
  DateTime _selectedDate = DateTime.now();
  bool _parking = false;
  late TextEditingController _lengthController;
  String _difficulty = 'Easy';
  late TextEditingController _descriptionController;
  late TextEditingController _weatherController;
  late TextEditingController _altitudeController;

  final dbHelper = DatabaseHelper.instance;

  final List<String> difficulties = ['Easy', 'Medium', 'Hard'];

  @override
  void initState() {
    super.initState();

    _nameController =
        TextEditingController(text: widget.hike?.name ?? '');
    _locationController =
        TextEditingController(text: widget.hike?.location ?? '');
    _selectedDate = widget.hike?.date ?? DateTime.now();
    _parking = widget.hike?.parking.toLowerCase() == 'yes';
    _lengthController =
        TextEditingController(text: widget.hike?.length.toString() ?? '');
    _difficulty = widget.hike?.difficulty ?? 'Easy';
    _descriptionController =
        TextEditingController(text: widget.hike?.description ?? '');
    _weatherController =
        TextEditingController(text: widget.hike?.weatherForecast ?? '');
    _altitudeController =
        TextEditingController(
            text: widget.hike?.altitude?.toString() ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _lengthController.dispose();
    _descriptionController.dispose();
    _weatherController.dispose();
    _altitudeController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      setState(() {
        _selectedDate = date;
      });
    }
  }

  Future<void> _saveHike() async {
    if (_formKey.currentState!.validate()) {
      final hike = Hike(
        hikeId: widget.hike?.hikeId,
        name: _nameController.text,
        location: _locationController.text,
        date: _selectedDate,
        parking: _parking ? 'Yes' : 'No',
        length: double.tryParse(_lengthController.text) ?? 0.0,
        difficulty: _difficulty,
        description: _descriptionController.text,
        weatherForecast: _weatherController.text,
        altitude: double.tryParse(_altitudeController.text),
      );

      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confirm Hike Details'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('🏞️ Name: ${hike.name}'),
                Text('📍 Location: ${hike.location}'),
                Text('📅 Date: ${hike.date.toLocal().toIso8601String().split("T")[0]}'),
                Text('🅿️ Parking: ${hike.parking}'),
                Text('📏 Length: ${hike.length} km'),
                Text('💪 Difficulty: ${hike.difficulty}'),
                if (hike.altitude != null)
                  Text('⛰️ Altitude: ${hike.altitude} m'),
                if (hike.weatherForecast != null && hike.weatherForecast!.isNotEmpty)
                  Text('🌦️ Weather: ${hike.weatherForecast}'),
                if (hike.description.isNotEmpty)
                  Text('📝 Description: ${hike.description}'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Confirm'),
            ),
          ],
        ),
      );

      if (confirm == true) {

        if (widget.hike == null) {
          await dbHelper.insertHike(hike);
        } else {
          await dbHelper.updateHike(hike);
        }

        widget.onSubmit();
        Navigator.of(context).pop();
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.hike == null ? 'Add Hike' : 'Edit Hike'),
      content: SizedBox(
        width: 400,
        height: 600,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (val) =>
                  val == null || val.isEmpty ? 'Enter name' : null,
                ),
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(labelText: 'Location'),
                  validator: (val) =>
                  val == null || val.isEmpty ? 'Enter location' : null,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('Date: '),
                    Text(
                        '${_selectedDate.toLocal().toIso8601String().split("T")[0]}'),
                    const SizedBox(width: 8),
                    ElevatedButton(
                        onPressed: _pickDate, child: const Text('Select'))
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('Parking: '),
                    Switch(
                        value: _parking,
                        onChanged: (val) {
                          setState(() {
                            _parking = val;
                          });
                        }),
                    Text(_parking ? 'Yes' : 'No')
                  ],
                ),
                TextFormField(
                  controller: _lengthController,
                  decoration: const InputDecoration(labelText: 'Length (km)'),
                  keyboardType: TextInputType.number,
                  validator: (val) =>
                  val == null || val.isEmpty ? 'Enter length' : null,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('Difficulty: '),
                    const SizedBox(width: 8),
                    DropdownButton<String>(
                      value: _difficulty,
                      items: difficulties
                          .map((e) =>
                          DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _difficulty = val;
                          });
                        }
                      },
                    ),
                  ],
                ),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                ),
                TextFormField(
                  controller: _weatherController,
                  decoration:
                  const InputDecoration(labelText: 'Weather Forecast'),
                ),
                TextFormField(
                  controller: _altitudeController,
                  decoration: const InputDecoration(labelText: 'Altitude (m)'),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel')),
        ElevatedButton(onPressed: _saveHike, child: const Text('Save'))
      ],
    );
  }

}