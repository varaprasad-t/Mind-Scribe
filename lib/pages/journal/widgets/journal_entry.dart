import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:studynest/models/journal_entry.dart';
import 'package:studynest/theme/gradient.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class JournalEdit extends StatefulWidget {
  final JournalEntry? existing;
  final DateTime initialDate;
  JournalEdit({super.key, required this.initialDate, this.existing});

  @override
  State<JournalEdit> createState() => _JournalEditState();
}

class _JournalEditState extends State<JournalEdit> {
  String? _selectedEmoji;
  String? _selectedMood;

  late DateTime _date;
  TextEditingController _text = TextEditingController();
  File? _selectedImage;
  @override
  void initState() {
    super.initState();

    if (widget.existing != null) {
      _text.text = widget.existing!.text;
      final moodToEmoji = {
        "Happy": "😊",
        "Excited": "🥳",
        "Grateful": "🤗",
        "Calm": "😌",
        "Focused": "🤓",
        "Meh": "😐",
        "Sleepy": "😴",
        "Sad": "😢",
        "Angry": "😡",
        "Tired": "😫",
        "Confused": "😕",
        "Anxious": "😅",
        "Stressed": "🤯",
        "Overwhelmed": "😭",
        "Done With Life": "🫠",
      };
      _selectedMood = widget.existing!.mood;
      _selectedEmoji = moodToEmoji[_selectedMood];
      _selectedImage = widget.existing!.imagepath != null
          ? File(widget.existing!.imagepath!)
          : null;
      _date = DateTime.parse(widget.existing!.date);
    } else {
      _date = widget.initialDate;
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffoldGreen(
      appBar: AppBar(
        title: Center(
          child: Text(
            'Journal Entry       ',
            style: TextStyle(
              fontFamily: 'Fredoka',
              fontWeight: FontWeight.w600,
              fontSize: 25,
              foreground: Paint()
                ..shader = LinearGradient(
                  colors: [
                    Color.fromARGB(255, 37, 92, 114), // Deep blue-gray
                    Color(0xFF3B82F6), // Soft sky blue
                  ],
                ).createShader(Rect.fromLTWH(100, 0, 200, 70)),
            ),
          ),
        ),
        backgroundColor: Colors.transparent,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          children: [
            Text(
              '📝 Write Your Day',
              style: TextStyle(
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w600,
                color: const Color.fromARGB(255, 236, 9, 84),
              ),
            ),
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "📅 Date",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.blue,
                      ),
                    ),
                    SizedBox(height: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "${_date.day.toString().padLeft(2, '0')}/${_date.month.toString().padLeft(2, '0')}/${_date.year}",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.blue.shade700,
                            ),
                          ),
                          Icon(Icons.calendar_today, color: Colors.blue),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 10),
            // Photo Card
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "📸 Photo",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.pinkAccent,
                      ),
                    ),
                    SizedBox(height: 10),
                    GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        height: 150,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Colors.pinkAccent,
                            width: 2,
                            style: BorderStyle.solid,
                          ),
                          borderRadius: BorderRadius.circular(15),
                          color: Colors.pink.shade50.withOpacity(0.3),
                        ),
                        child: _selectedImage != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: Image.file(
                                  _selectedImage!,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: double.infinity,
                                ),
                              )
                            : Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.camera_alt,
                                      color: Colors.pinkAccent,
                                      size: 32,
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      "Tap to add photo 📷",
                                      style: TextStyle(
                                        color: Colors.pinkAccent,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 10),
            // Mood Selection Card
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 16.0,
                  horizontal: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "💭 How are you feeling?",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.purple,
                      ),
                    ),
                    SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 12,
                      children: [
                        moodChip("😊", "Happy"),
                        moodChip("🥳", "Excited"),
                        moodChip("🤗", "Grateful"),
                        moodChip("😌", "Calm"),
                        moodChip("🤓", "Focused"),
                        moodChip("😐", "Meh"),
                        moodChip("😴", "Sleepy"),
                        moodChip("😢", "Sad"),
                        moodChip("😡", "Angry"),
                        moodChip("😫", "Tired"),
                        moodChip("😕", "Confused"),
                        moodChip("😅", "Anxious"),
                        moodChip("🤯", "Stressed"),
                        moodChip("😭", "Overwhelmed"),
                        moodChip("🫠", "Done With Life"),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 10),
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "~✍️Write your thoughts!",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: const Color.fromARGB(255, 217, 178, 5),
                      ),
                    ),
                    SizedBox(height: 10),
                    Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: const Color.fromARGB(255, 238, 204, 120),
                          width: 3,
                          style: BorderStyle.solid,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        color: const Color.fromARGB(
                          255,
                          238,
                          201,
                          121,
                        ).withOpacity(0.3),
                      ),
                      child: TextField(
                        controller: _text,
                        expands: true,
                        maxLines: null,
                        minLines: null,
                        textAlignVertical: TextAlignVertical.top,
                        decoration: InputDecoration(
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.transparent),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.transparent),
                          ),
                          fillColor: Color.fromARGB(255, 246, 234, 215),
                          hintText: 'What did you do or feel today?',
                          hintStyle: TextStyle(
                            color: Color.fromARGB(248, 235, 158, 4),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                onPressed: () async {
                  try {
                    print("Save button pressed");

                    if (_text.text.trim().isEmpty || _selectedMood == null) {
                      print("Validation failed: Missing mood or text");
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              "Please write something and select a mood",
                            ),
                          ),
                        );
                      }
                      return;
                    }

                    final box = await Hive.openBox<JournalEntry>(
                      'journal_entry',
                    );
                    print("Box opened");

                    if (widget.existing != null) {
                      widget.existing!
                        ..date = _date.toIso8601String()
                        ..mood = _selectedMood ?? ''
                        ..text = _text.text
                        ..imagepath = _selectedImage?.path;
                      await widget.existing!.save();
                    } else {
                      await box.add(
                        JournalEntry(
                          date: _date.toIso8601String(),
                          mood: _selectedMood ?? '',
                          text: _text.text,
                          imagepath: _selectedImage?.path,
                        ),
                      );
                    }

                    print("Entry added to box");

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Journal saved ✅")),
                      );
                      Navigator.pop(context);
                    }
                  } catch (e) {
                    print("Error while saving journal: $e");
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Failed to save entry ❌")),
                      );
                    }
                  }
                },
                child: Text('Save Entry~'),
              ),
            ),
            SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget moodChip(String emoji, String label) {
    final isSelected = _selectedMood == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedMood = label;
          _selectedEmoji = emoji;
        });
      },
      child: Container(
        width: 70,
        height: 85,
        decoration: BoxDecoration(
          color: isSelected ? Colors.purple.shade200 : Colors.purple.shade50,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? Colors.purple : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: TextStyle(fontSize: 24)),
            SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 14, color: Colors.black54)),
          ],
        ),
      ),
    );
  }
}
