import 'package:flutter/material.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Container(
          margin: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: Icon(Icons.arrow_back_ios, color: Colors.grey[600], size: 18),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
        title: Text(
          'Statistics',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tasks Count
            Text(
              '120 Tasks',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Assigned to you this week',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),

            SizedBox(height: 32),

            // Month Tabs
            Row(
              children: [
                _buildMonthTab('March', false),
                SizedBox(width: 16),
                _buildMonthTab('April', true),
                SizedBox(width: 16),
                _buildMonthTab('May', false),
                SizedBox(width: 16),
                _buildMonthTab('June', false),
                SizedBox(width: 16),
                _buildMonthTab('July', false),
              ],
            ),

            SizedBox(height: 32),

            // Statistics Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Statistics',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        // ignore: deprecated_member_use
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 5,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Week',
                        style: TextStyle(fontSize: 14, color: Colors.black87),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.grey[600],
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            SizedBox(height: 20),

            // Chart Numbers
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text(
                  '13',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                Text(
                  '20',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                Text(
                  '10',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                Text(
                  '20',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                Text(
                  '25',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                Text(
                  '14',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                Text(
                  '18',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),

            SizedBox(height: 16),

            // Chart
            SizedBox(
              height: 200,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _buildChartBar(13, 25, false),
                  _buildChartBar(20, 25, false),
                  _buildChartBar(10, 25, false),
                  _buildChartBar(20, 25, false),
                  _buildChartBar(25, 25, true),
                  _buildChartBar(14, 25, false),
                  _buildChartBar(18, 25, false),
                ],
              ),
            ),

            SizedBox(height: 16),

            // Chart Labels
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                  .map(
                    (day) => Text(
                      day,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  )
                  .toList(),
            ),

            SizedBox(height: 40),

            // Latest Activities
            Text(
              'Latest Activities',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),

            SizedBox(height: 20),

            // Activity Items
            _buildActivityItem(
              'Project Meeting',
              'Completed',
              Color(0xFF4CAF50),
              Icons.people,
            ),

            _buildActivityItem(
              'Web Page Design',
              '',
              Color(0xFF2196F3),
              Icons.web,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthTab(String month, bool isSelected) {
    return Text(
      month,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: isSelected ? Color(0xFF2196F3) : Colors.grey[600],
      ),
    );
  }

  Widget _buildChartBar(int value, int maxValue, bool isHighlighted) {
    double height = (value / maxValue) * 160;

    return Container(
      width: 24,
      height: height,
      decoration: BoxDecoration(
        // ignore: deprecated_member_use
        color: isHighlighted
            ? Color(0xFF2196F3)
            // ignore: deprecated_member_use
            : Color(0xFF2196F3).withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  Widget _buildActivityItem(
    String title,
    String status,
    Color color,
    IconData icon,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        // ignore: deprecated_member_use
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              // ignore: deprecated_member_use
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                if (status.isNotEmpty) ...[
                  SizedBox(height: 4),
                  Text(
                    status,
                    style: TextStyle(
                      fontSize: 12,
                      color: color,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
