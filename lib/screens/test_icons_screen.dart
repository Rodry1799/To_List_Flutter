import 'package:flutter/material.dart';

class TestIconsScreen extends StatelessWidget {
  const TestIconsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test des Icônes'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Test des icônes Material Design :',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Test des icônes de base
            const Text('Icônes de base :', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildIconTest(Icons.home, 'Home'),
                _buildIconTest(Icons.person, 'Person'),
                _buildIconTest(Icons.settings, 'Settings'),
                _buildIconTest(Icons.favorite, 'Favorite'),
              ],
            ),

            const SizedBox(height: 30),

            // Test des icônes de tâches
            const Text('Icônes de tâches :', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildIconTest(Icons.check_circle, 'Check'),
                _buildIconTest(Icons.assignment, 'Task'),
                _buildIconTest(Icons.calendar_today, 'Calendar'),
                _buildIconTest(Icons.alarm, 'Alarm'),
              ],
            ),

            const SizedBox(height: 30),

            // Test des icônes avec couleurs
            const Text(
              'Icônes avec couleurs :',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildColoredIconTest(Icons.code, Colors.blue, 'Code'),
                _buildColoredIconTest(
                  Icons.sports_soccer,
                  Colors.green,
                  'Sport',
                ),
                _buildColoredIconTest(Icons.book, Colors.brown, 'Book'),
                _buildColoredIconTest(Icons.work, Colors.grey, 'Work'),
              ],
            ),

            const SizedBox(height: 30),

            // Test des boutons avec icônes
            const Text('Boutons avec icônes :', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.thumb_up),
                  tooltip: 'Like',
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.share),
                  tooltip: 'Share',
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.delete),
                  tooltip: 'Delete',
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.edit),
                  tooltip: 'Edit',
                ),
              ],
            ),

            const SizedBox(height: 30),

            // Test du FloatingActionButton
            Center(
              child: FloatingActionButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Les icônes fonctionnent correctement !'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                child: const Icon(Icons.add),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconTest(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, size: 32),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildColoredIconTest(IconData icon, Color color, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withAlpha((255 * 0.1).toInt()),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 32, color: color),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
