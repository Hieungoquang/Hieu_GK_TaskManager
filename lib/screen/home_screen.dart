import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gk_taskmanager/provider/task_provider.dart';
import 'profile_screen.dart';
import 'add_task_screen.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context);
    final tasks = taskProvider.tasks;

    final totalTasks = tasks.length;
    final completedTasks = tasks.where((t) => t.isCompleted).length;
    final progress = totalTasks == 0 ? 0.0 : completedTasks / totalTasks;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: _buildAppBar(context),
      body: taskProvider.isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF58CC02)))
          : Column(
        children: [
          _buildProgressBar(completedTasks, totalTasks, progress),
          Expanded(
            child: tasks.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
                return _buildTaskCard(context, task, taskProvider);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => AddTaskScreen()),
        ),
        backgroundColor: const Color(0xFF1CB0F6),
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 36),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    // Lấy tên người dùng từ Firebase Auth
    final user = FirebaseAuth.instance.currentUser;
    final displayName = user?.displayName ?? "bạn";

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      toolbarHeight: 80,
      title: Padding(
        padding: const EdgeInsets.only(left: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Chào $displayName!", style: GoogleFonts.nunito(color: const Color(0xFFAFAFAF), fontSize: 16, fontWeight: FontWeight.bold)),
            Text("Công việc hôm nay", style: GoogleFonts.nunito(color: const Color(0xFF4B4B4B), fontSize: 24, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
      actions: [
        GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileScreen())),
          child: Container(
            margin: const EdgeInsets.only(right: 20),
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFE5E5E5), width: 2),
            ),
            child: const CircleAvatar(
              backgroundColor: Color(0xFFF7F7F7),
              child: Icon(Icons.person_rounded, color: Color(0xFFAFAFAF)),
            ),
          ),
        )
      ],
    );
  }

  Widget _buildProgressBar(int completed, int total, double progress) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          Text(
              "$completed/$total",
              style: GoogleFonts.nunito(color: const Color(0xFFFF9600), fontWeight: FontWeight.w800, fontSize: 18)
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              height: 16,
              decoration: BoxDecoration(color: const Color(0xFFE5E5E5), borderRadius: BorderRadius.circular(10)),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: progress,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFC800),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 6, left: 6, right: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(BuildContext context, task, TaskProvider taskProvider) {
    bool isDone = task.isCompleted;

    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(color: const Color(0xFFFF4B4B), borderRadius: BorderRadius.circular(16)),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 32),
      ),
      onDismissed: (_) => taskProvider.deleteTask(task.id),
      child: GestureDetector(
        onTap: () => _showTaskDetailsBottomSheet(context, task, taskProvider),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDone ? const Color(0xFFF7F7F7) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5E5E5), width: 2),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => taskProvider.toggleTaskStatus(task.id, task.isCompleted),
                child: Container(
                  margin: const EdgeInsets.only(top: 2),
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: isDone ? const Color(0xFF58CC02) : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(color: isDone ? const Color(0xFF58CC02) : const Color(0xFFAFAFAF), width: 2),
                  ),
                  child: isDone ? const Icon(Icons.check_rounded, color: Colors.white, size: 20) : null,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.nunito(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: isDone ? const Color(0xFFAFAFAF) : const Color(0xFF4B4B4B),
                        decoration: isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (task.time.isNotEmpty) ...[
                          Icon(Icons.access_time_rounded, size: 14, color: isDone ? const Color(0xFFCECECE) : const Color(0xFFFF9600)),
                          const SizedBox(width: 4),
                          Text(
                            task.time,
                            style: GoogleFonts.nunito(
                              fontSize: 14,
                              color: isDone ? const Color(0xFFCECECE) : const Color(0xFFFF9600),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        if (task.description.isNotEmpty)
                          Expanded(
                            child: Text(
                                task.description,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.nunito(
                                    fontSize: 14,
                                    color: isDone ? const Color(0xFFCECECE) : const Color(0xFFAFAFAF),
                                    fontWeight: FontWeight.bold
                                )
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Color(0xFFF7F7F7),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.assignment_outlined, size: 80, color: Color(0xFFAFAFAF)),
          ),
          const SizedBox(height: 24),
          Text(
              "Người dùng chưa có công việc nào",
              style: GoogleFonts.nunito(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF4B4B4B)
              )
          ),
        ],
      ),
    );
  }

  void _showTaskDetailsBottomSheet(BuildContext context, task, TaskProvider provider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Chi tiết công việc", style: GoogleFonts.nunito(color: const Color(0xFFAFAFAF), fontWeight: FontWeight.bold)),
                if (task.time.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFFFFF4E5), borderRadius: BorderRadius.circular(20)),
                    child: Row(
                      children: [
                        const Icon(Icons.access_time_rounded, size: 16, color: Color(0xFFFF9600)),
                        const SizedBox(width: 4),
                        Text(task.time, style: GoogleFonts.nunito(color: const Color(0xFFFF9600), fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(task.title, style: GoogleFonts.nunito(fontSize: 24, fontWeight: FontWeight.w800, color: const Color(0xFF4B4B4B))),
            const SizedBox(height: 16),
            if (task.description.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: const Color(0xFFF7F7F7), borderRadius: BorderRadius.circular(16)),
                child: Text(task.description, style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF4B4B4B))),
              )
            else
              Text("Không có mô tả chi tiết.", style: GoogleFonts.nunito(fontStyle: FontStyle.italic, color: const Color(0xFFAFAFAF))),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFE5E5E5), width: 2),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text("ĐÓNG", style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w800, color: const Color(0xFFAFAFAF))),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _showEditTaskDialog(context, task, provider);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1CB0F6),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: Text("CHỈNH SỬA", style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  void _showEditTaskDialog(BuildContext context, task, TaskProvider provider) {
    final titleController = TextEditingController(text: task.title);
    final descController = TextEditingController(text: task.description);
    String currentTime = task.time;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Sửa công việc", style: GoogleFonts.nunito(fontSize: 22, fontWeight: FontWeight.w800, color: const Color(0xFF4B4B4B))),
              const SizedBox(height: 24),
              TextField(
                controller: titleController,
                style: GoogleFonts.nunito(fontWeight: FontWeight.bold, fontSize: 18),
                decoration: InputDecoration(
                  hintText: "Bạn cần làm gì?",
                  filled: true,
                  fillColor: const Color(0xFFF7F7F7),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () async {
                  final DateTime? dPicked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2100),
                  );
                  if (dPicked != null) {
                    final TimeOfDay? tPicked = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );
                    if (tPicked != null) {
                      setModalState(() {
                        currentTime = "${tPicked.format(context)}, ${dPicked.day}/${dPicked.month}/${dPicked.year}";
                      });
                    }
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F7F7),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.access_time_rounded, color: Color(0xFF1CB0F6)),
                      const SizedBox(width: 12),
                      Text(currentTime.isEmpty ? "Chọn thời gian mới" : currentTime, 
                        style: GoogleFonts.nunito(fontWeight: FontWeight.bold, color: const Color(0xFF4B4B4B))),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descController,
                maxLines: 2,
                style: GoogleFonts.nunito(fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  hintText: "Mô tả chi tiết",
                  filled: true,
                  fillColor: const Color(0xFFF7F7F7),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  if (titleController.text.trim().isNotEmpty) {
                    provider.updateTask(
                      task.id,
                      titleController.text.trim(),
                      descController.text.trim(),
                      currentTime,
                    );
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF58CC02),
                  elevation: 2,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text("LƯU THAY ĐỔI", style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
