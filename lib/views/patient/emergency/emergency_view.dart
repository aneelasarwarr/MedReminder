import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

class EmergencyView extends StatelessWidget {
  const EmergencyView({super.key});

  void _simulateEmergencyCall(BuildContext context, String service, String number) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            const Icon(Icons.phone_in_talk, color: AppTheme.danger),
            const SizedBox(width: 8),
            Expanded(child: Text('Calling $service')),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Emergency Dialing: $number',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            const Text(
              'On a mobile device, this triggers the native phone dialer for immediate emergency assistance.',
              style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('End Call'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final emergencyContacts = [
      {'name': 'Rescue 1122 (Ambulance)', 'number': '1122', 'icon': Icons.emergency, 'desc': '24/7 Emergency Medical Service'},
      {'name': 'Edhi Ambulance Services', 'number': '115', 'icon': Icons.local_hospital, 'desc': 'Nationwide Ambulance Network'},
      {'name': 'National Police Emergency', 'number': '15', 'icon': Icons.local_police, 'desc': 'Urgent Security & Emergency'},
      {'name': 'National Health Helpline', 'number': '1166', 'icon': Icons.support_agent, 'desc': 'Govt Health Consultation'},
    ];

    final firstAidTips = [
      {
        'title': 'Heart Attack Warning Signs',
        'desc': 'Chest discomfort, shortness of breath, pain in jaw or left arm. Keep patient sitting upright and call 1122 immediately.',
        'icon': Icons.favorite,
      },
      {
        'title': 'Severe Bleeding',
        'desc': 'Apply direct, firm pressure with a clean cloth or bandage. Elevate the injured limb above heart level if possible.',
        'icon': Icons.water_drop,
      },
      {
        'title': 'Burn Injury First Aid',
        'desc': 'Run cool (not ice cold) tap water over the burn for at least 10 minutes. Do not apply toothpaste, ice, or butter.',
        'icon': Icons.local_fire_department,
      },
      {
        'title': 'Choking (Heimlich Maneuver)',
        'desc': 'Lean person forward, give 5 firm back blows between shoulder blades. If blocked, perform quick abdominal thrusts.',
        'icon': Icons.medical_services,
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Emergency & SOS Help')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 150,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.danger.withValues(alpha: 0.3)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset('assets/images/med_emergency.jpg', fit: BoxFit.cover),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF991B1B).withValues(alpha: 0.85),
                          const Color(0xFFDC2626).withValues(alpha: 0.4),
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.sos, color: Colors.white, size: 30),
                            SizedBox(width: 8),
                            Text(
                              '24/7 Emergency SOS',
                              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Tap any hotline below for instant medical dispatch or view quick first-aid instructions.',
                          style: TextStyle(color: Colors.white70, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Emergency Contacts (24/7)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 10),
          ...emergencyContacts.map((c) {
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.danger.withValues(alpha: 0.12),
                  child: Icon(c['icon'] as IconData, color: AppTheme.danger),
                ),
                title: Text(c['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: Text(c['desc'] as String, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                trailing: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.danger,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  icon: const Icon(Icons.call, size: 16),
                  label: Text(c['number'] as String),
                  onPressed: () => _simulateEmergencyCall(context, c['name'] as String, c['number'] as String),
                ),
              ),
            );
          }),
          const SizedBox(height: 24),
          const Text(
            'Quick First Aid Procedures',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 10),
          ...firstAidTips.map((tip) {
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(tip['icon'] as IconData, color: AppTheme.primary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tip['title'] as String,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textPrimary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tip['desc'] as String,
                            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary, height: 1.3),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
