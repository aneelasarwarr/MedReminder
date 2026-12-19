import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../controllers/wellness/wellness_controller.dart';
import '../../../theme/app_theme.dart';

class WaterTrackerView extends StatefulWidget {
  final int userId;
  const WaterTrackerView({super.key, required this.userId});

  @override
  State<WaterTrackerView> createState() => _WaterTrackerViewState();
}

class _WaterTrackerViewState extends State<WaterTrackerView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WellnessController>().loadAll(widget.userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<WellnessController>();
    final totalMl = controller.totalWaterMl;
    final goalMl = controller.dailyWaterGoalMl;
    final progress = controller.waterProgress;
    final intakes = controller.todayIntakes;

    return Scaffold(
      appBar: AppBar(title: const Text('Water & Hydration Tracker')),
      body: RefreshIndicator(
        onRefresh: () => controller.loadAll(widget.userId),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppTheme.blueGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.secondary.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Icon(Icons.water_drop, color: Colors.white, size: 42),
                  const SizedBox(height: 8),
                  Text(
                    '$totalMl / $goalMl ml',
                    style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    totalMl >= goalMl
                        ? 'Daily hydration goal completed!'
                        : '${goalMl - totalMl} ml left to reach daily goal',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 12,
                      backgroundColor: Colors.white.withValues(alpha: 0.25),
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Quick Add Water Intake',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _buildQuickWaterBtn(context, controller, 200, 'Cup (200ml)', Icons.local_cafe_outlined),
                const SizedBox(width: 10),
                _buildQuickWaterBtn(context, controller, 250, 'Glass (250ml)', Icons.local_drink_outlined),
                const SizedBox(width: 10),
                _buildQuickWaterBtn(context, controller, 500, 'Bottle (500ml)', Icons.water_drop_outlined),
              ],
            ),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.notifications_active_outlined),
                label: const Text('Remind Me in 2 Hours'),
                onPressed: () async {
                  await controller.scheduleHydrationReminder(widget.userId);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Hydration notification scheduled in 2 hours!'),
                        backgroundColor: AppTheme.secondary,
                      ),
                    );
                  }
                },
              ),
            ),
            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Today's Hydration Log",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                ),
                Text('${intakes.length} entries',
                    style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              ],
            ),
            const SizedBox(height: 10),
            if (intakes.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'No water logged yet today. Tap a cup above!',
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                    ),
                  ),
                ),
              )
            else
              ...intakes.map(
                (item) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.secondaryLight,
                      child: const Icon(Icons.water_drop, color: AppTheme.secondary, size: 20),
                    ),
                    title: Text('+${item.amountMl} ml',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    subtitle: Text('Logged at ${item.time}',
                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.grey),
                      onPressed: () {
                        if (item.id != null) controller.deleteWaterIntake(item.id!, widget.userId);
                      },
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickWaterBtn(
    BuildContext context,
    WellnessController controller,
    int ml,
    String label,
    IconData icon,
  ) {
    return Expanded(
      child: InkWell(
        onTap: () => controller.addWaterGlass(widget.userId, amountMl: ml),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.secondary.withValues(alpha: 0.3)),
          ),
          child: Column(
            children: [
              Icon(icon, color: AppTheme.secondary, size: 24),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
