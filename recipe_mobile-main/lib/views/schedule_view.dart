import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/auth_controller.dart';
import '../services/hive_service.dart';

class ScheduleView extends StatefulWidget {
  const ScheduleView({super.key});

  @override
  State<ScheduleView> createState() => _ScheduleViewState();
}

class _ScheduleViewState extends State<ScheduleView> {
  final AuthController authCtrl = Get.find<AuthController>();
  List<Map<String, dynamic>> _schedules = [];

  final List<String> _mealTypes = [
    'Sarapan',
    'Makan Siang',
    'Makan Malam',
    'Snack',
  ];

  final Map<String, IconData> _mealIcons = {
    'Sarapan': Icons.wb_sunny_rounded,
    'Makan Siang': Icons.light_mode_rounded,
    'Makan Malam': Icons.nightlight_round,
    'Snack': Icons.cookie_rounded,
  };

  final Map<String, Color> _mealColors = {
    'Sarapan': Colors.orange,
    'Makan Siang': Colors.amber,
    'Makan Malam': Colors.indigo,
    'Snack': Colors.green,
  };

  @override
  void initState() {
    super.initState();
    _loadSchedules();
  }

  void _loadSchedules() {
    setState(() {
      _schedules = HiveService.getSchedulesByUser(authCtrl.currentUsername.value);
    });
  }

  void _showAddEditDialog({Map<String, dynamic>? existing}) {
    final titleCtrl = TextEditingController(text: existing?['title'] ?? '');
    final notesCtrl = TextEditingController(text: existing?['notes'] ?? '');
    String selectedMeal = existing?['mealType'] ?? _mealTypes[0];
    DateTime selectedDate = existing != null
        ? DateTime.parse(existing['dateTime'])
        : DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20, right: 20, top: 24,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    existing == null ? 'Tambah Jadwal Makan' : 'Edit Jadwal',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: titleCtrl,
                    decoration: InputDecoration(
                      labelText: 'Nama Makanan',
                      prefixIcon: const Icon(Icons.restaurant_menu, color: Colors.deepOrangeAccent),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.deepOrangeAccent, width: 2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: selectedMeal,
                    decoration: InputDecoration(
                      labelText: 'Jenis Makan',
                      prefixIcon: const Icon(Icons.category_rounded, color: Colors.deepOrangeAccent),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.deepOrangeAccent, width: 2),
                      ),
                    ),
                    items: _mealTypes.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                    onChanged: (val) {
                      if (val != null) setModalState(() => selectedMeal = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () async {
                      final date = await showDatePicker(
                        context: ctx,
                        initialDate: selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                        builder: (context, child) => Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.light(primary: Colors.deepOrangeAccent),
                          ),
                          child: child!,
                        ),
                      );
                      if (date == null) return;
                      final time = await showTimePicker(
                        context: ctx,
                        initialTime: TimeOfDay.fromDateTime(selectedDate),
                        builder: (context, child) => Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.light(primary: Colors.deepOrangeAccent),
                          ),
                          child: child!,
                        ),
                      );
                      if (time == null) return;
                      setModalState(() {
                        selectedDate = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_rounded, color: Colors.deepOrangeAccent),
                          const SizedBox(width: 10),
                          Text(
                            DateFormat('dd MMM yyyy – HH:mm').format(selectedDate),
                            style: const TextStyle(fontSize: 15),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: notesCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Catatan (opsional)',
                      prefixIcon: const Icon(Icons.notes_rounded, color: Colors.deepOrangeAccent),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Colors.deepOrangeAccent, width: 2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrangeAccent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () async {
                        if (titleCtrl.text.trim().isEmpty) {
                          Get.snackbar('Error', 'Nama makanan tidak boleh kosong',
                              snackPosition: SnackPosition.BOTTOM);
                          return;
                        }
                        if (existing == null) {
                          await HiveService.addSchedule(
                            username: authCtrl.currentUsername.value,
                            title: titleCtrl.text.trim(),
                            mealType: selectedMeal,
                            dateTime: selectedDate,
                            notes: notesCtrl.text.trim(),
                          );
                        } else {
                          await HiveService.updateSchedule(
                            username: authCtrl.currentUsername.value,
                            id: existing['id'],
                            title: titleCtrl.text.trim(),
                            mealType: selectedMeal,
                            dateTime: selectedDate,
                            notes: notesCtrl.text.trim(),
                          );
                        }
                        Navigator.pop(ctx);
                        _loadSchedules();
                      },
                      child: Text(
                        existing == null ? 'Simpan Jadwal' : 'Update Jadwal',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _deleteSchedule(String id) {
    Get.defaultDialog(
      title: 'Hapus Jadwal',
      middleText: 'Yakin ingin menghapus jadwal ini?',
      textConfirm: 'Hapus',
      textCancel: 'Batal',
      confirmTextColor: Colors.white,
      buttonColor: Colors.redAccent,
      onConfirm: () async {
        await HiveService.deleteSchedule(authCtrl.currentUsername.value, id);
        Get.back();
        _loadSchedules();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepOrangeAccent,
        elevation: 2,
        title: const Text('Jadwal Makan',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.deepOrangeAccent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
        onPressed: () => _showAddEditDialog(),
      ),
      body: _schedules.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_today_rounded, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text('Belum ada jadwal makan',
                      style: TextStyle(fontSize: 16, color: Colors.grey.shade500)),
                  const SizedBox(height: 8),
                  Text('Tap tombol + untuk menambahkan',
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade400)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              itemCount: _schedules.length,
              itemBuilder: (context, index) {
                final item = _schedules[index];
                final dt = DateTime.parse(item['dateTime']);
                final color = _mealColors[item['mealType']] ?? Colors.deepOrangeAccent;
                final icon = _mealIcons[item['mealType']] ?? Icons.restaurant;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    leading: CircleAvatar(
                      backgroundColor: color.withOpacity(0.15),
                      child: Icon(icon, color: color),
                    ),
                    title: Text(item['title'],
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Row(children: [
                          Icon(Icons.label_rounded, size: 13, color: color),
                          const SizedBox(width: 4),
                          Text(item['mealType'],
                              style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w600)),
                        ]),
                        const SizedBox(height: 2),
                        Row(children: [
                          const Icon(Icons.schedule_rounded, size: 13, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(DateFormat('dd MMM yyyy – HH:mm').format(dt),
                              style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        ]),
                        if (item['notes'] != null && item['notes'].toString().isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Row(children: [
                            const Icon(Icons.notes_rounded, size: 13, color: Colors.grey),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(item['notes'],
                                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                                  overflow: TextOverflow.ellipsis),
                            ),
                          ]),
                        ],
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_rounded, color: Colors.deepOrangeAccent),
                          onPressed: () => _showAddEditDialog(existing: item),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_rounded, color: Colors.redAccent),
                          onPressed: () => _deleteSchedule(item['id']),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}